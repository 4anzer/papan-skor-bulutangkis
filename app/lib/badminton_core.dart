/// Logika bisnis papan skor bulutangkis: model, aturan, mesin skor, statistik.
/// Tidak ada ketergantungan ke Flutter, supaya bisa diuji dengan `dart test`.
library;

export 'models/map_utils.dart';
export 'models/match.dart';
export 'models/player.dart';
export 'models/side.dart';
export 'services/badminton_rules.dart';
export 'services/formatters.dart';
export 'services/game_rules.dart';
export 'services/match_engine.dart';
export 'services/match_state.dart';
export 'services/streak_stats.dart';
export 'services/validators.dart';
