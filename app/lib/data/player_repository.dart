import '../badminton_core.dart';
import 'app_database.dart';

class PlayerInActiveMatch implements Exception {
  const PlayerInActiveMatch();
}

class PlayerRepository {
  const PlayerRepository(this._storage);

  final AppDatabase _storage;

  Future<List<Player>> list() async {
    final db = await _storage.database;
    final rows = await db.query(AppDatabase.playersTable);
    return rows.map(Player.fromMap).toList()..sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return byName != 0 ? byName : a.id!.compareTo(b.id!);
    });
  }

  Future<Player> save(Player player) async {
    final db = await _storage.database;
    final id = player.id;
    final values = player.toMap()..remove('id');
    if (id == null) {
      return player.copyWith(
        id: await db.insert(AppDatabase.playersTable, values),
      );
    }
    final count = await db.update(
      AppDatabase.playersTable,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count == 0) throw StateError('Pemain $id tidak ditemukan');
    return player;
  }

  Future<void> delete(int id) async {
    final db = await _storage.database;
    await db.transaction((txn) async {
      final ongoing = await txn.query(
        AppDatabase.matchesTable,
        where: 'status IN (?, ?)',
        whereArgs: [MatchStatus.inProgress.code, MatchStatus.inProgress.name],
      );
      final isPlaying = ongoing
          .map(Match.fromMap)
          .any((match) => match.sideA.contains(id) || match.sideB.contains(id));
      if (isPlaying) throw const PlayerInActiveMatch();
      await txn.delete(
        AppDatabase.playersTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}
