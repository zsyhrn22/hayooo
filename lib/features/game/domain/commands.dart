// This layer must resolve with the Dart SDK alone.
// ignore_for_file: always_use_package_imports
// All fields are final. The external immutable annotation is unavailable.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'round_state.dart';
import 'types.dart';

/// One intention from a specific committed round revision.
sealed class Command {
  const new({required this.expectedRevision});

  /// Revision visible to the caller when the action was initiated.
  final int expectedRevision;

  @override
  bool operator ==(Object other) =>
      other is Command &&
      runtimeType == other.runtimeType &&
      expectedRevision == other.expectedRevision;

  @override
  int get hashCode => Object.hash(runtimeType, expectedRevision);
}

/// Start a partial peek without disclosing the card.
final class Peek extends Command {
  /// Start a partial peek without disclosing the card.
  const new({required super.expectedRevision});
}

/// Release before the opening threshold.
final class ClosePeek extends Command {
  /// Release before the opening threshold.
  const new({required super.expectedRevision});
}

/// Commit opening the next card.
final class OpenCard extends Command {
  /// Commit opening the next card.
  const new({required super.expectedRevision});
}

/// Close the current card and move forward.
final class PassCard extends Command {
  /// Close the current card and move forward.
  const new({required super.expectedRevision});
}

/// Select a candidate for the table or the Reaper.
final class ChooseTarget extends Command {
  /// Select a candidate for the table or the Reaper.
  const new(this.playerId, {required super.expectedRevision});

  /// ID of the selected active player.
  final String playerId;

  @override
  bool operator ==(Object other) =>
      other is ChooseTarget && super == other && playerId == other.playerId;

  @override
  int get hashCode => Object.hash(super.hashCode, playerId);
}

/// Discard the pending choice.
final class DismissSheet extends Command {
  /// Discard the pending choice.
  const new({required super.expectedRevision});
}

/// Confirm the pending choice exactly once.
final class ConfirmAction extends Command {
  /// Confirm the pending choice exactly once.
  const new({required super.expectedRevision});
}

/// Continue from a reveal or victory screen.
final class AdvancePhase extends Command {
  /// Continue from a reveal or victory screen.
  const new({required super.expectedRevision});
}

/// Confirm cancellation from the table or a failed card recovery.
final class CancelRound extends Command {
  /// Confirm cancellation from the table or a failed card recovery.
  const new({required super.expectedRevision});
}

/// Open the session leaderboard.
final class ShowScores extends Command {
  /// Open the session leaderboard.
  const new({required super.expectedRevision});
}

/// A command either advances one revision or leaves the snapshot untouched.
sealed class Transition {
  const new();
}

/// Proposed state to commit.
final class Accepted extends Transition {
  /// Wraps the next immutable snapshot.
  const new(this.next);

  /// Snapshot after applying the command.
  final RoundState next;

  @override
  bool operator ==(Object other) => other is Accepted && next == other.next;

  @override
  int get hashCode => next.hashCode;
}

/// Reason for rejecting the command.
final class Rejected extends Transition {
  /// Contains no private game data.
  const new(this.violation);

  /// Rule which prevented this transition.
  final Violation violation;

  @override
  bool operator ==(Object other) =>
      other is Rejected && violation == other.violation;

  @override
  int get hashCode => violation.hashCode;
}
