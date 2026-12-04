# API publik `badminton_core` (untuk layar / Kairo)

Satu import saja: `import 'package:badminton_core/badminton_core.dart';`
(di app Flutter nanti: `package:<nama_app>/badminton_core.dart`).

## Model

```dart
enum Side { a, b }              // .code 'A'/'B', .opponent, Side.parse(x), Side.tryParse(x)
enum MatchType { singles, doubles }  // .playersPerSide (1/2), .label ('Tunggal'/'Ganda'), MatchType.tryParse
enum MatchStatus { inProgress, finished }  // .code 'in_progress'/'finished', MatchStatus.tryParse

class Player {
  Player({int? id, required String name, String? club, required DateTime createdAt});
  Player.fromMap(Map<String, Object?> map);
  static const List<String> columns;      // ['id','name','club','created_at']
  Map<String, Object?> toMap();
  Player copyWith({Object? id, String? name, Object? club, DateTime? createdAt});
  // == dan hashCode sudah ada
}

class Match {
  Match({int? id, required MatchType type, required List<int> sideA,
         required List<int> sideB, required Side firstServer,
         List<String> rallies = const [], MatchStatus status = MatchStatus.inProgress,
         Side? winner, String? tournament, String? notes,
         required DateTime createdAt, DateTime? finishedAt});
  Match.fromMap(Map<String, Object?> map);
  static const List<String> columns;
  bool get isFinished;
  List<int> playersOf(Side side);
  Map<String, Object?> toMap();
  Match copyWith({...});   // kirim null secara sengaja untuk mengosongkan notes/tournament/winner/finishedAt
}
```

`copyWith` memakai penanda internal, jadi `match.copyWith(notes: null)` benar-benar
mengosongkan catatan, sementara `match.copyWith(tournament: 'UAS')` tidak menyentuh
catatan.

Kunci map (kontrak database):

- `players`: `id` (hanya bila sudah ada), `name`, `club`, `created_at`.
- `matches`: `id` (hanya bila sudah ada), `type` `'singles'|'doubles'`,
  `side_a`/`side_b` `'10'` atau `'10,11'`, `first_server` `'A'|'B'`,
  `rallies` `'ABBA'` (kosong `''`), `status` `'in_progress'|'finished'`,
  `winner` `'A'|'B'|null`, `tournament`, `notes`, `created_at`, `finished_at`.
- `created_at`/`finished_at` adalah teks ISO-8601 UTC
  (`2026-12-04T02:30:00.000Z`) dan dibaca kembali sebagai waktu lokal.

## Aturan

```dart
class BadmintonRules {
  const BadmintonRules({int pointsToWin = 21, int minLead = 2,
                        int maxPoints = 30, int gamesToWin = 2});
  static const BadmintonRules standard;
  static const int defaultPointsToWin, defaultMinLead, defaultMaxPoints, defaultGamesToWin;
  final int pointsToWin, minLead, maxPoints, gamesToWin;
  int get maxGames;                 // best of 3 -> 3
  BadmintonRules copyWith({...});
}

enum ServiceCourt { kanan, kiri }   // .label 'Kanan'/'Kiri'

bool isGameOver(int a, int b, {BadmintonRules rules = BadmintonRules.standard});
Side? gameWinner(int a, int b, {BadmintonRules rules = BadmintonRules.standard});
ServiceCourt serviceCourt(int serverScore);      // genap -> kanan, ganjil -> kiri
bool isDeciderNeeded(int gamesA, int gamesB, {BadmintonRules rules = BadmintonRules.standard});
```

## Mesin skor

```dart
class MatchEngine {
  const MatchEngine({BadmintonRules rules = BadmintonRules.standard});
  final BadmintonRules rules;

  MatchState compute({required MatchType type, required Side firstServer,
                      required List<String> rallies});
  MatchState stateOf(Match match);

  bool canAddRally(Match match);
  Match addRally(Match match, Side rallyWinner, {DateTime? at});  // throw MatchFinishedException
  Match undoLast(Match match);                                    // throw NoRallyToUndoException
  List<String> addRallyTo(List<String> rallies, Side rallyWinner,
                          {required MatchType type, required Side firstServer});
}

class MatchFinishedException implements Exception { String get message; }
class NoRallyToUndoException implements Exception { String get message; }
```

`addRally`/`undoLast` mengembalikan `Match` baru yang `status`, `winner`, dan
`finishedAt`-nya sudah benar, jadi hasilnya bisa langsung disimpan ke sqflite.

## Keadaan untuk tampilan

```dart
class GameScore {
  int index;  int number;              // number mulai dari 1
  int scoreA, scoreB;  Side? winner;
  List<String> rallies;                // rally game ini saja
  bool get isFinished;
  int scoreOf(Side side);
}

class ServePosition {
  Side server;  Side get receiver;
  ServiceCourt court;
  int serverPlayerIndex, receiverPlayerIndex;   // index di Match.playersOf(...); tunggal selalu 0
}

class MatchState {
  BadmintonRules rules;  MatchType type;  Side firstServer;
  List<String> rallies;                 // rally yang terpakai
  List<GameScore> games;                // game selesai, lalu game berjalan bila ada
  GameScore? get currentGame;           // null bila pertandingan selesai
  GameScore get lastGame;
  int currentScoreA, currentScoreB;
  int gamesWonA, gamesWonB;  int gamesWonBy(Side side);
  Side? winner;  bool get isFinished;  MatchStatus get status;
  ServePosition? serve;                 // null bila selesai
  bool get isDecider;                   // game penentu (kedudukan 1-1)
  bool get canAddRally, canUndo;
  int ignoredRallyCount;                // > 0 hanya untuk data rusak
}
```

## Statistik bonus

```dart
class StreakSummary { int sideA, sideB; int of(Side side); Side? get best; }

class StreakStats {
  StreakStats.of(MatchState state);
  StreakSummary overall;                // boleh melewati batas game
  List<StreakSummary> perGame;          // urutan sama dengan MatchState.games
  static StreakSummary hitung(List<String> rallies);
}
```

## Contoh pemakaian di layar skor

```dart
const engine = MatchEngine();                 // atau MatchEngine(rules: ...)
var state = engine.stateOf(match);

// papan skor
final a = state.currentScoreA, b = state.currentScoreB;
final serveLabel = state.serve == null
    ? 'Selesai'
    : 'Servis ${state.serve!.server.code} dari ${state.serve!.court.label}';
final namaServer = match.playersOf(state.serve!.server)[state.serve!.serverPlayerIndex];

// tombol poin
if (state.canAddRally) {
  match = engine.addRally(match, Side.a);     // lalu simpan match ke database
}
// tombol batal
if (state.canUndo) {
  match = engine.undoLast(match);
}
```
