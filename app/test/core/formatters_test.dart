import 'package:flutter_test/flutter_test.dart';
import 'package:skor_bulutangkis/badminton_core.dart';

import 'bantu_uji.dart';

void main() {
  group('durasi', () {
    test('contoh dari DESIGN.md', () {
      expect(formatDuration(const Duration(seconds: 59)), 'kurang dari 1 mnt');
      expect(formatDuration(const Duration(minutes: 41)), '41 mnt');
      expect(formatDuration(const Duration(minutes: 65)), '1 jam 5 mnt');
    });

    test('dibulatkan ke bawah dan tidak pernah negatif', () {
      expect(
        formatDuration(const Duration(minutes: 41, seconds: 59)),
        '41 mnt',
      );
      expect(formatDuration(const Duration(minutes: 59)), '59 mnt');
      expect(formatDuration(const Duration(minutes: 60)), '1 jam 0 mnt');
      expect(formatDuration(Duration.zero), 'kurang dari 1 mnt');
      expect(formatDuration(const Duration(minutes: -5)), 'kurang dari 1 mnt');
    });

    test('yang masih berjalan memakai awalan Berlangsung', () {
      expect(
        formatLiveDuration(const Duration(minutes: 12)),
        'Berlangsung \u00b7 12 mnt',
      );
    });

    test('durasi pertandingan dari createdAt dan finishedAt', () {
      final selesai = matchOf(
        status: MatchStatus.finished,
        winner: Side.a,
        finishedAt: DateTime(2026, 12, 4, 10, 41, 30),
      );
      expect(matchDuration(selesai), const Duration(minutes: 41, seconds: 30));
      expect(formatMatchDuration(selesai), '41 mnt');

      final berjalan = matchOf();
      expect(
        formatMatchDuration(berjalan, now: DateTime(2026, 12, 4, 10, 12)),
        'Berlangsung \u00b7 12 mnt',
      );
      expect(
        formatMatchDuration(berjalan, now: DateTime(2026, 12, 4, 9)),
        'Berlangsung \u00b7 kurang dari 1 mnt',
      );
    });
  });

  group('tanggal dan jam', () {
    test('tanggal pendek dan panjang dengan bulan Indonesia', () {
      expect(formatShortDate(DateTime(2026, 12, 2)), '2 Des');
      expect(formatLongDate(DateTime(2026, 12, 2)), '2 Des 2026');
      expect(formatShortDate(DateTime(2026, 5, 17)), '17 Mei');
      expect(formatShortDate(DateTime(2026, 8, 1)), '1 Agu');
      expect(formatLongDate(DateTime(2026)), '1 Jan 2026');
    });

    test('dua belas nama bulan sesuai DESIGN.md', () {
      expect(monthNamesShort, [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ]);
    });

    test('jam 24 memakai titik', () {
      expect(formatTime24(DateTime(2026, 12, 2, 19, 40)), '19.40');
      expect(formatTime24(DateTime(2026, 12, 2, 9, 5)), '09.05');
    });
  });

  group('skor', () {
    test('memakai tanda pisah en, bukan tanda hubung', () {
      expect(formatScore(21, 19), '21\u201319');
      expect(formatScore(21, 19).contains('-'), isFalse);
      expect(enDash, '\u2013');
    });

    test('deretan skor game', () {
      const engine = MatchEngine();
      final state = engine.compute(
        type: MatchType.singles,
        firstServer: Side.a,
        rallies: [...ralliesForScore(21, 16), ...ralliesForScore(18, 21)],
      );

      expect(formatGameScore(state.games.first), '21\u201316');
      expect(
        formatGameScores(state.games.where((g) => g.isFinished)),
        '21\u201316, 18\u201321',
      );
    });
  });
}
