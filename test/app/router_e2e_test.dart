import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/bootstrap.dart';
import 'package:hayooo/app/providers.dart';
import 'package:hayooo/core/audio/sound_engine.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/privacy/privacy_shield.dart';
import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/application/word_bank_repository.dart';
import 'package:hayooo/features/game/domain/random_source.dart';
import 'package:hayooo/features/game/domain/round_state.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/presentation/secret_card.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/data/entitlement_cache.dart';
import 'package:hayooo/main.dart';
import 'package:material_ui/material_ui.dart';

import '../features/game/domain/fixtures.dart' show Game, SequenceRandom;

class _FakeClock implements Clock {
  @override
  Duration elapsed() => Duration.zero;

  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 27, 12);
}

class _FixedRandom implements RandomSource {
  @override
  int nextInt(int upperExclusive) => 0;
}

class _InMemoryWordBank implements WordBankRepository {
  @override
  Future<WordBankBundle> readBundle() async => WordBankBundle(
    version: 1,
    categories: const <Category>[
      Category(
        id: 'makanan-minuman',
        name: 'Makanan & Minuman',
        premium: false,
        position: 1,
      ),
      Category(
        id: 'hiburan-digital',
        name: 'Hiburan & Digital',
        premium: true,
        position: 2,
      ),
    ],
    pairs: const <WordPair>[
      WordPair(
        id: 'mm-001',
        categoryId: 'makanan-minuman',
        a: 'Kopi',
        b: 'Teh',
        level: Level.sedang,
      ),
      WordPair(
        id: 'mm-002',
        categoryId: 'makanan-minuman',
        a: 'Lontong',
        b: 'Ketupat',
        level: Level.mudah,
      ),
    ],
  );
}

class _FakeBillingGateway implements BillingGateway {
  final _controller = StreamController<List<BillingPurchase>>.broadcast();

  @override
  Stream<List<BillingPurchase>> get updates => _controller.stream;

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<List<BillingOffer>> loadOffers(Set<String> productIds) async =>
      const <BillingOffer>[];

  @override
  Future<void> buy(BillingOffer offer) async {}

  @override
  Future<void> restore() async {
    throw StateError('offline');
  }

  @override
  Future<void> complete(BillingPurchase purchase) async {}

  @override
  Future<void> openManageSubscriptions() async {}
}

Future<void> _pumpApp(
  WidgetTester tester,
  SessionStore store, {
  SoundEngine? soundEngine,
  RandomSource? random,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionStoreProvider.overrideWithValue(store),
        assetWordBankProvider.overrideWithValue(_InMemoryWordBank()),
        clockProvider.overrideWithValue(_FakeClock()),
        randomSourceProvider.overrideWithValue(random ?? _FixedRandom()),
        privacyShieldProvider.overrideWithValue(const NoopPrivacyShield()),
        soundEngineProvider.overrideWithValue(soundEngine ?? NoopSoundEngine()),
        billingGatewayProvider.overrideWithValue(_FakeBillingGateway()),
        entitlementCacheProvider.overrideWithValue(
          InMemoryEntitlementCacheStore(),
        ),
        appBootstrapProvider.overrideWith((ref) {
          final controller = AppBootstrapController(
            sessionStore: ref.watch(sessionStoreProvider),
            wordBankAsset: ref.watch(assetWordBankProvider),
            roundController: ref.watch(roundControllerProvider),
            setupController: ref.watch(setupControllerProvider),
            entitlementController: ref.watch(entitlementControllerProvider),
          );
          ref.onDispose(controller.dispose);
          return controller;
        }),
      ],
      child: const HayoooApp(),
    ),
  );
}

void main() {
  testWidgets(
    'full 3-player round flow through router, scoreboard, and P42 reset',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final store = InMemorySessionStore();
      final sound = NoopSoundEngine();
      await _pumpApp(
        tester,
        store,
        soundEngine: sound,
        random: SequenceRandom([0, 0, 0, 0, 1]),
      );

      // Settle Splash -> Home (P02).
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.homeStartNew), findsOneWidget);

      // Home -> Players (P07).
      await tester.tap(find.text(AppStrings.homeStartNew));
      await tester.pumpAndSettle();

      for (final name in <String>['Ayu', 'Budi', 'Cici']) {
        await tester.enterText(find.byType(TextField), name);
        await tester.pump();
        await tester.tap(find.bySemanticsLabel(AppStrings.addPlayerSemantics));
        await tester.pumpAndSettle();
      }
      expect(find.text(AppStrings.playerCountLabel(3)), findsOneWidget);

      // Players -> Roles (P09).
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.setupRolesTitle), findsOneWidget);

      // Roles -> Category (P11).
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.setupCategoryTitle), findsOneWidget);

      // Category -> Deal (P17).
      await tester.tap(find.text(AppStrings.startRoundCta));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.cardsProgress(1, 3)), findsOneWidget);

      final deck = find.byType(SecretCardDeck);
      final secret = find.textContaining(RegExp(r'^(Kopi|Teh)$'));
      final passToBudi = find.text(AppStrings.passToNext('Budi'));

      bool canPress(Finder button) =>
          tester
              .widget<ElevatedButton>(
                find.ancestor(
                  of: button,
                  matching: find.byType(ElevatedButton),
                ),
              )
              .onPressed !=
          null;

      Future<TestGesture> lift(double distance) async {
        final bottom = tester.getBottomLeft(deck);
        final middle = tester.getSize(deck).width / 2;
        final drag = await tester.startGesture(bottom + Offset(middle, -60));
        await drag.moveBy(const Offset(0, -25));
        await drag.moveBy(Offset(0, -distance));
        await tester.pump();
        return drag;
      }

      expect(secret, findsNothing);
      expect(canPress(passToBudi), isFalse);
      final dealSoundStart = sound.playedSfx.length;
      final peek = await lift(100);
      expect(secret, findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^(Kopi|Teh)$')), findsNothing);
      expect(canPress(passToBudi), isFalse);
      await peek.up();
      await tester.pumpAndSettle();
      expect(secret, findsNothing);

      final firstReveal = await lift(350);
      await tester.pumpAndSettle();
      expect(canPress(passToBudi), isTrue);
      await firstReveal.up();
      await tester.pumpAndSettle();
      expect(canPress(passToBudi), isTrue);
      expect(secret, findsNothing);

      expect(sound.playedSfx.skip(dealSoundStart), [
        HayoooSfx.cardPeek,
        HayoooSfx.cardPeek,
      ]);

      // Seat 1: pass after releasing the cover.
      await tester.tap(passToBudi);
      await tester.pumpAndSettle();
      expect(sound.playedSfx.last, HayoooSfx.cardPass);

      // Seat 2: pass while holding the cover lifted.
      final seat2Drag = await lift(350);
      await tester.pumpAndSettle();
      final passToCici = find.text(AppStrings.passToNext('Cici'));
      expect(canPress(passToCici), isTrue);
      await tester.tap(passToCici);
      await seat2Drag.up();
      await tester.pumpAndSettle();

      // Seat 3: reveal, release, and start round from closed state.
      final seat3Drag = await lift(350);
      await tester.pumpAndSettle();
      await seat3Drag.up();
      await tester.pumpAndSettle();
      final startTable = find.text(AppStrings.cardCloseAndStart);
      expect(canPress(startTable), isTrue);
      await tester.tap(startTable);
      await tester.pumpAndSettle();

      // Now on Table (P23). Go to Eliminate (P26).
      expect(find.text(AppStrings.tableTitle), findsOneWidget);
      expect(
        find.bySemanticsLabel(AppStrings.tableSeatCurrentSemantics('Budi')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip(AppStrings.back));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.homeHowToPlay));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.howToPlayTabRoles));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.roleReaper), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.homeResumeSession));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.tableTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.tableSelectOutCta));
      await tester.pumpAndSettle();

      // Eliminate the Vampire (with _FixedRandom => last seat/first depends
      // on shuffle; pick first active player to complete round quickly).
      // Pick one player -> confirm -> Reveal -> Next.
      final eliminateTarget = find.text('Ayu').first;
      await tester.tap(eliminateTarget);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.eliminateConfirmCta));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.revealBadgeLabel), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.viewRoundResultCta), findsOneWidget);
      await tester.tap(find.text(AppStrings.viewRoundResultCta));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.roundResultTitle), findsOneWidget);

      // Open Scoreboard (P39) and verify P42 reset keeps roster.
      await tester.tap(find.text(AppStrings.homeScoreboard));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.scoreboardTitle), findsOneWidget);
      expect(find.text('Ayu'), findsOneWidget);

      await tester.tap(
        find.byTooltip(AppStrings.sessionOptions(AppStrings.sessionUntitled)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.scoreboardResetSessionCta));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.resetSessionConfirmCta).last);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.homeResumeSession), findsOneWidget);
      final afterReset = await store.load();
      expect(afterReset.completedRounds, 0);
      expect(afterReset.players.map((p) => p.name).toList(), <String>[
        'Ayu',
        'Budi',
        'Cici',
      ]);
    },
  );

  for (final reaper in [false, true]) {
    testWidgets(
      'restores a pending ${reaper ? 'Reaper pull' : 'elimination'}',
      (tester) async {
        final game = Game(7)..deal();
        if (reaper) game.pick(Role.reaper);
        game.choose(Role.vampire);
        final target = game.state.players.singleWhere(
          (p) => p.id == game.state.candidate,
        );
        final store = InMemorySessionStore(
          SessionSnapshot(
            sessionRevision: game.rev,
            players: game.state.players,
            config: game.state.config,
            activeRound: game.state,
            setupStep: SetupStep.category,
          ),
        );
        await _pumpApp(
          tester,
          store,
          random: reaper ? null : SequenceRandom([2]),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.homeResumeSession));
        await tester.pumpAndSettle();

        expect(
          find.text(
            reaper
                ? AppStrings.reaperPullTitle(target.name)
                : AppStrings.eliminateConfirmTitle(target.name),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.text(
            reaper
                ? AppStrings.reaperPullCta(target.name)
                : AppStrings.eliminateConfirmCta,
          ),
        );
        await tester.pumpAndSettle();
        final saved = (await store.load()).activeRound!;
        expect(
          saved.phase,
          reaper ? RoundPhase.revealPulledRole : RoundPhase.revealRole,
        );
        expect(saved.turns.last.pulled ?? saved.turns.last.picked, target.id);
        if (!reaper) {
          await tester.tap(find.text(AppStrings.next));
          await tester.pumpAndSettle();
          expect(
            find.bySemanticsLabel(
              AppStrings.tableSeatCurrentSemantics('Nama 4'),
            ),
            findsOneWidget,
          );
          expect((await store.load()).activeRound!.currentSpeaker, 'p4');
        }
      },
    );
  }

  testWidgets('deal options can cancel an unfinished round before handoff', (
    tester,
  ) async {
    final game = Game(3);
    final store = InMemorySessionStore(
      SessionSnapshot(
        players: game.state.players,
        config: game.state.config,
        activeRound: game.state,
        setupStep: SetupStep.category,
      ),
    );
    await _pumpApp(tester, store);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.homeResumeSession));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppStrings.roundOptions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.tableCancelRoundAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.cancelRoundConfirmCta));
    await tester.pumpAndSettle();

    expect((await store.load()).activeRound, isNull);
    expect((await store.load()).cancelledPairId, game.state.pair.id);
    expect(find.text(AppStrings.setupCategoryTitle), findsOneWidget);
  });

  testWidgets('Home resumes the completed round as results, not a new round', (
    tester,
  ) async {
    final game = Game(3)
      ..deal()
      ..pick(Role.vampire)
      ..advance();
    final store = InMemorySessionStore(
      SessionSnapshot(
        sessionRevision: game.rev,
        players: game.state.players,
        activeRound: game.state,
        completedResults: [game.result],
        setupStep: SetupStep.category,
      ),
    );
    await _pumpApp(tester, store);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.finishedRoundBadge(1)), findsOneWidget);
    expect(find.text(AppStrings.activeRoundBadge(2)), findsNothing);
    await tester.tap(find.text(AppStrings.viewRoundResultCta));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.roundResultTitle), findsOneWidget);
  });

  testWidgets('create, resume, rename and delete saved sessions from Home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final store = InMemorySessionStore(
      SessionSnapshot(
        players: const [
          Player(id: 'one', name: 'Ayu', seat: 0),
          Player(id: 'two', name: 'Budi', seat: 1),
          Player(id: 'three', name: 'Cici', seat: 2),
        ],
        setupStep: SetupStep.roles,
      ),
    );
    await _pumpApp(tester, store);
    await tester.pumpAndSettle();

    Future<void> tap(String label) async {
      final target = find.text(label).last;
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(AppStrings.sessionsTitle);
    await tap(AppStrings.sessionCreate);
    await tester.enterText(find.byType(TextField), 'Sabtu');
    await tap(AppStrings.save);
    expect(find.text(AppStrings.setupPlayersTitle), findsOneWidget);
    expect((await store.load()).players, isEmpty);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(AppStrings.sessionsTitle);
    await tap(AppStrings.sessionUntitled);
    expect(find.text(AppStrings.setupRolesTitle), findsOneWidget);
    expect((await store.load()).players, hasLength(3));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(AppStrings.sessionsTitle);

    Future<void> options(String name) async {
      await tester.tap(find.byTooltip(AppStrings.sessionOptions(name)));
      await tester.pumpAndSettle();
    }

    final currentId = (await store.load()).sessionId;
    await options('Sabtu');
    await tap(AppStrings.sessionViewScore);
    expect(find.text(AppStrings.scoreboardTitle), findsOneWidget);
    expect(find.text('Sabtu'), findsOneWidget);
    expect(find.text(AppStrings.scoreboardEmptyTitle), findsOneWidget);
    expect((await store.load()).sessionId, currentId);
    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();

    await options('Sabtu');
    await tap(AppStrings.sessionRename);
    await tester.enterText(find.byType(TextField), 'Akhir pekan');
    await tap(AppStrings.save);
    expect(find.text('Akhir pekan'), findsOneWidget);

    await options('Akhir pekan');
    await tap(AppStrings.sessionDelete);
    expect(
      find.text(AppStrings.sessionDeleteTitle('Akhir pekan')),
      findsOneWidget,
    );
    await tap(AppStrings.cancel);
    expect(find.text('Akhir pekan'), findsOneWidget);
    await options('Akhir pekan');
    await tap(AppStrings.sessionDelete);
    await tap(AppStrings.sessionDelete);
    expect(find.text('Akhir pekan'), findsNothing);
    expect((await store.listSessions()).single.playerCount, 3);
  });
}
