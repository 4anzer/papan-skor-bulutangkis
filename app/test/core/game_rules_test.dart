import 'package:skor_bulutangkis/badminton_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('contoh uji wajib dari dosen', () {
    test('21-19 game selesai dan dimenangkan A', () {
      expect(isGameOver(21, 19), isTrue);
      expect(gameWinner(21, 19), Side.a);
    });

    test('21-20 game belum selesai karena selisih baru 1', () {
      expect(isGameOver(21, 20), isFalse);
      expect(gameWinner(21, 20), isNull);
    });

    test('22-20 game selesai', () {
      expect(isGameOver(22, 20), isTrue);
      expect(gameWinner(22, 20), Side.a);
    });

    test('30-29 game selesai karena batas atas 30', () {
      expect(isGameOver(30, 29), isTrue);
      expect(gameWinner(29, 30), Side.b);
    });

    test('skor server 7 servis dari kiri, 8 dari kanan', () {
      expect(serviceCourt(7), ServiceCourt.kiri);
      expect(serviceCourt(8), ServiceCourt.kanan);
      expect(serviceCourt(0), ServiceCourt.kanan);
    });

    test('kedudukan game 1-1 berarti game ketiga dimainkan', () {
      expect(isDeciderNeeded(1, 1), isTrue);
      expect(isDeciderNeeded(1, 0), isFalse);
      expect(isDeciderNeeded(0, 0), isFalse);
    });
  });

  group('aturan game lainnya', () {
    test('29-29 belum selesai, poin ke-30 yang menentukan', () {
      expect(isGameOver(29, 29), isFalse);
      expect(gameWinner(29, 29), isNull);
      expect(isGameOver(30, 29), isTrue);
    });

    test('20-20 dan 0-0 belum selesai', () {
      expect(isGameOver(20, 20), isFalse);
      expect(isGameOver(0, 0), isFalse);
      expect(isGameOver(20, 18), isFalse);
    });

    test('skor negatif ditolak', () {
      expect(() => isGameOver(-1, 5), throwsArgumentError);
      expect(() => serviceCourt(-1), throwsArgumentError);
    });
  });
}
