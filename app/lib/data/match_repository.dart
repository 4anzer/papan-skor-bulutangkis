import 'package:sqflite/sqflite.dart';

import '../badminton_core.dart';
import 'app_database.dart';

class MatchRepository {
  const MatchRepository(this._storage, this._engine);

  final AppDatabase _storage;
  final MatchEngine _engine;

  Future<List<Match>> list() async {
    final db = await _storage.database;
    final rows = await db.query(
      AppDatabase.matchesTable,
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(Match.fromMap).toList(growable: false);
  }

  Future<Match?> find(int id) async => _find(await _storage.database, id);

  Future<Match?> _find(DatabaseExecutor db, int id) async {
    final rows = await db.query(
      AppDatabase.matchesTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Match.fromMap(rows.single);
  }

  Future<Match> create(Match match) async {
    final ids = [...match.sideA, ...match.sideB];
    final playersPerSide = match.type.playersPerSide;
    if (match.sideA.length != playersPerSide ||
        match.sideB.length != playersPerSide ||
        ids.toSet().length != ids.length) {
      throw ArgumentError('Susunan pemain tidak valid');
    }

    final db = await _storage.database;
    return db.transaction((txn) async {
      final placeholders = List.filled(ids.length, '?').join(', ');
      final players = await txn.query(
        AppDatabase.playersTable,
        columns: ['id', 'name'],
        where: 'id IN ($placeholders)',
        whereArgs: ids,
      );
      if (players.length != ids.length) {
        throw StateError('Pemain tidak ditemukan');
      }
      final names = {
        for (final player in players)
          player['id'] as int: player['name'] as String,
      };
      final snapshot = match.copyWith(
        sideANames: match.sideA.map((id) => names[id]!).toList(growable: false),
        sideBNames: match.sideB.map((id) => names[id]!).toList(growable: false),
      );
      final values = snapshot.toMap()..remove('id');
      final id = await txn.insert(AppDatabase.matchesTable, values);
      return snapshot.copyWith(id: id);
    });
  }

  Future<Match> addRally(int id, Side winner) =>
      _changeScore(id, (match) => _engine.addRally(match, winner));

  Future<Match> undoLast(int id) => _changeScore(id, _engine.undoLast);

  Future<Match> _changeScore(int id, Match Function(Match) change) async {
    final db = await _storage.database;
    return db.transaction((txn) async {
      final match = await _find(txn, id);
      if (match == null) throw StateError('Pertandingan $id tidak ditemukan');
      final updated = change(match);
      final values = updated.toMap();
      await txn.update(
        AppDatabase.matchesTable,
        {
          'rallies': values['rallies'],
          'status': values['status'],
          'winner': values['winner'],
          'finished_at': values['finished_at'],
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      return updated;
    });
  }

  Future<void> updateDetails(
    int id, {
    required String? tournament,
    required String? notes,
  }) async {
    final db = await _storage.database;
    final count = await db.update(
      AppDatabase.matchesTable,
      {'tournament': tournament, 'notes': notes},
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) throw StateError('Pertandingan $id tidak ditemukan');
  }

  Future<void> delete(int id) async {
    final db = await _storage.database;
    await db.delete(AppDatabase.matchesTable, where: 'id = ?', whereArgs: [id]);
  }
}
