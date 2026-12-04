import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../badminton_core.dart';
import '../data/app_database.dart';
import '../data/match_repository.dart';
import '../data/player_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final matchEngineProvider = Provider<MatchEngine>((ref) => const MatchEngine());

final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return PlayerRepository(ref.watch(appDatabaseProvider));
});

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(matchEngineProvider),
  );
});

final playersProvider = AsyncNotifierProvider<PlayersController, List<Player>>(
  PlayersController.new,
);

class PlayersController extends AsyncNotifier<List<Player>> {
  @override
  Future<List<Player>> build() => ref.watch(playerRepositoryProvider).list();

  Future<Player> save(Player player) async {
    final saved = await ref.read(playerRepositoryProvider).save(player);
    if (ref.mounted) ref.invalidateSelf();
    return saved;
  }

  Future<void> delete(int id) async {
    await ref.read(playerRepositoryProvider).delete(id);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final matchesProvider = AsyncNotifierProvider<MatchesController, List<Match>>(
  MatchesController.new,
);

final matchProvider = FutureProvider.autoDispose.family<Match?, int>((ref, id) {
  return ref.watch(matchRepositoryProvider).find(id);
});

class MatchesController extends AsyncNotifier<List<Match>> {
  @override
  Future<List<Match>> build() => ref.watch(matchRepositoryProvider).list();

  Future<Match> create(Match match) async {
    final created = await ref.read(matchRepositoryProvider).create(match);
    _refresh(created.id!);
    return created;
  }

  Future<Match> addRally(int id, Side winner) async {
    final updated = await ref
        .read(matchRepositoryProvider)
        .addRally(id, winner);
    _refresh(id);
    return updated;
  }

  Future<Match> undoLast(int id) async {
    final updated = await ref.read(matchRepositoryProvider).undoLast(id);
    _refresh(id);
    return updated;
  }

  Future<void> updateDetails(
    int id, {
    required String? tournament,
    required String? notes,
  }) async {
    await ref
        .read(matchRepositoryProvider)
        .updateDetails(id, tournament: tournament, notes: notes);
    _refresh(id);
  }

  Future<void> delete(int id) async {
    await ref.read(matchRepositoryProvider).delete(id);
    _refresh(id);
  }

  void _refresh(int id) {
    if (!ref.mounted) return;
    ref.invalidate(matchProvider(id));
    ref.invalidateSelf();
  }
}
