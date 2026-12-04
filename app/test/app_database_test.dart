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

    expect(await db.getVersion(), AppDatabase.schemaVersion);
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

  for (final hasSnapshots in [false, true]) {
    test('upgrades a v1 database with name snapshots: $hasSnapshots', () async {
      final folder = await Directory.systemTemp.createTemp('skor_v1_');
      addTearDown(() => folder.delete(recursive: true));
      final path = p.join(folder.path, 'test.db');
      final legacy = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''
              CREATE TABLE players (
                id INTEGER PRIMARY KEY, name TEXT NOT NULL, club TEXT,
                created_at TEXT NOT NULL
              )
            ''');
            await db.execute('''
              CREATE TABLE matches (
                id INTEGER PRIMARY KEY, type TEXT NOT NULL,
                side_a TEXT NOT NULL, side_b TEXT NOT NULL,
                ${hasSnapshots ? 'side_a_names TEXT NOT NULL, side_b_names TEXT NOT NULL,' : ''}
                first_server TEXT NOT NULL, rallies TEXT NOT NULL DEFAULT '',
                status TEXT NOT NULL, winner TEXT, tournament TEXT, notes TEXT,
                created_at TEXT NOT NULL, finished_at TEXT
              )
            ''');
          },
        ),
      );
      try {
        const date = '2026-12-04T00:00:00Z';
        for (final name in ['Ayu', 'Budi', 'Citra']) {
          await legacy.insert('players', {'name': name, 'created_at': date});
        }
        await legacy.insert('matches', {
          'type': 'doubles',
          'side_a': '2,1',
          'side_b': '99,3',
          if (hasSnapshots) ...{
            'side_a_names': 'Budi Lama|Ayu Lama',
            'side_b_names': 'Dewi|Citra',
          },
          'first_server': 'A',
          'rallies': 'ABBA',
          'status': 'finished',
          'notes': 'Pertandingan lama',
          'created_at': date,
        });
      } finally {
        await legacy.close();
      }

      final appDatabase = AppDatabase(factory: databaseFactoryFfi, path: path);
      addTearDown(appDatabase.close);
      final db = await appDatabase.database;
      expect(await db.getVersion(), 2);
      final match = (await db.query('matches')).single;
      expect(
        match['side_a_names'],
        hasSnapshots ? 'Budi Lama|Ayu Lama' : 'Budi|Ayu',
      );
      expect(match['side_b_names'], hasSnapshots ? 'Dewi|Citra' : '');
      expect(match['rallies'], 'ABBA');
      expect(match['notes'], 'Pertandingan lama');
      expect(await db.query('players'), hasLength(3));
    });
  }
}
