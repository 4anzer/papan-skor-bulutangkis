import 'package:skor_bulutangkis/badminton_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantu_uji.dart';

void main() {
  group('Player', () {
    final pemain = Player(
      id: 3,
      name: 'Meindra',
      club: 'PB Denpasar',
      createdAt: DateTime(2026, 12, 4, 9, 30),
    );

    test('toMap/fromMap round trip', () {
      final hasil = Player.fromMap(pemain.toMap());

      expect(hasil, pemain);
      expect(pemain.toMap()['created_at'], isA<String>());
    });

    test('kolom club kosong dibaca sebagai null', () {
      final hasil = Player.fromMap({
        'id': 1,
        'name': '  Gde  ',
        'club': '   ',
        'created_at': '2026-12-04T02:30:00.000Z',
      });

      expect(hasil.name, 'Gde');
      expect(hasil.club, isNull);
    });

    test('id tidak ikut ke map selama belum disimpan', () {
      final baru = pemain.copyWith(id: null);

      expect(baru.toMap().containsKey('id'), isFalse);
      expect(pemain.toMap()['id'], 3);
      expect(Player.fromMap(baru.toMap()).id, isNull);
    });

    test('copyWith bisa mengosongkan club dan menjaga nilai lain', () {
      final tanpaKlub = pemain.copyWith(club: null);

      expect(tanpaKlub.club, isNull);
      expect(tanpaKlub.name, 'Meindra');
      expect(pemain.copyWith(name: 'Putu').club, 'PB Denpasar');
    });
  });

  group('Match', () {
    test('toMap menyimpan daftar sebagai teks untuk sqflite', () {
      final match = matchOf(
        type: MatchType.doubles,
        firstServer: Side.b,
        rallies: r('ABBA'),
      ).copyWith(tournament: 'UAS Cup', notes: 'lapangan 2');

      final map = match.toMap();

      expect(map['type'], 'doubles');
      expect(map['side_a'], '10,11');
      expect(map['side_b'], '20,21');
      expect(map['first_server'], 'B');
      expect(map['rallies'], 'ABBA');
      expect(map['status'], 'in_progress');
      expect(map['winner'], isNull);
      expect(map['tournament'], 'UAS Cup');
      expect(map['notes'], 'lapangan 2');
    });

    test('toMap/fromMap round trip termasuk waktu dan pemenang', () {
      final match = finishedMatch();
      final hasil = Match.fromMap(match.toMap());

      expect(hasil.toMap(), match.toMap());
      expect(hasil.rallies, match.rallies);
      expect(hasil.sideA, match.sideA);
      expect(hasil.winner, Side.a);
      expect(hasil.status, MatchStatus.finished);
      expect(hasil.createdAt, match.createdAt);
      expect(hasil.finishedAt, match.finishedAt);
    });

    test('id tidak ikut ke map selama belum disimpan', () {
      final baru = matchOf().copyWith(id: null);

      expect(baru.toMap().containsKey('id'), isFalse);
      expect(matchOf().toMap()['id'], 1);
      expect(Match.fromMap(baru.toMap()).id, isNull);
    });

    test(
      'status finished dan rally kosong ditulis sesuai kontrak database',
      () {
        expect(matchOf().toMap()['rallies'], '');
        expect(finishedMatch().toMap()['status'], 'finished');
        expect(finishedMatch().toMap()['winner'], 'A');
        expect(matchOf(type: MatchType.singles).toMap()['side_a'], '10');
      },
    );

    test('salinan nama disimpan dengan pemisah |', () {
      final map = matchOf(type: MatchType.doubles).toMap();

      expect(map['side_a_names'], 'Made Arya Putra|Putu Agus Wirawan');
      expect(map['side_b_names'], 'Ketut Dwi Santika|Komang Yoga Pratama');
      // Kolom NOT NULL: tanpa nama pun tetap teks kosong, bukan null.
      expect(
        matchOf().copyWith(sideANames: const []).toMap()['side_a_names'],
        '',
      );
    });

    test('nama dengan koma tetap utuh lewat round trip', () {
      final match = matchOf().copyWith(
        sideANames: const ['Santika, Ketut Dwi'],
        sideBNames: const ['Wirawan'],
      );
      final hasil = Match.fromMap(match.toMap());

      expect(hasil.sideANames, ['Santika, Ketut Dwi']);
      expect(hasil.namesOf(Side.b), ['Wirawan']);
      expect(hasil.nameOf(Side.a, 0), 'Santika, Ketut Dwi');
      expect(hasil.nameOf(Side.a, 1), isNull);
    });

    test('nama tetap ada walau pemainnya sudah dihapus dari daftar', () {
      final match = Match.fromMap({
        ...matchOf(type: MatchType.doubles).toMap(),
        'side_a': '',
      });

      expect(match.sideA, isEmpty);
      expect(match.sideANames, hasLength(2));
      expect(match.nameOf(Side.a, 1), 'Putu Agus Wirawan');
    });

    test('fromMap juga menerima status gaya lama "inProgress"', () {
      final hasil = Match.fromMap({
        ...matchOf().toMap(),
        'status': 'inProgress',
      });

      expect(hasil.status, MatchStatus.inProgress);
      expect(MatchStatus.tryParse('in_progress'), MatchStatus.inProgress);
      expect(MatchStatus.finished.code, 'finished');
    });

    test('fromMap memaafkan baris lama yang nilainya kosong', () {
      final hasil = Match.fromMap({
        'id': 7,
        'type': 'DOUBLES',
        'side_a': '1, 2',
        'side_b': '',
        'first_server': 'b',
        'rallies': null,
        'status': null,
        'winner': '',
        'tournament': null,
        'notes': null,
        'created_at': null,
        'finished_at': null,
      });

      expect(hasil.type, MatchType.doubles);
      expect(hasil.sideA, [1, 2]);
      expect(hasil.sideB, isEmpty);
      expect(hasil.firstServer, Side.b);
      expect(hasil.rallies, isEmpty);
      expect(hasil.status, MatchStatus.inProgress);
      expect(hasil.winner, isNull);
    });

    test('copyWith bisa mengosongkan catatan', () {
      final match = matchOf().copyWith(notes: 'awal');

      expect(match.copyWith(notes: null).notes, isNull);
      expect(match.copyWith(tournament: 'UAS').notes, 'awal');
    });

    test('playersOf dan playersPerSide', () {
      final match = matchOf(type: MatchType.doubles);

      expect(match.playersOf(Side.a), [10, 11]);
      expect(match.playersOf(Side.b), [20, 21]);
      expect(match.type.playersPerSide, 2);
      expect(MatchType.singles.playersPerSide, 1);
    });
  });

  group('Side', () {
    test('parse dan lawan', () {
      expect(Side.parse('a'), Side.a);
      expect(Side.parse('B'), Side.b);
      expect(Side.a.opponent, Side.b);
      expect(Side.tryParse('C'), isNull);
      expect(() => Side.parse('C'), throwsFormatException);
    });
  });
}
