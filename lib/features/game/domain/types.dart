// All fields are final. The external immutable annotation is unavailable.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

/// Allegiance for the final win check and team points.
enum Faction { good, infiltrator, solo }

/// A player's private role and its scoring faction.
enum Role {
  mortal(Faction.good),
  vampire(Faction.infiltrator),
  phantom(Faction.infiltrator),
  jester(Faction.solo),
  reaper(Faction.good);

  new(this.faction);

  /// Team membership persists after elimination.
  final Faction faction;
}

/// Difficulty metadata, independent of pair eligibility.
enum Level { mudah, sedang, sulit }

/// The manual clue timer never triggers a game command.
enum TimerDuration {
  off(0),
  seconds10(10),
  seconds15(15),
  seconds20(20);

  new(this.seconds);

  /// Zero disables the timer.
  final int seconds;
}

/// A safe, data-free rejection code, also thrown for failed preconditions.
enum Violation implements Exception {
  tooFewPlayers,
  playerCountMismatch,
  emptyName,
  duplicateName,
  invalidPlayerId,
  duplicateId,
  duplicateSeat,
  invalidSeat,
  missingVampire,
  invalidPhantom,
  invalidJester,
  invalidReaper,
  tooFewMortals,
  noMortalMajority,
  noGoodMajority,
  invalidRoundId,
  invalidPair,
  noEligiblePair,
  staleRevision,
  invalidPhase,
  cardAlreadyOpened,
  inactiveTarget,
  resultUnavailable,
}

/// Ordered equality for frozen domain lists.
bool sameItems<T>(List<T> left, List<T> right) {
  if (left.length != right.length) return false;
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) return false;
  }
  return true;
}

/// Role assignment equality is independent of database row order.
bool sameRoles(Map<String, Role> left, Map<String, Role> right) =>
    left.length == right.length &&
    left.entries.every((entry) => right[entry.key] == entry.value);

/// Order-independent hash corresponding to [sameRoles].
int rolesHash(Map<String, Role> roles) => Object.hashAllUnordered(
  roles.entries.map((entry) => (entry.key, entry.value)),
);

/// A stable identity with a display name and a seat for this round.
final class Player {
  /// Creates a Player value.
  const new({required this.id, required this.name, required this.seat});

  /// Stable across renames and seat changes.
  final String id;

  /// Display name.
  final String name;

  /// Zero-based position in the deal.
  final int seat;

  @override
  bool operator ==(Object other) =>
      other is Player &&
      id == other.id &&
      name == other.name &&
      seat == other.seat;

  @override
  int get hashCode => Object.hash(id, name, seat);
}

/// Role counts requested during setup.
final class RoleConfig {
  /// Creates a RoleConfig value.
  const new({
    required this.total,
    required this.vampire,
    required this.phantom,
    required this.jester,
    required this.reaper,
  });

  /// Number of participants.
  final int total;

  /// Number of Vampires.
  final int vampire;

  /// Number of Phantoms.
  final int phantom;

  /// Number of Jesters.
  final int jester;

  /// Number of Reapers.
  final int reaper;

  /// All seats left over after assigning special roles.
  int get mortal => total - vampire - phantom - jester - reaper;

  @override
  bool operator ==(Object other) =>
      other is RoleConfig &&
      total == other.total &&
      vampire == other.vampire &&
      phantom == other.phantom &&
      jester == other.jester &&
      reaper == other.reaper;

  @override
  int get hashCode => Object.hash(total, vampire, phantom, jester, reaper);
}

/// A selectable group of word pairs.
final class Category {
  /// Creates a Category value.
  const new({
    required this.id,
    required this.name,
    required this.premium,
    required this.position,
  });

  /// Stable category key.
  final String id;

  /// Display name.
  final String name;

  /// Whether premium access is required.
  final bool premium;

  /// Display order in the bank.
  final int position;

  @override
  bool operator ==(Object other) =>
      other is Category &&
      id == other.id &&
      name == other.name &&
      premium == other.premium &&
      position == other.position;

  @override
  int get hashCode => Object.hash(id, name, premium, position);
}

/// An unordered pair with one identity for both directions.
final class WordPair {
  /// Creates a WordPair value.
  const new({
    required this.id,
    required this.categoryId,
    required this.a,
    required this.b,
    required this.level,
  });

  /// Session history key.
  final String id;

  /// Owning category.
  final String categoryId;

  /// First spelling in the bank.
  final String a;

  /// Second spelling in the bank.
  final String b;

  /// Curated difficulty.
  final Level level;

  /// Minimal deal preconditions, independent of the bank import format.
  bool get isValid =>
      id.trim().isNotEmpty &&
      categoryId.trim().isNotEmpty &&
      a.trim().isNotEmpty &&
      b.trim().isNotEmpty &&
      a.trim().toLowerCase() != b.trim().toLowerCase();

  @override
  bool operator ==(Object other) =>
      other is WordPair &&
      id == other.id &&
      categoryId == other.categoryId &&
      a == other.a &&
      b == other.b &&
      level == other.level;

  @override
  int get hashCode => Object.hash(id, categoryId, a, b, level);
}

/// A versioned snapshot of the word bank.
final class WordBankBundle {
  /// Creates a WordBankBundle value.
  new({
    required this.version,
    required List<Category> categories,
    required List<WordPair> pairs,
  }) : categories = List<Category>.unmodifiable(categories),
       pairs = List<WordPair>.unmodifiable(pairs);

  /// Content version.
  final int version;

  /// Categories in display order.
  final List<Category> categories;

  /// All pairs with category references.
  final List<WordPair> pairs;

  /// Filters by the previously resolved set of open category IDs.
  List<WordPair> eligiblePairs(Set<String> categoryIds) =>
      List<WordPair>.unmodifiable(
        pairs.where((pair) => categoryIds.contains(pair.categoryId)),
      );

  @override
  bool operator ==(Object other) =>
      other is WordBankBundle &&
      version == other.version &&
      sameItems(categories, other.categories) &&
      sameItems(pairs, other.pairs);

  @override
  int get hashCode =>
      Object.hash(version, Object.hashAll(categories), Object.hashAll(pairs));
}

/// One confirmed table choice, including any mandatory pull.
final class Turn {
  /// Creates a Turn value.
  const new({required this.picked, this.pulled});

  /// Player chosen by the table.
  final String picked;

  /// Player chosen by the Reaper, once confirmed.
  final String? pulled;

  @override
  bool operator ==(Object other) =>
      other is Turn && picked == other.picked && pulled == other.pulled;

  @override
  int get hashCode => Object.hash(picked, pulled);
}

/// One round of points for a participant.
final class ScoreDelta {
  /// Creates a ScoreDelta value.
  const new({
    required this.playerId,
    required this.won,
    required this.base,
    required this.survival,
    required this.clean,
    required this.pull,
  });

  /// Stable participant ID.
  final String playerId;

  /// Whether this player won.
  final bool won;

  /// Victory points before bonuses.
  final int base;

  /// Points for completed turns survived.
  final int survival;

  /// Points for a clean team win.
  final int clean;

  /// Points for a successful Reaper pull.
  final int pull;

  /// Performance points retained even on a loss.
  int get bonus => survival + clean + pull;

  /// Full score for this round.
  int get total => base + bonus;

  @override
  bool operator ==(Object other) =>
      other is ScoreDelta &&
      playerId == other.playerId &&
      won == other.won &&
      base == other.base &&
      survival == other.survival &&
      clean == other.clean &&
      pull == other.pull;

  @override
  int get hashCode => Object.hash(playerId, won, base, survival, clean, pull);
}

/// Final disclosures and points for a completed round.
final class RoundResult {
  /// Creates a RoundResult value.
  new({
    required this.roundId,
    required this.winner,
    required this.original,
    required this.similar,
    required this.category,
    required Map<String, Role> roles,
    required List<ScoreDelta> scores,
  }) : roles = Map<String, Role>.unmodifiable(roles),
       scores = List<ScoreDelta>.unmodifiable(scores);

  /// Unique round key.
  final String roundId;

  /// Winning faction.
  final Faction winner;

  /// Original word.
  final String original;

  /// Similar word.
  final String similar;

  /// Category used in the round.
  final Category category;

  /// Final role disclosures by player ID.
  final Map<String, Role> roles;

  /// Points in seating order.
  final List<ScoreDelta> scores;

  @override
  bool operator ==(Object other) =>
      other is RoundResult &&
      roundId == other.roundId &&
      winner == other.winner &&
      original == other.original &&
      similar == other.similar &&
      category == other.category &&
      sameRoles(roles, other.roles) &&
      sameItems(scores, other.scores);

  @override
  int get hashCode => Object.hash(
    roundId,
    winner,
    original,
    similar,
    category,
    rolesHash(roles),
    Object.hashAll(scores),
  );
}

/// A session score with competition rank.
final class Standing {
  /// Creates a Standing value.
  const new({
    required this.playerId,
    required this.total,
    required this.wins,
    required this.bonus,
    required this.rank,
  });

  /// Stable player ID.
  final String playerId;

  /// All points earned.
  final int total;

  /// Number of round victories.
  final int wins;

  /// All performance points earned.
  final int bonus;

  /// One-based place shared on a full tie.
  final int rank;

  @override
  bool operator ==(Object other) =>
      other is Standing &&
      playerId == other.playerId &&
      total == other.total &&
      wins == other.wins &&
      bonus == other.bonus &&
      rank == other.rank;

  @override
  int get hashCode => Object.hash(playerId, total, wins, bonus, rank);
}

/// Leaderboard for completed rounds in one session.
final class SessionSummary {
  /// Creates a SessionSummary value.
  new({
    required this.sessionId,
    required this.completedRounds,
    required List<Standing> standings,
  }) : standings = List<Standing>.unmodifiable(standings);

  /// Session key.
  final String sessionId;

  /// Count of distinct scored rounds.
  final int completedRounds;

  /// Players ordered by rank, then seat.
  final List<Standing> standings;

  @override
  bool operator ==(Object other) =>
      other is SessionSummary &&
      sessionId == other.sessionId &&
      completedRounds == other.completedRounds &&
      sameItems(standings, other.standings);

  @override
  int get hashCode =>
      Object.hash(sessionId, completedRounds, Object.hashAll(standings));
}
