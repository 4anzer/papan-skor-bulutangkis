import 'package:flutter_test/flutter_test.dart';
import 'package:skor_bulutangkis/badminton_core.dart';

void main() {
  group('validatePlayerName', () {
    test('nama wajar lolos, termasuk huruf beraksen dan tanda baca', () {
      expect(validatePlayerName('Made Arya Putra'), isNull);
      expect(validatePlayerName('  Putu Agus  '), isNull);
      expect(validatePlayerName('José Ramón'), isNull);
      expect(validatePlayerName("O'Brien"), isNull);
      expect(validatePlayerName('Anne-Marie'), isNull);
      expect(validatePlayerName('I B. Kresna'), isNull);
    });

    test('kosong memakai pesan wajib', () {
      expect(validatePlayerName(null), FormMessages.errNameEmpty);
      expect(validatePlayerName(''), FormMessages.errNameEmpty);
      expect(validatePlayerName('   '), FormMessages.errNameEmpty);
    });

    test('angka punya pesan sendiri', () {
      expect(validatePlayerName('Agus 2'), FormMessages.errNameDigit);
      expect(validatePlayerName('A1'), FormMessages.errNameDigit);
    });

    test('terlalu pendek dan terlalu panjang', () {
      expect(validatePlayerName('A'), FormMessages.errNameShort);
      expect(
        validatePlayerName('A' * (FormLimits.nameMax + 1)),
        FormMessages.errNameLong,
      );
      expect(validatePlayerName('A' * FormLimits.nameMax), isNull);
    });

    test('karakter lain dan spasi ganda ditolak', () {
      expect(validatePlayerName('Agus @ PB'), FormMessages.errNameChar);
      expect(validatePlayerName('Agus_Wirawan'), FormMessages.errNameChar);
      expect(validatePlayerName('Made  Arya'), FormMessages.errNameChar);
      expect(validatePlayerName('李雷'), FormMessages.errNameChar);
    });
  });

  group('validateClub', () {
    test('opsional', () {
      expect(validateClub(null), isNull);
      expect(validateClub(''), isNull);
      expect(validateClub('  '), isNull);
      expect(validateClub('PB Denpasar'), isNull);
    });

    test('batas panjang dan karakter memakai pesan klub', () {
      expect(validateClub('P'), FormMessages.errClubShort);
      expect(
        validateClub('P' * (FormLimits.clubMax + 1)),
        FormMessages.errClubLong,
      );
      expect(validateClub('PB 2026'), FormMessages.errClubChar);
      expect(validateClub('PB#1'), FormMessages.errClubChar);
    });
  });

  group('validateTournament', () {
    test('opsional, angka boleh', () {
      expect(validateTournament(null), isNull);
      expect(validateTournament(''), isNull);
      expect(validateTournament('Piala 2026'), isNull);
      expect(validateTournament('Liga-1 2026'), isNull);
    });

    test('batas 60 karakter dan karakter yang tidak boleh', () {
      expect(
        validateTournament('A' * (FormLimits.tournamentMax + 1)),
        FormMessages.errEvent,
      );
      expect(validateTournament('A' * FormLimits.tournamentMax), isNull);
      expect(validateTournament('Piala "Emas"'), FormMessages.errEventChar);
      expect(validateTournament('Piala / Emas'), FormMessages.errEventChar);
    });
  });

  group('validateNotes', () {
    test('opsional dan batas 200 karakter', () {
      expect(validateNotes(null), isNull);
      expect(validateNotes('Lapangan 2, angin dari timur.'), isNull);
      expect(validateNotes('a' * FormLimits.notesMax), isNull);
      expect(
        validateNotes('a' * (FormLimits.notesMax + 1)),
        FormMessages.errNote,
      );
    });

    test('karakter kontrol ditolak, baris baru masih boleh', () {
      expect(validateNotes('Baris satu\nbaris dua'), isNull);
      expect(validateNotes('Tab\there'), FormMessages.errNoteChar);
      expect(validateNotes('Nul\u0000'), FormMessages.errNoteChar);
    });
  });

  group('validateMatchSetup', () {
    test('tunggal: slot kosong per sisi', () {
      expect(
        validateMatchSetup(
          type: MatchType.singles,
          sideA: const [null],
          sideB: const [null],
          firstServer: Side.a,
        ),
        FormMessages.errPickA,
      );
      expect(
        validateMatchSetup(
          type: MatchType.singles,
          sideA: const [10],
          sideB: const [null],
          firstServer: Side.a,
        ),
        FormMessages.errPickB,
      );
      expect(
        validateMatchSetup(
          type: MatchType.singles,
          sideA: const [10],
          sideB: const [20],
          firstServer: Side.a,
        ),
        isNull,
      );
    });

    test('ganda: butuh dua pemain per sisi', () {
      expect(
        validateMatchSetup(
          type: MatchType.doubles,
          sideA: const [10, null],
          sideB: const [20, 21],
          firstServer: Side.b,
        ),
        FormMessages.errPickA2,
      );
      expect(
        validateMatchSetup(
          type: MatchType.doubles,
          sideA: const [10, 11],
          sideB: const [20, null],
          firstServer: Side.b,
        ),
        FormMessages.errPickB2,
      );
      expect(
        validateMatchSetup(
          type: MatchType.doubles,
          sideA: const [10, 11],
          sideB: const [20, 21],
          firstServer: Side.b,
        ),
        isNull,
      );
    });

    test('pemain dobel dan servis belum dipilih', () {
      expect(
        validateMatchSetup(
          type: MatchType.doubles,
          sideA: const [10, 11],
          sideB: const [10, 21],
          firstServer: Side.a,
        ),
        FormMessages.errDup,
      );
      expect(
        validateMatchSetup(
          type: MatchType.doubles,
          sideA: const [10, 10],
          sideB: const [20, 21],
          firstServer: Side.a,
        ),
        FormMessages.errDup,
      );
      expect(
        validateMatchSetup(
          type: MatchType.singles,
          sideA: const [10],
          sideB: const [20],
        ),
        FormMessages.errServe,
      );
    });

    test('isPlayerPicked untuk sheet pemilih', () {
      const sideA = <int?>[10, null];
      const sideB = <int?>[20, 21];

      expect(isPlayerPicked(10, sideA: sideA, sideB: sideB), isTrue);
      expect(isPlayerPicked(21, sideA: sideA, sideB: sideB), isTrue);
      expect(isPlayerPicked(99, sideA: sideA, sideB: sideB), isFalse);
    });
  });
}
