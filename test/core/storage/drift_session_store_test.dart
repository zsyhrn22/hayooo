import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/core/storage/database.dart';
import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/game/application/round_controller.dart';
import 'package:hayooo/features/game/application/round_view.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/data/drift_session_store.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/game/domain/types.dart';

import '../../features/game/domain/fixtures.dart';

const other = WordPair(
  id: 'w2',
  categoryId: 'c',
  a: 'A',
  b: 'B',
  level: Level.sulit,
);

WordBankBundle bank(int version, List<WordPair> pairs) => WordBankBundle(
  version: version,
  categories: const [category],
  pairs: pairs,
);

void main() {
  test('version 1 keeps its active round and roster on upgrade', () async {
    final engine = RoundEngine(SequenceRandom([0, 0, 6, 5, 4, 3, 2, 1, 0, 0]));
    final directory = Directory.systemTemp.createTempSync('hayooo-migration-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/hayooo.sqlite');
    final legacy = HayoooDatabase(NativeDatabase(file));
    final legacyStore = DriftSessionStore(legacy);
    await legacyStore.syncBank(bank(1, [pair, other]));
    await legacyStore.saveSetup(
      expectedRevision: 0,
      players: roster(7),
      config: engine.preset(7),
    );
    final dealer = RoundController(
      engine: engine,
      store: legacyStore,
      clock: SystemClock(),
    );
    expect(
      await dealer.startRound(
        id: 'legacy',
        bank: await legacyStore.readBundle(),
        premium: false,
      ),
      isTrue,
    );
    expect(
      await dealer.dispatch(OpenCard(expectedRevision: dealer.revision)),
      isTrue,
    );
    dealer.dispose();
    final before = await legacyStore.load();

    // Recreate the v1 session table with its original singleton constraint.
    await legacy.customStatement('PRAGMA foreign_keys = OFF');
    await legacy.transaction(() async {
      await legacy.customStatement('''
        CREATE TABLE sessions_v1 (
          id TEXT NOT NULL PRIMARY KEY, singleton INTEGER NOT NULL UNIQUE,
          revision INTEGER NOT NULL, setup_step TEXT NOT NULL,
          config_json TEXT NOT NULL, timer_seconds INTEGER NOT NULL,
          category_mode TEXT NOT NULL, completed_rounds INTEGER NOT NULL,
          CHECK(singleton = 1), CHECK(timer_seconds IN (0, 10, 15, 20))
        )
      ''');
      await legacy.customStatement(
        'INSERT INTO sessions_v1 SELECT id, singleton, revision, setup_step, '
        'config_json, timer_seconds, category_mode, completed_rounds '
        'FROM sessions',
      );
      await legacy.customStatement('DROP TABLE sessions');
      await legacy.customStatement(
        'ALTER TABLE sessions_v1 RENAME TO sessions',
      );
      await legacy.customStatement(
        'ALTER TABLE rounds DROP COLUMN jester_uses_similar_word',
      );
      await legacy.customStatement('PRAGMA user_version = 1');
    });
    await legacy.close();

    final upgraded = HayoooDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final migrated = DriftSessionStore(upgraded);
    final after = await migrated.load();
    expect(after.sessionId, before.sessionId);
    expect(after.players, before.players);
    expect(after.activeRound, before.activeRound);
    expect(after.usedPairIds, before.usedPairIds);
    await migrated.createSession('Sesi kedua');
    expect(await migrated.listSessions(), hasLength(2));
    expect(
      await upgraded.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  group('session persistence', () {
    late HayoooDatabase db;
    late DriftSessionStore store;
    late RoundController controller;
    late RoundEngine engine;

    RoundController reload() {
      final fresh = RoundController(
        engine: engine,
        store: DriftSessionStore(db),
        clock: SystemClock(),
      );
      addTearDown(fresh.dispose);
      return fresh;
    }

    setUp(() async {
      db = HayoooDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      store = DriftSessionStore(db);
      engine = RoundEngine(SequenceRandom([]));
      controller = reload();
      await store.syncBank(bank(1, [pair, other]));
      await store.saveSetup(
        expectedRevision: 0,
        players: roster(7),
        config: engine.preset(7),
        timer: TimerDuration.seconds10,
        categoryMode: CategoryMode.manual,
        selectedCategoryIds: {'c'},
        setupStep: SetupStep.category,
      );
    });

    Future<void> start([
      String id = 'r',
      List<int> restartSpeakers = const [],
    ]) async {
      engine = RoundEngine(
        SequenceRandom([0, 0, 6, 5, 4, 3, 2, 1, 0, 1, ...restartSpeakers]),
      );
      controller = reload();
      expect(
        await controller.startRound(
          id: id,
          bank: await store.readBundle(),
          premium: false,
        ),
        isTrue,
      );
    }

    Future<void> send(Command command) async {
      expect(await controller.dispatch(command), isTrue);
    }

    Future<void> recover() async {
      final revision = controller.revision;
      final phase = controller.phase;
      controller = reload();
      await controller.restore();
      expect(controller.revision, revision);
      expect(controller.phase, phase);
    }

    Future<void> deal() async {
      for (var i = 0; i < 7; i++) {
        await send(OpenCard(expectedRevision: controller.revision));
        if (i == 1) {
          await recover();
          expect((controller.view! as DealConsumedView).seatIndex, i);
        }
        await send(PassCard(expectedRevision: controller.revision));
      }
    }

    Future<void> advance() =>
        send(AdvancePhase(expectedRevision: controller.revision));
    Future<void> choose(String id) =>
        send(ChooseTarget(id, expectedRevision: controller.revision));
    Future<void> confirm() =>
        send(ConfirmAction(expectedRevision: controller.revision));

    test(
      'setup, stale writes, foreign keys and failed setup rollback',
      () async {
        expect(
          (await db.customSelect('PRAGMA foreign_keys').getSingle())
              .data
              .values
              .single,
          1,
        );
        final saved = await store.load();
        expect(saved.players, roster(7));
        expect(saved.timer, TimerDuration.seconds10);
        expect(saved.config, engine.preset(7));
        expect(saved.selectedCategoryIds, {'c'});
        expect(saved.categoryMode, CategoryMode.manual);
        expect(saved.setupStep, SetupStep.category);
        await expectLater(
          store.saveSetup(expectedRevision: 0, players: []),
          throwsA(Violation.staleRevision),
        );
        await expectLater(
          store.saveSetup(
            expectedRevision: 1,
            players: [],
            selectedCategoryIds: {'missing'},
          ),
          throwsA(isA<Exception>()),
        );
        expect((await store.load()).players, saved.players);
        expect((await store.load()).sessionRevision, 1);
      },
    );

    test(
      'deal, mandatory Reaper pull, score commit and replay survive reload',
      () async {
        await start('r', [3]);
        final frozen = (await store.load()).activeRound!;
        expect(frozen.roles['p6'], Role.reaper);
        expect(frozen.roles['p3'], Role.vampire);
        expect(frozen.cardForSeat(5), (word: pair.b, label: Role.jester));
        await deal();
        await controller.pauseTimer();
        await recover();
        expect((controller.view! as TableView).timerRemainingMs, 10000);
        await choose('p4');
        await confirm();
        await advance();
        expect((controller.view! as TableView).firstSpeakerName, 'Nama 5');
        await recover();
        expect((controller.view! as TableView).firstSpeakerName, 'Nama 5');
        await choose('p6');
        await confirm();
        await advance();
        await recover();
        expect(controller.view, isA<ReaperPickView>());
        await choose('p3');
        await recover();
        expect((controller.view! as ReaperPickView).candidate!.id, 'p3');
        await confirm();
        await recover();
        expect((controller.view! as RevealView).isPulled, isTrue);
        final active = (await store.load()).activeRound!;
        expect(active.cardForSeat(5), frozen.cardForSeat(5));
        expect(active.turns, const [
          Turn(picked: 'p4'),
          Turn(picked: 'p6', pulled: 'p3'),
        ]);
        expect(active.winner, Faction.good);
        expect(active.roles, frozen.roles);
        expect(active.currentSpeaker, 'p5');
        await advance();
        expect((controller.view! as WinSplashView).reaperPulledLast, isTrue);
        expect((await store.load()).completedResults, isEmpty);
        await advance();
        await recover();
        final finished = await store.load();
        final result = (controller.view! as ResultView).result;
        expect(finished.completedResults, [result]);
        expect(finished.activeRound!.pair, pair);
        expect(result.scores.last.total, 150);
        await store.commitRoundFinish(finished.activeRound!, result);
        expect((await store.load()).sessionRevision, finished.sessionRevision);
        expect((await db.select(db.sessions).getSingle()).completedRounds, 1);
        final points = await db.select(db.sessionPlayers).get();
        expect(points.singleWhere((p) => p.playerId == 'p6').total, 150);
        expect(await db.select(db.roundScores).get(), hasLength(7));
        await send(ShowScores(expectedRevision: controller.revision));
        expect((await store.load()).activeRound, isNull);
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      },
    );

    test(
      'cancel erases the deal but excludes leaked pair on pool rollover',
      () async {
        await start('r', [0]);
        await deal();
        await choose('p0');
        await confirm();
        await advance();
        await send(CancelRound(expectedRevision: controller.revision));
        final saved = await store.load();
        expect(saved.cancelledPairId, pair.id);
        expect(saved.usedPairIds, {pair.id});
        expect(saved.activeRound, isNull);
        expect(saved.completedRounds, 0);
        expect(await db.select(db.roundPlayers).get(), isEmpty);
        expect(await db.select(db.turns).get(), isEmpty);
        await start('r2');
        expect((await store.load()).activeRound!.pair, other);
        await send(OpenCard(expectedRevision: controller.revision));
        await send(CancelRound(expectedRevision: controller.revision));
        await start('r3');
        expect((await store.load()).activeRound!.pair, pair);
        expect((await store.load()).usedPairIds, {pair.id});
      },
    );

    test(
      'failed score and reset writes roll back and can be retried',
      () async {
        await start();
        await deal();
        await choose('p5');
        await confirm();
        await advance();
        final before = await store.load();
        await db.customStatement('''
      CREATE TEMP TRIGGER fail_score BEFORE INSERT ON round_scores
      WHEN NEW.player_id = 'p5'
      BEGIN SELECT RAISE(ABORT, 'score interrupted'); END
    ''');
        await expectLater(
          controller.dispatch(
            AdvancePhase(expectedRevision: controller.revision),
          ),
          throwsA(isA<Exception>()),
        );
        expect(controller.view, isA<WinSplashView>());
        await recover();
        expect((await store.load()).activeRound, before.activeRound);
        expect(await db.select(db.roundScores).get(), isEmpty);
        final rows = await db.select(db.sessionPlayers).get();
        expect(
          rows.every((p) => p.total == 0 && p.bonus == 0 && p.wins == 0),
          isTrue,
        );
        await db.customStatement('DROP TRIGGER fail_score');
        await advance();
        await advance();
        final finished = await store.load();
        expect(finished.completedRounds, 1);
        await db.customStatement('''
      CREATE TEMP TRIGGER fail_reset BEFORE INSERT ON sessions
      BEGIN SELECT RAISE(ABORT, 'reset interrupted'); END
    ''');
        await expectLater(
          store.resetSessionKeepPlayers(finished.sessionRevision),
          throwsA(isA<Exception>()),
        );
        final intact = await store.load();
        expect(intact.sessionRevision, finished.sessionRevision);
        expect(intact.completedResults, finished.completedResults);
        expect(intact.usedPairIds, finished.usedPairIds);
        await db.customStatement('DROP TRIGGER fail_reset');
        await store.resetSessionKeepPlayers(finished.sessionRevision);
        expect((await store.load()).completedRounds, 0);
      },
    );

    test(
      'P42 keeps seats and names, deletes history and zeroes scores',
      () async {
        await start();
        await expectLater(
          store.resetSessionKeepPlayers(controller.revision),
          throwsA(Violation.invalidPhase),
        );
        await deal();
        await choose('p5');
        await confirm();
        await advance();
        await advance();
        await advance();
        final before = await store.load();
        expect(before.completedRounds, 1);
        final players = [
          const Player(id: 'p5', name: 'New name', seat: 0),
          const Player(id: 'p0', name: 'Nama 0', seat: 1),
          ...roster(5).skip(2),
        ];
        await store.saveSetup(
          expectedRevision: before.sessionRevision,
          players: players,
        );
        final points = await db.select(db.sessionPlayers).get();
        expect(points.singleWhere((p) => p.playerId == 'p5').total, 200);
        expect(points.singleWhere((p) => p.playerId == 'p6').seatOrder, isNull);
        await store.resetSessionKeepPlayers(before.sessionRevision + 1);
        final after = await store.load();
        expect(after.sessionId, isNot(before.sessionId));
        expect(after.players, players);
        expect(after.completedRounds, 0);
        expect(after.usedPairIds, isEmpty);
        expect(await db.select(db.players).get(), hasLength(players.length));
        expect(await db.select(db.rounds).get(), isEmpty);
        expect(await db.select(db.turns).get(), isEmpty);
        expect(await db.select(db.roundScores).get(), isEmpty);
        final reset = await db.select(db.sessionPlayers).get();
        expect(reset, hasLength(players.length));
        for (final row in reset) {
          expect([row.total, row.bonus, row.wins], [0, 0, 0]);
        }
        expect(await store.readBundle(), bank(1, [pair, other]));
      },
    );

    test('switching sessions isolates rounds, scores and words', () async {
      final firstId = (await store.load()).sessionId;
      await store.renameSession(firstId, 'Jumat');
      await start('first');
      await deal();
      await choose('p5');
      await confirm();
      await advance();
      await advance();
      await advance();
      final first = await store.load();
      expect(first.completedRounds, 1);

      await controller.changeSession(() => store.createSession('Sabtu'));
      final second = await store.load();
      expect(second.players, isEmpty);
      expect(second.usedPairIds, isEmpty);
      expect(second.completedRounds, 0);

      final secondRoster = [
        for (final player in roster(7))
          Player(
            id: 'second-${player.id}',
            name: player.name,
            seat: player.seat,
          ),
      ];
      await store.saveSetup(
        expectedRevision: second.sessionRevision,
        players: secondRoster,
        config: engine.preset(7),
      );
      await start('second');
      await send(OpenCard(expectedRevision: controller.revision));

      final beforeScoreRead = await store.load();
      final score = await store.loadSessionScoreboard(firstId);
      expect(score?.title, 'Jumat');
      expect(score?.summary.completedRounds, 1);
      expect(score?.summary.standings.first.total, greaterThan(0));
      expect(await store.loadSessionScoreboard('missing'), isNull);
      final afterScoreRead = await store.load();
      expect(afterScoreRead.sessionId, second.sessionId);
      expect(afterScoreRead.sessionRevision, beforeScoreRead.sessionRevision);
      expect(afterScoreRead.activeRound, beforeScoreRead.activeRound);

      await controller.changeSession(() => store.selectSession(firstId));
      expect(controller.view, isNull);
      final restoredFirst = await store.load();
      expect(restoredFirst.completedResults, first.completedResults);
      expect(restoredFirst.usedPairIds, first.usedPairIds);
      expect(restoredFirst.players, first.players);

      final reopened = DriftSessionStore(db);
      expect((await reopened.listSessions()).map((item) => item.title), [
        'Jumat',
        'Sabtu',
      ]);
      await controller.changeSession(
        () => reopened.selectSession(second.sessionId),
      );
      expect(controller.view, isA<DealConsumedView>());
      expect((await reopened.load()).players, secondRoster);
      expect((await reopened.load()).completedResults, isEmpty);

      await controller.changeSession(
        () => reopened.deleteSession(second.sessionId),
      );
      expect((await reopened.load()).sessionId, firstId);
      expect((await reopened.load()).completedRounds, 1);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test(
      'bank sync defers during play, retires old pairs and rolls back errors',
      () async {
        await start();
        final update = bank(2, [other]);
        await store.syncBank(update);
        expect(await store.readBundle(), bank(1, [pair, other]));
        await send(OpenCard(expectedRevision: controller.revision));
        await send(CancelRound(expectedRevision: controller.revision));
        await store.syncBank(update);
        expect(await store.readBundle(), update);
        expect((await store.load()).cancelledPairId, pair.id);
        await expectLater(
          store.syncBank(
            bank(3, [
              const WordPair(
                id: 'w',
                categoryId: 'c',
                a: 'New',
                b: 'Pair',
                level: Level.mudah,
              ),
            ]),
          ),
          throwsA(Violation.invalidPair),
        );
        await expectLater(
          store.syncBank(
            bank(3, [
              const WordPair(
                id: 'x',
                categoryId: 'missing',
                a: 'a',
                b: 'b',
                level: Level.mudah,
              ),
            ]),
          ),
          throwsA(isA<Exception>()),
        );
        expect(await store.readBundle(), update);
      },
    );
  });
}
