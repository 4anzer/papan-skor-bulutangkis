import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({this._factory, this._path});

  static const schemaVersion = 1;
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
        side_a_names TEXT NOT NULL,
        side_b_names TEXT NOT NULL,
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
