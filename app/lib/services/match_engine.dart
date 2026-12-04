import '../models/map_utils.dart';
import '../models/match.dart';
import '../models/side.dart';
import 'badminton_rules.dart';
import 'game_rules.dart';
import 'match_state.dart';

/// Dilempar saat rally ditambah padahal pertandingan sudah selesai.
class MatchFinishedException implements Exception {
  const MatchFinishedException([
    this.message =
        'Pertandingan sudah selesai, rally tidak bisa ditambah. '
        'Batalkan poin terakhir dulu bila ingin melanjutkan.',
  ]);

  final String message;

  @override
  String toString() => 'MatchFinishedException: $message';
}

/// Dilempar saat tidak ada rally yang bisa dibatalkan.
class NoRallyToUndoException implements Exception {
  const NoRallyToUndoException([
    this.message = 'Belum ada poin yang bisa dibatalkan.',
  ]);

  final String message;

  @override
  String toString() => 'NoRallyToUndoException: $message';
}

/// Mesin skor. Seluruh keadaan pertandingan dihitung ulang dari daftar rally,
/// sehingga batal poin (undo) selalu benar, termasuk yang melewati batas game.
class MatchEngine {
  const MatchEngine({this.rules = BadmintonRules.standard});

  final BadmintonRules rules;

  /// Menghitung keadaan lengkap dari bahan mentah.
  MatchState compute({
    required MatchType type,
    required Side firstServer,
    required List<String> rallies,
  }) {
    final urutan = parseRallies(rallies).map(Side.parse).toList();

    final games = <GameScore>[];
    final ralliesTerpakai = <String>[];
    var rallyGameIni = <String>[];

    var scoreA = 0;
    var scoreB = 0;
    var gamesWonA = 0;
    var gamesWonB = 0;
    var server = firstServer;
    var indexGame = 0;
    Side? pemenangPertandingan;

    // Posisi ganda: index pemain yang sedang berada di kotak kanan tiap sisi.
    // Awal setiap game kembali ke susunan awal, yaitu pemain index 0 di kanan.
    var kananA = 0;
    var kananB = 0;

    var diabaikan = 0;

    for (var i = 0; i < urutan.length; i++) {
      if (pemenangPertandingan != null) {
        diabaikan = urutan.length - i;
        break;
      }

      final pemenangRally = urutan[i];
      final sisiServisMenang = pemenangRally == server;

      if (pemenangRally == Side.a) {
        scoreA++;
      } else {
        scoreB++;
      }
      ralliesTerpakai.add(pemenangRally.code);
      rallyGameIni.add(pemenangRally.code);

      // Aturan BWF: pemain hanya berpindah kotak bila timnya menang rally
      // saat sedang servis. Sisi penerima tidak pernah bertukar kotak.
      if (sisiServisMenang) {
        if (server == Side.a) {
          kananA = 1 - kananA;
        } else {
          kananB = 1 - kananB;
        }
      }

      // Pemenang rally melakukan servis berikutnya.
      server = pemenangRally;

      final pemenangGame = gameWinner(scoreA, scoreB, rules: rules);
      if (pemenangGame != null) {
        games.add(
          GameScore(
            index: indexGame,
            scoreA: scoreA,
            scoreB: scoreB,
            rallies: List.unmodifiable(rallyGameIni),
            winner: pemenangGame,
          ),
        );
        if (pemenangGame == Side.a) {
          gamesWonA++;
        } else {
          gamesWonB++;
        }
        if (gamesWonA >= rules.gamesToWin) {
          pemenangPertandingan = Side.a;
        } else if (gamesWonB >= rules.gamesToWin) {
          pemenangPertandingan = Side.b;
        }

        // Siapkan game berikutnya: skor nol, pemenang game servis duluan,
        // dan susunan pemain kembali ke awal.
        scoreA = 0;
        scoreB = 0;
        indexGame++;
        rallyGameIni = <String>[];
        server = pemenangGame;
        kananA = 0;
        kananB = 0;
      }
    }

    if (pemenangPertandingan == null) {
      games.add(
        GameScore(
          index: indexGame,
          scoreA: scoreA,
          scoreB: scoreB,
          rallies: List.unmodifiable(rallyGameIni),
        ),
      );
    }

    final serve = pemenangPertandingan != null
        ? null
        : _posisiServis(
            type: type,
            server: server,
            serverScore: server == Side.a ? scoreA : scoreB,
            kananA: kananA,
            kananB: kananB,
          );

    return MatchState(
      rules: rules,
      type: type,
      firstServer: firstServer,
      rallies: List.unmodifiable(ralliesTerpakai),
      games: List.unmodifiable(games),
      gamesWonA: gamesWonA,
      gamesWonB: gamesWonB,
      winner: pemenangPertandingan,
      serve: serve,
      ignoredRallyCount: diabaikan,
    );
  }

  /// Keadaan pertandingan yang tersimpan.
  MatchState stateOf(Match match) => compute(
    type: match.type,
    firstServer: match.firstServer,
    rallies: match.rallies,
  );

  /// Apakah rally masih boleh ditambah?
  bool canAddRally(Match match) => stateOf(match).canAddRally;

  /// Menambah satu rally. Melempar [MatchFinishedException] bila pertandingan
  /// sudah selesai. [at] hanya untuk mengisi `finishedAt` (memudahkan test).
  Match addRally(Match match, Side rallyWinner, {DateTime? at}) {
    final sebelum = stateOf(match);
    if (!sebelum.canAddRally) {
      throw const MatchFinishedException();
    }
    final rallies = [...sebelum.rallies, rallyWinner.code];
    return _terapkan(match, rallies, at: at);
  }

  /// Membatalkan rally terakhir. Boleh dipakai walau pertandingan sudah
  /// selesai; pertandingan kembali berjalan.
  Match undoLast(Match match) {
    final sebelum = stateOf(match);
    if (!sebelum.canUndo) {
      throw const NoRallyToUndoException();
    }
    final rallies = sebelum.rallies.sublist(0, sebelum.rallies.length - 1);
    return _terapkan(match, rallies);
  }

  /// Daftar rally mentah tanpa objek [Match]: menambah satu rally.
  List<String> addRallyTo(
    List<String> rallies,
    Side rallyWinner, {
    required MatchType type,
    required Side firstServer,
  }) {
    final sebelum = compute(
      type: type,
      firstServer: firstServer,
      rallies: rallies,
    );
    if (!sebelum.canAddRally) {
      throw const MatchFinishedException();
    }
    return [...sebelum.rallies, rallyWinner.code];
  }

  Match _terapkan(Match match, List<String> rallies, {DateTime? at}) {
    final sesudah = compute(
      type: match.type,
      firstServer: match.firstServer,
      rallies: rallies,
    );
    return match.copyWith(
      rallies: sesudah.rallies,
      status: sesudah.status,
      winner: sesudah.winner,
      finishedAt: sesudah.isFinished ? (at ?? DateTime.now()) : null,
    );
  }

  ServePosition _posisiServis({
    required MatchType type,
    required Side server,
    required int serverScore,
    required int kananA,
    required int kananB,
  }) {
    final court = serviceCourt(serverScore);
    if (type == MatchType.singles) {
      // Tunggal: hanya satu pemain per sisi, jadi index selalu 0.
      return ServePosition(
        server: server,
        court: court,
        serverPlayerIndex: 0,
        receiverPlayerIndex: 0,
      );
    }
    final kananServer = server == Side.a ? kananA : kananB;
    final kananPenerima = server == Side.a ? kananB : kananA;
    final diKanan = court == ServiceCourt.kanan;
    return ServePosition(
      server: server,
      court: court,
      // Yang servis adalah pemain yang sedang berdiri di kotak tersebut;
      // penerimanya pemain lawan di kotak dengan nama yang sama (diagonal).
      serverPlayerIndex: diKanan ? kananServer : 1 - kananServer,
      receiverPlayerIndex: diKanan ? kananPenerima : 1 - kananPenerima,
    );
  }
}
