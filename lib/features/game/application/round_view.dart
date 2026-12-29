import 'package:hayooo/features/game/domain/types.dart';

/// No projection retains a reference to a private round or session.
sealed class RoundView {
  const new();
}

final class DealClosedView extends RoundView {
  const new({
    required this.playerName,
    required this.seatIndex,
    required this.totalSeats,
    required this.progress,
  });

  final String playerName;
  final int seatIndex;
  final int totalSeats;
  final double progress;
}

final class DealOpenView extends RoundView {
  const new({
    required this.playerName,
    required this.seatIndex,
    required this.totalSeats,
    required this.isLast,
    required this.note,
    this.word,
    this.role,
  });

  final String playerName;
  final int seatIndex;
  final int totalSeats;
  final bool isLast;
  final String? word;
  final Role? role;
  final String note;
}

final class DealConsumedView extends RoundView {
  const new({
    required this.playerName,
    required this.seatIndex,
    required this.totalSeats,
    required this.isLast,
  });

  final String playerName;
  final int seatIndex;
  final int totalSeats;
  final bool isLast;
}

typedef EliminatedPlayer = ({Player player, Role role});

final class TableView extends RoundView {
  new({
    required this.roundNumber,
    required this.firstSpeakerName,
    required this.currentSpeakerId,
    required List<Player> activePlayers,
    required List<EliminatedPlayer> eliminatedPlayers,
    required this.timerDuration,
    required this.timerRemainingMs,
    required this.isTimerRunning,
    required this.isTimeUp,
    required this.timerExpirations,
  }) : activePlayers = List.unmodifiable(activePlayers),
       eliminatedPlayers = List.unmodifiable(eliminatedPlayers);

  final int roundNumber;
  final String firstSpeakerName;
  final String currentSpeakerId;
  final List<Player> activePlayers;
  final List<EliminatedPlayer> eliminatedPlayers;
  final TimerDuration timerDuration;
  final int timerRemainingMs;
  final bool isTimerRunning;
  final bool isTimeUp;
  final int timerExpirations;
}

final class EliminatePickView extends RoundView {
  new({
    required List<Player> activePlayers,
    List<EliminatedPlayer> eliminatedPlayers = const <EliminatedPlayer>[],
    this.candidate,
  }) : activePlayers = List.unmodifiable(activePlayers),
       eliminatedPlayers = List.unmodifiable(eliminatedPlayers);

  final List<Player> activePlayers;
  final List<EliminatedPlayer> eliminatedPlayers;
  final Player? candidate;
}

final class RevealView extends RoundView {
  const new({
    required this.playerName,
    required this.role,
    required this.activeRemainingCount,
    required this.isPulled,
  });

  final String playerName;
  final Role role;
  final int activeRemainingCount;
  final bool isPulled;
  bool get isJesterPulled => isPulled && role == Role.jester;
}

final class ReaperPickView extends RoundView {
  new({
    required this.reaperName,
    required List<Player> activeTargets,
    this.candidate,
  }) : activeTargets = List.unmodifiable(activeTargets);

  final String reaperName;
  final List<Player> activeTargets;
  final Player? candidate;
}

enum WinHeadline { mortal, vampire, phantom, reaper, jester }

final class WinSplashView extends RoundView {
  const new({required this.winnerFaction, required this.headlineKey});

  final Faction winnerFaction;
  final WinHeadline headlineKey;
  bool get reaperPulledLast => headlineKey == WinHeadline.reaper;
}

final class ResultView extends RoundView {
  const new({
    required this.roundNumber,
    required this.result,
    required this.headlineKey,
  });

  final int roundNumber;
  final RoundResult result;
  final WinHeadline headlineKey;
}
