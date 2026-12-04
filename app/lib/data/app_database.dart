import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/map_utils.dart';

class AppDatabase {
  AppDatabase({this._factory, this._path});

  static const schemaVersion = 2;
  static const playersTable = 'players';
  static const matchesTable = 'matches';

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _opening;
  Future<void>? _closing;

  Future<Database> get database async {
    final closing = _closing;
    if (closing != null) await closing;

    final opening = _opening ??= _open();
    try {
      return await opening;
    } catch (_) {
      if (identical(_opening, opening)) _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path =
        _path ??
        p.join(await factory.getDatabasesPath(), 'skor_bulutangkis.db');

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      ),
    );
  }

  static Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $playersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        club TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $matchesTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        side_a TEXT NOT NULL,
        side_b TEXT NOT NULL,
        side_a_names TEXT NOT NULL DEFAULT '',
        side_b_names TEXT NOT NULL DEFAULT '',
        first_server TEXT NOT NULL,
        rallies TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL,
        winner TEXT,
        tournament TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        finished_at TEXT
      )
    ''');
  }

  static Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion >= 2) return;

    // Some v1 builds already captured player names. Preserve those snapshots.
    final columns = await db.rawQuery('PRAGMA table_info($matchesTable)');
    final existing = columns.map((column) => column['name']).toSet();
    final missing = [
      'side_a',
      'side_b',
    ].where((side) => !existing.contains('${side}_names')).toList();
    if (missing.isEmpty) return;

    for (final side in missing) {
      await db.execute(
        "ALTER TABLE $matchesTable ADD COLUMN ${side}_names TEXT NOT NULL DEFAULT ''",
      );
    }

    final players = await db.query(playersTable, columns: ['id', 'name']);
    final names = {
      for (final player in players)
        player['id'] as int: player['name'] as String,
    };
    final matches = await db.query(matchesTable, columns: ['id', ...missing]);
    for (final match in matches) {
      final snapshots = <String, String>{};
      for (final side in missing) {
        final sideNames = parsePlayerIds(match[side]).map((id) => names[id]);
        // Keep slots aligned in doubles when a former player no longer exists.
        if (sideNames.any((name) => name == null || name.trim().isEmpty)) {
          continue;
        }
        snapshots['${side}_names'] = encodeNames(sideNames.whereType<String>());
      }
      if (snapshots.isEmpty) continue;
      await db.update(
        matchesTable,
        snapshots,
        where: 'id = ?',
        whereArgs: [match['id']],
      );
    }
  }

  Future<void> close() async {
    final existingClose = _closing;
    if (existingClose != null) return existingClose;

    final opening = _opening;
    if (opening == null) return;

    final closing = opening.then((db) => db.close());
    _closing = closing;
    try {
      await closing;
    } finally {
      _opening = null;
      _closing = null;
    }
  }
}
