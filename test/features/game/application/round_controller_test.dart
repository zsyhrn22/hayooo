import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/game/application/round_controller.dart';
import 'package:hayooo/features/game/application/round_view.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/types.dart';

import '../domain/fixtures.dart';
import 'fake_clock.dart';

class _DelayedStore extends InMemorySessionStore {
  new(super.initial);

  final gate = Completer<void>();

  @override
  Future<void> commitTransition(RoundState next, {int? remainingMs}) async {
    await gate.future;
    await super.commitTransition(next, remainingMs: remainingMs);
  }
}

SessionSnapshot _snapshot(
  Game game, {
  List<RoundResult> completedResults = const [],
}) => SessionSnapshot(
  players: game.state.players,
  config: game.state.config,
  timer: game.state.timer,
  activeRound: game.state,
  sessionRevision: game.rev,
  completedResults: completedResults,
);

void main() {
  late FakeClock clock;
  late Game game;
  late RoundController controller;
  late InMemorySessionStore store;

  Future<void> restore([InMemorySessionStore? source]) async {
    store = source ?? InMemorySessionStore(_snapshot(game));
    controller = RoundController(
      engine: game.engine,
      store: store,
      clock: clock,
    );
    addTearDown(controller.dispose);
    await controller.restore();
  }

  setUp(() {
    game = Game(7, timer: TimerDuration.seconds10);
    clock = FakeClock();
  });

  Future<void> send(Command command) async {
    expect(await controller.dispatch(command), isTrue);
  }

  Future<void> open() => send(OpenCard(expectedRevision: controller.revision));
  Future<void> pass() => send(PassCard(expectedRevision: controller.revision));
  Future<void> choose(String id) =>
      send(ChooseTarget(id, expectedRevision: controller.revision));
  Future<void> confirm() =>
      send(ConfirmAction(expectedRevision: controller.revision));
  Future<void> advance() =>
      send(AdvancePhase(expectedRevision: controller.revision));

  test(
    'only current card disclosed, Back consumes, peeks recover closed',
    () async {
      await restore();
      await send(const Peek(expectedRevision: 0));
      expect(controller.view, isA<DealClosedView>());
      await restore(store);
      expect(controller.phase, RoundPhase.dealClosed);
      await send(Peek(expectedRevision: controller.revision));
      await controller.back();
      expect((controller.view! as DealClosedView).seatIndex, 0);
      for (var seat = 0; seat < 7; seat++) {
        expect((controller.view! as DealClosedView).seatIndex, seat);
        await open();
        final card = controller.view! as DealOpenView;
        expect(card.seatIndex, seat);
        expect(card.playerName, 'Nama $seat');
        expect(card.isLast, seat == 6);
        expect(card.word, switch (seat) {
          3 => pair.b,
          4 => null,
          _ => pair.a,
        });
        expect(card.role, switch (seat) {
          4 => Role.phantom,
          5 => Role.jester,
          6 => Role.reaper,
          _ => null,
        });
        await controller.back();
        expect(controller.view, isA<DealConsumedView>());
        expect(
          await controller.dispatch(
            OpenCard(expectedRevision: controller.revision),
          ),
          isFalse,
        );
        await pass();
      }
      final table = controller.view! as TableView;
      expect(table.roundNumber, 1);
      expect(table.activePlayers, roster(7));
      expect(table.firstSpeakerName, 'Nama 0');
      expect(table.eliminatedPlayers, isEmpty);
      expect(table.activePlayers.clear, throwsUnsupportedError);
    },
  );

  test(
    'concurrent taps, interruption and recovery cannot replay an opening',
    () async {
      final delayed = _DelayedStore(_snapshot(game));
      await restore(delayed);
      final request = controller.dispatch(const OpenCard(expectedRevision: 0));
      expect(controller.isBusy, isTrue);
      expect(controller.view, isA<DealClosedView>());
      expect(
        await controller.dispatch(const OpenCard(expectedRevision: 0)),
        isFalse,
      );
      controller.concealCard();
      delayed.gate.complete();
      expect(await request, isTrue);
      expect(controller.view, isA<DealConsumedView>());
      await restore(store);
      expect(controller.view, isA<DealConsumedView>());
      await pass();
      expect((controller.view! as DealClosedView).seatIndex, 1);
    },
  );

  test(
    'failed commit leaves the prior phase and revision observable',
    () async {
      final delayed = _DelayedStore(_snapshot(game));
      await restore(delayed);
      final request = controller.dispatch(const OpenCard(expectedRevision: 0));
      delayed.gate.completeError(StateError('write failed'));
      await expectLater(request, throwsStateError);
      expect(controller.view, isA<DealClosedView>());
      expect(controller.isBusy, isFalse);
      expect(controller.revision, 0);
      expect((await store.load()).activeRound, game.state);
    },
  );

  test(
    'Reaper pull reveals only eliminated players, Jester pull is ordinary',
    () async {
      game = Game(7, restartSpeakers: [1])..deal();
      await restore();
      controller.beginElimination();
      expect((controller.view! as EliminatePickView).candidate, isNull);
      await choose('p6');
      expect((controller.view! as EliminatePickView).candidate!.id, 'p6');
      await confirm();
      expect((controller.view! as RevealView).role, Role.reaper);
      await advance();
      final pick = controller.view! as ReaperPickView;
      expect(pick.activeTargets, roster(6));
      expect(await controller.back(), isFalse);
      await choose('p0');
      await controller.back();
      expect((controller.view! as ReaperPickView).candidate, isNull);
      await choose('p5');
      await confirm();
      expect((controller.view! as RevealView).isJesterPulled, isTrue);
      await advance();
      final table = controller.view! as TableView;
      expect(table.eliminatedPlayers.map((p) => p.role), [
        Role.jester,
        Role.reaper,
      ]);
      expect(table.activePlayers, roster(5));
      expect(table.firstSpeakerName, 'Nama 2');
    },
  );

  test(
    'Jester splash contains no result until advance, scores release pointer',
    () async {
      game.deal();
      await restore();
      await choose('p5');
      await confirm();
      await advance();
      final win = controller.view! as WinSplashView;
      expect(win.winnerFaction, Faction.solo);
      expect(win.headlineKey, WinHeadline.jester);
      expect((await store.load()).completedResults, isEmpty);
      await advance();
      final result = (controller.view! as ResultView).result;
      expect(result.original, pair.a);
      expect(result.similar, pair.b);
      expect(result.category, category);
      expect(result.roles, game.state.roles);
      expect(result.scores[5].total, 200);
      expect((await store.load()).completedResults, [result]);
      expect(
        result.scores.where((score) => !score.won).map((s) => s.total),
        everyElement(0),
      );
      await send(ShowScores(expectedRevision: controller.revision));
      expect(controller.view, isNull);
      expect((await store.load()).activeRound, isNull);
      await store.resetSessionKeepPlayers(controller.revision);
      expect((await store.load()).completedResults, isEmpty);
      expect((await store.load()).players, roster(7));
    },
  );

  test(
    'restores the committed result from before the Jester rule changed',
    () async {
      game
        ..deal()
        ..pick(Role.jester)
        ..advance();
      final savedResult = RoundResult(
        roundId: game.state.id,
        winner: Faction.solo,
        original: pair.a,
        similar: pair.b,
        category: category,
        roles: game.state.roles,
        scores: [
          for (final player in game.state.players)
            ScoreDelta(
              playerId: player.id,
              won: game.state.roles[player.id] == Role.jester,
              base: game.state.roles[player.id] == Role.jester ? 200 : 0,
              survival: switch (game.state.roles[player.id]) {
                Role.vampire => 20,
                Role.phantom => 30,
                _ => 0,
              },
              clean: 0,
              pull: 0,
            ),
        ],
      );
      await restore(
        InMemorySessionStore(_snapshot(game, completedResults: [savedResult])),
      );
      expect((controller.view! as ResultView).result, savedResult);
    },
  );

  test('timer resumes only by request and zero never eliminates', () async {
    game.deal();
    await restore();
    controller.startTimer();
    clock.time = const Duration(seconds: 3);
    await controller.pauseTimer();
    await restore(store);
    expect((controller.view! as TableView).timerRemainingMs, 7000);
    expect((controller.view! as TableView).isTimerRunning, isFalse);
    controller.startTimer();
    clock.time += const Duration(seconds: 8);
    final table = controller.view! as TableView;
    expect(table.timerRemainingMs, 0);
    expect(table.isTimeUp, isTrue);
    expect(table.isTimerRunning, isFalse);
    expect(table.activePlayers, roster(7));
    expect(controller.phase, RoundPhase.tableClue);
    expect((await store.load()).activeRound!.turns, isEmpty);
    await controller.pauseTimer(reset: true);
    expect((controller.view! as TableView).timerRemainingMs, 10000);
  });

  testWidgets('timer expiry starts the next active player automatically', (
    tester,
  ) async {
    game = Game(
      7,
      speaker: 4,
      timer: TimerDuration.seconds10,
      restartSpeakers: [0],
    )..deal();
    game
      ..send(ChooseTarget('p1', expectedRevision: game.rev))
      ..confirm()
      ..advance();
    await restore();
    controller.startTimer();

    for (final seat in [2, 3]) {
      clock.time += const Duration(seconds: 10);
      await tester.pump(const Duration(milliseconds: 100));
      final table = controller.view! as TableView;
      expect(table.firstSpeakerName, 'Nama $seat');
      expect(table.isTimerRunning, isTrue);
      expect(table.timerRemainingMs, 10000);
      final saved = (await store.load()).activeRound!;
      expect(saved.currentSpeaker, 'p$seat');
      expect(saved.turns, [const Turn(picked: 'p1')]);
    }

    expect((controller.view! as TableView).timerExpirations, 2);
    await controller.pauseTimer();
    clock.time += const Duration(seconds: 20);
    await tester.pump(const Duration(seconds: 20));
    expect((await store.load()).activeRound!.currentSpeaker, 'p3');
  });

  test(
    'nextSpeaker skips eliminated players and starts a fresh countdown',
    () async {
      game = Game(7, speaker: 4, timer: TimerDuration.seconds10)..deal();
      // Eliminate seat 1 (Nama 1) so turn jumps from Nama 0 -> Nama 2.
      final second = game.state.players[1];
      await restore();
      await choose(second.id);
      await confirm();
      await advance(); // revealRole -> tableClue (unless reaper/jester)
      if (controller.phase == RoundPhase.reaperPickTarget) {
        final other = (controller.view! as ReaperPickView).activeTargets.last;
        await choose(other.id);
        await confirm();
        await advance();
      }
      final before = controller.view! as TableView;
      expect(before.firstSpeakerName, 'Nama 0');
      controller.startTimer();
      clock.time += const Duration(seconds: 4);
      expect((controller.view! as TableView).timerRemainingMs, 6000);

      expect(await controller.nextSpeaker(), isTrue);
      final after = controller.view! as TableView;
      expect(after.firstSpeakerName, 'Nama 2');
      expect(after.timerRemainingMs, 10000);
      expect(after.isTimerRunning, isTrue);

      await controller.pauseTimer();
      expect(await controller.nextSpeaker(), isTrue);
      final pausedNext = controller.view! as TableView;
      expect(pausedNext.firstSpeakerName, 'Nama 3');
      expect(pausedNext.timerRemainingMs, 10000);
      expect(pausedNext.isTimerRunning, isTrue);

      clock.time += const Duration(seconds: 11);
      expect((controller.view! as TableView).isTimeUp, isTrue);
      expect(await controller.nextSpeaker(), isTrue);
      final afterExpiry = controller.view! as TableView;
      expect(afterExpiry.firstSpeakerName, 'Nama 4');
      expect(afterExpiry.timerRemainingMs, 10000);
      expect(afterExpiry.isTimerRunning, isTrue);
    },
  );

  test(
    'nextSpeaker starts an idle clue timer and leaves a disabled timer off',
    () async {
      game.deal();
      await restore();
      expect((controller.view! as TableView).isTimerRunning, isFalse);
      expect(await controller.nextSpeaker(), isTrue);
      expect((controller.view! as TableView).isTimerRunning, isTrue);

      game = Game(7)..deal();
      await restore();
      expect(await controller.nextSpeaker(), isTrue);
      final table = controller.view! as TableView;
      expect(table.firstSpeakerName, 'Nama 1');
      expect(table.timerRemainingMs, 0);
      expect(table.isTimerRunning, isFalse);
    },
  );

  test(
    'leaving the table during a turn write keeps the next timer paused',
    () async {
      game.deal();
      final delayed = _DelayedStore(_snapshot(game));
      await restore(delayed);
      final advance = controller.nextSpeaker();
      expect(await controller.pauseTimer(), isFalse);
      delayed.gate.complete();
      expect(await advance, isTrue);
      final table = controller.view! as TableView;
      expect(table.firstSpeakerName, 'Nama 1');
      expect(table.timerRemainingMs, 10000);
      expect(table.isTimerRunning, isFalse);
    },
  );

  test('nextSpeaker persists currentSpeaker across restore', () async {
    game.deal();
    await restore();
    expect(await controller.nextSpeaker(), isTrue);
    expect((await store.load()).activeRound?.currentSpeaker, 'p1');
    expect((controller.view! as TableView).firstSpeakerName, 'Nama 1');

    final fresh = RoundController(
      engine: game.engine,
      store: store,
      clock: clock,
    );
    await fresh.restore();
    expect((fresh.view! as TableView).firstSpeakerName, 'Nama 1');
    fresh.dispose();
  });
}
