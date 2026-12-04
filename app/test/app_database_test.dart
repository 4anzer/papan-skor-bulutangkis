import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:skor_bulutangkis/data/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('creates the required SQLite schema and rally default', () async {
    final appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    addTearDown(appDatabase.close);
    final db = await appDatabase.database;

    expect(await db.getVersion(), 1);
    final playerColumns = await db.rawQuery('PRAGMA table_info(players)');
    final matchColumns = await db.rawQuery('PRAGMA table_info(matches)');
    expect(playerColumns.map((column) => column['name']), [
      'id',
      'name',
      'club',
      'created_at',
    ]);
    expect(matchColumns.map((column) => column['name']), [
      'id',
      'type',
      'side_a',
      'side_b',
      'side_a_names',
      'side_b_names',
      'first_server',
      'rallies',
      'status',
      'winner',
      'tournament',
      'notes',
      'created_at',
      'finished_at',
    ]);

    await db.insert('matches', {
      'type': 'singles',
      'side_a': '1',
      'side_b': '2',
      'side_a_names': 'Ayu',
      'side_b_names': 'Budi',
      'first_server': 'A',
      'status': 'in_progress',
      'created_at': '2026-12-04T00:00:00Z',
    });
    final match = (await db.query('matches')).single;
    expect(match['id'], 1);
    expect(match['rallies'], '');
    expect(match['finished_at'], isNull);

    await expectLater(
      db.insert('players', {'created_at': '2026-12-04T00:00:00Z'}),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('reopens a file database with its existing data', () async {
    final folder = await Directory.systemTemp.createTemp('skor_bulutangkis_');
    addTearDown(() => folder.delete(recursive: true));
    final appDatabase = AppDatabase(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, 'test.db'),
    );
    addTearDown(appDatabase.close);
    final connections = await Future.wait([
      appDatabase.database,
      appDatabase.database,
    ]);
    expect(identical(connections.first, connections.last), isTrue);
    await connections.first.insert('players', {
      'name': 'Ayu',
      'created_at': '2026-12-04T00:00:00Z',
    });

    await appDatabase.close();
    final reopened = await appDatabase.database;
    final player = (await reopened.query('players')).single;
    expect(player['name'], 'Ayu');
  });
}
