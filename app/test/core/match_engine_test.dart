import 'package:skor_bulutangkis/badminton_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantu_uji.dart';

void main() {
  const engine = MatchEngine();

  MatchState stateOfRallies(
    List<String> rallies, {
    MatchType type = MatchType.singles,
    Side firstServer = Side.a,
  }) => engine.compute(type: type, firstServer: firstServer, rallies: rallies);

  group('keadaan awal', () {
    test('pertandingan baru: 0-0, servis sisi terpilih dari kanan', () {
      final state = stateOfRallies(const []);

      expect(state.games, hasLength(1));
      expect(state.currentGame?.number, 1);
      expect(state.currentScoreA, 0);
      expect(state.currentScoreB, 0);
      expect(state.serve?.server, Side.a);
      expect(state.serve?.court, ServiceCourt.kanan);
      expect(state.canAddRally, isTrue);
      expect(state.canUndo, isFalse);
      expect(state.isFinished, isFalse);
    });

    test('pemenang rally melakukan servis berikutnya', () {
      final state = stateOfRallies(r('B'));

      expect(state.currentScoreB, 1);
      expect(state.serve?.server, Side.b);
      // Skor server 1 (ganjil) -> servis dari kiri.
      expect(state.serve?.court, ServiceCourt.kiri);
    });

    test('skor server 7 berarti servis dari kiri', () {
      final state = stateOfRallies(r('AAAAAAA'));

      expect(state.currentScoreA, 7);
      expect(state.serve?.server, Side.a);
      expect(state.serve?.court, ServiceCourt.kiri);
    });
  });

  group('game dan pertandingan', () {
    test('21-19 menutup game 1 dan game 2 dimulai 0-0', () {
      final state = stateOfRallies(ralliesForScore(21, 19));

      expect(state.games.first.winner, Side.a);
      expect(state.games.first.scoreA, 21);
      expect(state.games.first.scoreB, 19);
      expect(state.gamesWonA, 1);
      expect(state.gamesWonB, 0);
      expect(state.isFinished, isFalse);
      expect(state.currentGame?.number, 2);
      expect(state.currentScoreA, 0);
    });

    test('pemenang game servis duluan di game berikutnya', () {
      final state = stateOfRallies(ralliesForScore(19, 21));

      expect(state.games.first.winner, Side.b);
      expect(state.serve?.server, Side.b);
      expect(state.serve?.court, ServiceCourt.kanan);
    });

    test('kedudukan game 1-1 membuat game ketiga dimainkan', () {
      final state = stateOfRallies([
        ...ralliesForScore(21, 19),
        ...ralliesForScore(19, 21),
      ]);

      expect(state.gamesWonA, 1);
      expect(state.gamesWonB, 1);
      expect(state.isDecider, isTrue);
      expect(state.isFinished, isFalse);
      expect(state.currentGame?.number, 3);
      expect(state.games, hasLength(3));
    });

    test('menang 2 game menutup pertandingan', () {
      final state = stateOfRallies([
        ...ralliesForScore(21, 19),
        ...ralliesForScore(21, 19),
      ]);

      expect(state.isFinished, isTrue);
      expect(state.winner, Side.a);
      expect(state.gamesWonA, 2);
      expect(state.games, hasLength(2));
      expect(state.currentGame, isNull);
      expect(state.serve, isNull);
      expect(state.canAddRally, isFalse);
      expect(state.status, MatchStatus.finished);
    });

    test('rally sisa setelah pertandingan selesai diabaikan', () {
      final state = stateOfRallies([
        ...ralliesForScore(21, 19),
        ...ralliesForScore(21, 19),
        'A',
        'B',
      ]);

      expect(state.ignoredRallyCount, 2);
      expect(state.rallies, hasLength(80));
    });
  });

  group('tambah dan batal poin', () {
    test('addRally memperbarui status dan pemenang pertandingan', () {
      final match = finishedMatch();

      expect(match.status, MatchStatus.finished);
      expect(match.winner, Side.a);
      expect(match.finishedAt, isNotNull);
    });

    test('rally ditolak setelah pertandingan selesai', () {
      final match = finishedMatch();

      expect(engine.canAddRally(match), isFalse);
      expect(
        () => engine.addRally(match, Side.b),
        throwsA(isA<MatchFinishedException>()),
      );
    });

    test('batal poin terakhir membuat pertandingan berjalan lagi', () {
      final kembali = engine.undoLast(finishedMatch());
      final state = engine.stateOf(kembali);

      expect(kembali.status, MatchStatus.inProgress);
      expect(kembali.winner, isNull);
      expect(kembali.finishedAt, isNull);
      expect(state.currentScoreA, 20);
      expect(state.currentScoreB, 19);
      expect(state.gamesWonA, 1);
    });

    test('batal poin bisa melewati batas game', () {
      var match = matchOf(rallies: ralliesForScore(21, 19));
      match = engine.addRally(match, Side.b); // rally pertama game 2

      var state = engine.stateOf(match);
      expect(state.currentGame?.number, 2);
      expect(state.currentScoreB, 1);

      match = engine.undoLast(match); // kembali ke akhir game 1
      state = engine.stateOf(match);
      expect(state.games, hasLength(2));
      expect(state.gamesWonA, 1);
      expect(state.currentGame?.number, 2);
      expect(state.currentScoreB, 0);

      match = engine.undoLast(match); // membuka kembali game 1
      state = engine.stateOf(match);
      expect(state.games, hasLength(1));
      expect(state.gamesWonA, 0);
      expect(state.currentGame?.number, 1);
      expect(state.currentScoreA, 20);
      expect(state.currentScoreB, 19);
      expect(state.serve?.server, Side.a);
    });

    test('batal poin pada pertandingan kosong ditolak', () {
      expect(
        () => engine.undoLast(matchOf()),
        throwsA(isA<NoRallyToUndoException>()),
      );
    });
  });

  group('rotasi servis ganda (BWF)', () {
    ServePosition serveOf(String rallies) =>
        stateOfRallies(r(rallies), type: MatchType.doubles).serve!;

    test('awal game: pemain index 0 servis dari kanan ke penerima index 0', () {
      final serve = serveOf('');

      expect(serve.server, Side.a);
      expect(serve.court, ServiceCourt.kanan);
      expect(serve.serverPlayerIndex, 0);
      expect(serve.receiverPlayerIndex, 0);
    });

    test('sisi servis menang: pemain bertukar kotak, server tetap sama', () {
      final serve = serveOf('A');

      expect(serve.server, Side.a);
      expect(serve.court, ServiceCourt.kiri);
      expect(serve.serverPlayerIndex, 0);
      expect(serve.receiverPlayerIndex, 1);
    });

    test('sisi penerima menang: tidak ada yang bertukar kotak', () {
      final serve = serveOf('AB');

      expect(serve.server, Side.b);
      expect(serve.court, ServiceCourt.kiri);
      expect(serve.serverPlayerIndex, 1);
      expect(serve.receiverPlayerIndex, 0);
    });

    test('sisi servis menang dua kali: pemain kedua ikut servis', () {
      final serve = serveOf('ABB');

      expect(serve.server, Side.b);
      expect(serve.court, ServiceCourt.kanan);
      // B sudah bertukar kotak, jadi pemain index 1 kini di kanan.
      expect(serve.serverPlayerIndex, 1);
      expect(serve.receiverPlayerIndex, 1);
    });

    test('awal game baru kembali ke susunan awal', () {
      final state = stateOfRallies(
        ralliesForScore(21, 19),
        type: MatchType.doubles,
      );

      expect(state.currentGame?.number, 2);
      expect(state.serve?.serverPlayerIndex, 0);
      expect(state.serve?.receiverPlayerIndex, 0);
      expect(state.serve?.court, ServiceCourt.kanan);
    });

    test('tunggal selalu memakai index pemain 0', () {
      final serve = stateOfRallies(r('AB')).serve!;

      expect(serve.serverPlayerIndex, 0);
      expect(serve.receiverPlayerIndex, 0);
    });
  });
}
