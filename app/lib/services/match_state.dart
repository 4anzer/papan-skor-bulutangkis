import '../models/match.dart';
import '../models/side.dart';
import 'badminton_rules.dart';
import 'game_rules.dart';

/// Skor satu game. Game yang sedang berjalan punya [winner] null.
class GameScore {
  const GameScore({
    required this.index,
    required this.scoreA,
    required this.scoreB,
    required this.rallies,
    this.winner,
  });

  /// Nomor game mulai dari 0.
  final int index;

  /// Nomor game untuk tampilan, mulai dari 1.
  int get number => index + 1;

  final int scoreA;
  final int scoreB;

  /// Rally yang masuk ke game ini saja.
  final List<String> rallies;

  final Side? winner;

  bool get isFinished => winner != null;

  int scoreOf(Side side) => side == Side.a ? scoreA : scoreB;

  @override
  String toString() =>
      'GameScore(game $number: $scoreA-$scoreB, winner: ${winner?.code})';
}

/// Siapa yang servis, dari kotak mana, dan siapa penerimanya.
class ServePosition {
  const ServePosition({
    required this.server,
    required this.court,
    required this.serverPlayerIndex,
    required this.receiverPlayerIndex,
  });

  /// Sisi yang servis.
  final Side server;

  /// Sisi yang menerima.
  Side get receiver => server.opponent;

  /// Kotak servis: kanan bila skor server genap.
  final ServiceCourt court;

  /// Index pemain dalam daftar id sisi server (0 atau 1; tunggal selalu 0).
  final int serverPlayerIndex;

  /// Index pemain dalam daftar id sisi penerima (0 atau 1; tunggal selalu 0).
  final int receiverPlayerIndex;

  @override
  String toString() =>
      'ServePosition(${server.code} dari ${court.name}, '
      'server #$serverPlayerIndex, penerima #$receiverPlayerIndex)';
}

/// Jenis poin penentu.
enum PointBannerKind { gamePoint, matchPoint }

/// Banner poin penentu. [side] null berarti kedua sisi sedang poin penentu.
class PointBanner {
  const PointBanner.gamePoint(Side this.side)
    : kind = PointBannerKind.gamePoint;

  const PointBanner.gamePointBoth()
    : kind = PointBannerKind.gamePoint,
      side = null;

  const PointBanner.matchPoint(Side this.side)
    : kind = PointBannerKind.matchPoint;

  const PointBanner.matchPointBoth()
    : kind = PointBannerKind.matchPoint,
      side = null;

  final PointBannerKind kind;

  /// Sisi yang sedang poin penentu, null bila kedua sisi.
  final Side? side;

  bool get isBoth => side == null;
  bool get isMatchPoint => kind == PointBannerKind.matchPoint;
  bool get isGamePoint => kind == PointBannerKind.gamePoint;

  @override
  bool operator ==(Object other) =>
      other is PointBanner && other.kind == kind && other.side == side;

  @override
  int get hashCode => Object.hash(kind, side);

  @override
  String toString() => 'PointBanner(${kind.name}, ${side?.code ?? 'keduanya'})';
}

/// Seluruh keadaan pertandingan yang dihitung ulang dari daftar rally.
class MatchState {
  const MatchState({
    required this.rules,
    required this.type,
    required this.firstServer,
    required this.rallies,
    required this.games,
    required this.gamesWonA,
    required this.gamesWonB,
    required this.winner,
    required this.serve,
    required this.ignoredRallyCount,
  });

  final BadmintonRules rules;
  final MatchType type;

  /// Sisi yang servis pada rally pertama game 1.
  final Side firstServer;

  /// Rally yang terpakai (rally berlebih setelah pertandingan selesai dibuang).
  final List<String> rallies;

  /// Semua game: game yang sudah selesai, lalu game berjalan bila ada.
  /// Pertandingan yang belum dimulai punya satu game 0-0.
  final List<GameScore> games;

  final int gamesWonA;
  final int gamesWonB;

  /// Pemenang pertandingan, null bila belum selesai.
  final Side? winner;

  /// Servis berikutnya, null bila pertandingan sudah selesai.
  final ServePosition? serve;

  /// Jumlah rally di akhir daftar yang diabaikan karena pertandingan sudah
  /// selesai (data lama yang rusak). Normalnya 0.
  final int ignoredRallyCount;

  bool get isFinished => winner != null;

  MatchStatus get status =>
      isFinished ? MatchStatus.finished : MatchStatus.inProgress;

  /// Game yang sedang dimainkan, null bila pertandingan sudah selesai.
  GameScore? get currentGame => isFinished ? null : games.last;

  /// Game terakhir yang ada, baik yang berjalan maupun yang baru selesai.
  GameScore get lastGame => games.last;

  int get currentScoreA => lastGame.scoreA;
  int get currentScoreB => lastGame.scoreB;

  int gamesWonBy(Side side) => side == Side.a ? gamesWonA : gamesWonB;

  /// Apakah game penentu sedang atau akan dimainkan (kedudukan game 1-1).
  bool get isDecider => isDeciderNeeded(gamesWonA, gamesWonB, rules: rules);

  /// Rally masih boleh ditambah hanya selama pertandingan belum selesai.
  bool get canAddRally => !isFinished;

  /// Masih ada rally yang bisa dibatalkan (termasuk setelah pertandingan
  /// selesai, sesuai keputusan di DECISIONS.md).
  bool get canUndo => rallies.isNotEmpty;

  /// Apakah [side] memenangkan game ini bila poin berikutnya miliknya?
  bool wouldWinGame(Side side) {
    final game = currentGame;
    if (game == null) return false;
    final a = game.scoreA + (side == Side.a ? 1 : 0);
    final b = game.scoreB + (side == Side.b ? 1 : 0);
    return gameWinner(a, b, rules: rules) == side;
  }

  /// Apakah [side] memenangkan pertandingan bila poin berikutnya miliknya?
  bool wouldWinMatch(Side side) =>
      wouldWinGame(side) && gamesWonBy(side) + 1 >= rules.gamesToWin;

  /// Banner poin penentu untuk papan skor, null bila tidak ada.
  /// Pertandingan diprioritaskan di atas game.
  PointBanner? get banner {
    if (isFinished) return null;

    final matchA = wouldWinMatch(Side.a);
    final matchB = wouldWinMatch(Side.b);
    if (matchA && matchB) return const PointBanner.matchPointBoth();
    if (matchA) return const PointBanner.matchPoint(Side.a);
    if (matchB) return const PointBanner.matchPoint(Side.b);

    final gameA = wouldWinGame(Side.a);
    final gameB = wouldWinGame(Side.b);
    if (gameA && gameB) return const PointBanner.gamePointBoth();
    if (gameA) return const PointBanner.gamePoint(Side.a);
    if (gameB) return const PointBanner.gamePoint(Side.b);

    return null;
  }

  @override
  String toString() {
    final ringkas = games.map((g) => '${g.scoreA}-${g.scoreB}').join(', ');
    return 'MatchState($ringkas | game $gamesWonA-$gamesWonB | '
        'winner: ${winner?.code ?? '-'})';
  }
}
