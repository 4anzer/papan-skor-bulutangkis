import 'package:flutter_test/flutter_test.dart';
import 'package:skor_bulutangkis/badminton_core.dart';
import 'package:skor_bulutangkis/data/app_database.dart';
import 'package:skor_bulutangkis/data/match_repository.dart';
import 'package:skor_bulutangkis/data/player_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('menyimpan nama, menjaga pertandingan aktif, dan mengubah skor secara atomik', () async {
    final database = AppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(database.close);
    final players = PlayerRepository(database);
    const rules = BadmintonRules(
      pointsToWin: 2,
      minLead: 1,
      maxPoints: 3,
      gamesToWin: 1,
    );
    final matches = MatchRepository(database, const MatchEngine(rules: rules));
    final createdAt = DateTime(2026, 12, 4);
    final a = await players.save(Player(name: 'Ayu', createdAt: createdAt));
    final b = await players.save(Player(name: 'Budi', createdAt: createdAt));
    final match = await matches.create(
      Match(
        type: MatchType.singles,
        sideA: [a.id!],
        sideB: [b.id!],
        firstServer: Side.a,
        createdAt: createdAt,
      ),
    );
    final id = match.id!;
    expect(match.sideANames, ['Ayu']);
    await expectLater(
      players.delete(a.id!),
      throwsA(isA<PlayerInActiveMatch>()),
    );

    await Future.wait([
      matches.addRally(id, Side.a),
      matches.updateDetails(id, tournament: 'Piala 2026', notes: 'Final'),
      matches.addRally(id, Side.a),
    ]);
    final finished = (await matches.find(id))!;
    expect(finished.rallies, ['A', 'A']);
    expect(finished.winner, Side.a);
    expect(finished.notes, 'Final');
    expect(finished.tournament, 'Piala 2026');
    await players.delete(a.id!);
    expect((await matches.find(id))!.sideANames, ['Ayu']);

    final reopened = await matches.undoLast(id);
    expect(reopened.isFinished, isFalse);
    expect(reopened.winner, isNull);
    expect(reopened.finishedAt, isNull);
    expect(reopened.sideANames, ['Ayu']);
  });
}
