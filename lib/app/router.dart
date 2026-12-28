import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hayooo/app/bootstrap.dart';
import 'package:hayooo/app/providers.dart';
import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/audio/sound_engine.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/feedback/hayooo_haptics.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/application/round_controller.dart';
import 'package:hayooo/features/game/application/round_view.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/domain/commands.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/presentation/cancel_sheet.dart';
import 'package:hayooo/features/game/presentation/confirm_target_screen.dart';
import 'package:hayooo/features/game/presentation/deal_screen.dart';
import 'package:hayooo/features/game/presentation/eliminate_sheet.dart';
import 'package:hayooo/features/game/presentation/reaper_screen.dart';
import 'package:hayooo/features/game/presentation/reveal_screen.dart';
import 'package:hayooo/features/game/presentation/secret_card.dart';
import 'package:hayooo/features/game/presentation/table_screen.dart';
import 'package:hayooo/features/game/presentation/win_screen.dart';
import 'package:hayooo/features/guide/presentation/how_to_play_screen.dart';
import 'package:hayooo/features/guide/presentation/roles_guide_screen.dart';
import 'package:hayooo/features/home/presentation/home_screen.dart';
import 'package:hayooo/features/home/presentation/sessions_screen.dart';
import 'package:hayooo/features/home/presentation/splash_screen.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/presentation/premium_screen.dart';
import 'package:hayooo/features/premium/presentation/status_screen.dart';
import 'package:hayooo/features/scoring/presentation/reset_sheet.dart';
import 'package:hayooo/features/scoring/presentation/result_screen.dart';
import 'package:hayooo/features/scoring/presentation/scoreboard_screen.dart';
import 'package:hayooo/features/setup/presentation/category_screen.dart';
import 'package:hayooo/features/setup/presentation/players_screen.dart';
import 'package:hayooo/features/setup/presentation/roles_screen.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String _routeForPhase(RoundController round) {
  final view = round.view;
  if (view == null) {
    return '/';
  }
  return switch (view) {
    DealClosedView() || DealOpenView() || DealConsumedView() => '/round/deal',
    TableView() => '/round/table',
    EliminatePickView() => '/round/eliminate',
    RevealView(:final isPulled) =>
      isPulled ? '/round/reveal/target' : '/round/reveal',
    ReaperPickView() => '/round/reveal/reaper',
    WinSplashView(:final headlineKey) => switch (headlineKey) {
      WinHeadline.jester => '/round/reveal/jester-win',
      WinHeadline.mortal => '/round/win/mortal',
      WinHeadline.vampire => '/round/win/vampire',
      WinHeadline.phantom => '/round/win/phantom',
      WinHeadline.reaper => '/round/win/reaper',
    },
    ResultView() => '/round/result',
  };
}

Future<void> _saveDraft(
  BuildContext context,
  AppBootstrapController bootstrap,
  SetupStep step,
) async {
  try {
    await bootstrap.persistSetup(step: step);
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.sessionActionError)),
      );
    }
  }
}

String _billingFeedback(String? code) => switch (code) {
  'billing_offline' => AppStrings.premiumOfflineError,
  'billing_unavailable' => AppStrings.premiumBillingUnavailable,
  'billing_offers_unavailable' =>
    'Penawaran Google Play belum tersedia saat ini.',
  'billing_purchase_failed' => 'Pembelian belum berhasil. Silakan coba lagi.',
  'billing_manage_unavailable' => 'Halaman kelola Google Play tidak tersedia.',
  'billing_completion_pending' =>
    'Pembelian sedang dikonfirmasi oleh Google Play.',
  _ => '',
};

final routerProvider = Provider<GoRouter>((ref) {
  final bootstrap = ref.watch(appBootstrapProvider);
  final round = ref.watch(roundControllerProvider);
  final setup = ref.watch(setupControllerProvider);
  final entitlement = ref.watch(entitlementControllerProvider);
  final sound = ref.watch(soundControllerProvider);
  final locationTracker = ref.watch(routeLocationProvider);
  final lifecycle = ref.watch(lifecycleGuardProvider);
  final refresh = Listenable.merge(<Listenable>[bootstrap, round, entitlement]);

  String resumeLocation() {
    if (round.view != null) return _routeForPhase(round);
    return switch (bootstrap.snapshot?.setupStep) {
      SetupStep.roles => '/setup/roles',
      SetupStep.category => '/setup/category',
      _ => '/setup/players',
    };
  }

  Future<bool> roundAction(BuildContext context, Command command) async {
    try {
      return await round.dispatch(command);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.roundActionError)),
        );
      }
      return false;
    }
  }

  Future<void> cancelRound(BuildContext context) async {
    round.concealCard();
    if (round.view case TableView(isTimerRunning: true)) {
      await round.pauseTimer();
    }
    if (!context.mounted) return;
    final revision = round.revision;
    if (!await showCancelRoundSheet(context) || !context.mounted) return;
    final cancelled = await roundAction(
      context,
      CancelRound(expectedRevision: revision),
    );
    if (!cancelled) return;
    await bootstrap.syncBankIfDeferred();
    await bootstrap.reloadSnapshot();
    if (context.mounted) context.go('/setup/category');
  }

  Widget confirmTarget(
    BuildContext context,
    Player candidate, {
    required bool isReaperPull,
  }) {
    return ConfirmTargetScreen(
      playerName: candidate.name,
      isReaperPull: isReaperPull,
      onConfirm: () {
        sound.playSfx(HayoooSfx.eliminate, volume: 0.9);
        unawaited(HayoooHaptics.eliminate());
        unawaited(
          roundAction(context, ConfirmAction(expectedRevision: round.revision)),
        );
      },
      onCancel: () => unawaited(
        roundAction(context, DismissSheet(expectedRevision: round.revision)),
      ),
    );
  }

  Widget premiumStatus(BuildContext context) {
    final ent = entitlement.state;
    final mode = switch (ent.status) {
      EntitlementStatus.restoring => SubscriptionStatusMode.restoring,
      EntitlementStatus.offlineError => SubscriptionStatusMode.offline,
      EntitlementStatus.expired => SubscriptionStatusMode.expired,
      EntitlementStatus.active => SubscriptionStatusMode.active,
      _ => SubscriptionStatusMode.expired,
    };
    final validUntil = ent.validUntilUtc == null
        ? null
        : DateFormat('d MMM y').format(ent.validUntilUtc!.toLocal());
    final feedback = ent.messageCode == 'billing_offers_unavailable'
        ? ''
        : _billingFeedback(ent.messageCode);
    return SubscriptionStatusScreen(
      mode: mode,
      validUntilLabel: validUntil,
      feedbackMessage: feedback.isEmpty ? null : feedback,
      onBack: () => context.canPop() ? context.pop() : context.go('/'),
      onRestore: () => unawaited(entitlement.restore()),
      onRenew: () => context.go('/premium'),
      onManage: () => unawaited(entitlement.openManageSubscriptions()),
    );
  }

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.uri.path;
      locationTracker.current = path;
      lifecycle.notifyRouteChanged();
      scheduleMicrotask(() => sound.updateForRoute(path));

      if (!bootstrap.isReady) {
        return path == '/splash' ? null : '/splash';
      }

      if (path == '/splash') {
        return '/';
      }

      final activeView = round.view;
      final isRoundActive = activeView != null;
      final isRoundRoute = path.startsWith('/round/');

      if (isRoundActive) {
        final expected = _routeForPhase(round);
        // Stepping away keeps the current round private. Other sessions expose
        // only their finished-round totals through the saved leaderboard.
        final viewedSession = state.pathParameters['scoreSessionId'];
        if (path == '/' ||
            path == '/sessions' ||
            path == '/how-to-play' ||
            path == '/how-to-play/roles' ||
            (viewedSession != null &&
                viewedSession != bootstrap.snapshot?.sessionId)) {
          return null;
        }
        if (path != expected) {
          return expected;
        }
        return null;
      }

      if (isRoundRoute) {
        return '/';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (context, state) => ListenableBuilder(
          listenable: bootstrap,
          builder: (context, _) => SplashScreen(
            errorMessage: bootstrap.errorMessage,
            onRetry: bootstrap.initialize,
          ),
        ),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            bootstrap,
            round,
            entitlement,
            sound,
          ]),
          builder: (context, _) {
            final view = round.view;
            final isRoundInProgress = view != null && view is! ResultView;
            return HomeScreen(
              hasActiveSession: bootstrap.hasActiveSession,
              sessionTitle: bootstrap.snapshot?.title ?? '',
              isRoundInProgress: isRoundInProgress,
              pendingResultRoundNumber: view is ResultView
                  ? view.roundNumber
                  : null,
              activeRoundNumber: isRoundInProgress
                  ? bootstrap.completedRounds + 1
                  : null,
              completedRounds: bootstrap.completedRounds,
              isPremiumActive: entitlement.state.isPremiumActive,
              soundEnabled: sound.isEnabled,
              onToggleSound: sound.toggle,
              onStartNew: () => context.go('/setup/players'),
              onResumeSession: () => context.go(resumeLocation()),
              onManageSessions: () => context.push('/sessions'),
              onOpenHowToPlay: () => context.push('/how-to-play'),
              onOpenScoreboard: () => context.push('/scoreboard'),
              onOpenPremium: () => context.push(
                entitlement.state.isPremiumActive
                    ? '/premium/status'
                    : '/premium',
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/sessions',
        builder: (context, state) => SessionsScreen(
          store: bootstrap.sessionStore,
          changeSession: bootstrap.changeSession,
          onResume: () => context.go(resumeLocation()),
          onViewScore: (id) =>
              context.push('/sessions/${Uri.encodeComponent(id)}/scoreboard'),
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      GoRoute(
        path: '/sessions/:scoreSessionId/scoreboard',
        builder: (context, state) {
          final id = state.pathParameters['scoreSessionId']!;
          return SavedScoreboardScreen(
            key: ValueKey(id),
            store: bootstrap.sessionStore,
            sessionId: id,
            onBack: () =>
                context.canPop() ? context.pop() : context.go('/sessions'),
          );
        },
      ),
      GoRoute(
        path: '/how-to-play',
        builder: (context, state) => HowToPlayScreen(
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
          onOpenRolesTab: () => context.canPop()
              ? context.pushReplacement('/how-to-play/roles')
              : context.go('/how-to-play/roles'),
        ),
      ),
      GoRoute(
        path: '/how-to-play/roles',
        builder: (context, state) => RolesGuideScreen(
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
          onOpenFlowTab: () => context.canPop()
              ? context.pushReplacement('/how-to-play')
              : context.go('/how-to-play'),
        ),
      ),
      GoRoute(
        path: '/setup/players',
        builder: (context, state) {
          void save() =>
              unawaited(_saveDraft(context, bootstrap, SetupStep.players));
          void back() => context.go('/');
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back();
            },
            child: ListenableBuilder(
              listenable: setup,
              builder: (context, _) => PlayersScreen(
                players: setup.state.players,
                onAddPlayer: (name) {
                  final error = setup.addPlayer(name);
                  if (error == null) save();
                  return error;
                },
                onRenamePlayer: (id, name) {
                  final error = setup.renamePlayer(id, name);
                  if (error == null) save();
                  return error;
                },
                onRemovePlayer: (id) {
                  setup.removePlayer(id);
                  save();
                },
                onReorderPlayer: (from, to) {
                  setup.reorderPlayer(from, to);
                  save();
                },
                onBack: back,
                onNext: () {
                  unawaited(_saveDraft(context, bootstrap, SetupStep.roles));
                  context.go('/setup/roles');
                },
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: '/setup/roles',
        builder: (context, state) {
          void save(SetupStep step) =>
              unawaited(_saveDraft(context, bootstrap, step));
          void back() {
            save(SetupStep.players);
            context.go('/setup/players');
          }

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) back();
            },
            child: ListenableBuilder(
              listenable: setup,
              builder: (context, _) => RolesScreen(
                state: setup.state,
                canIncrement: setup.canIncrementRole,
                onAdjustRole: ({vampire, phantom, jester, reaper}) {
                  setup.updateRoleCount(
                    vampire: vampire,
                    phantom: phantom,
                    jester: jester,
                    reaper: reaper,
                  );
                  save(SetupStep.roles);
                },
                onApplyPreset: ({reaperAtSix}) {
                  setup.applyPreset(reaperAtSix: reaperAtSix);
                  save(SetupStep.roles);
                },
                onBack: back,
                onNext: () {
                  save(SetupStep.category);
                  context.go('/setup/category');
                },
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: '/setup/category',
        builder: (context, state) => _SetupCategoryRoute(bootstrap: bootstrap),
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) => ListenableBuilder(
          listenable: entitlement,
          builder: (context, _) {
            final ent = entitlement.state;
            if (ent.isPremiumActive &&
                ent.status != EntitlementStatus.restoring) {
              return premiumStatus(context);
            }
            final offer = entitlement.offers.firstOrNull;
            final feedback = _billingFeedback(ent.messageCode);
            return PremiumScreen(
              localizedPrice: offer?.localizedPrice,
              isSubscribing: entitlement.isOfferActionInProgress,
              isRestoring: ent.status == EntitlementStatus.restoring,
              errorMessage: feedback.isEmpty ? null : feedback,
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
              onSubscribe: () {
                if (offer != null) {
                  unawaited(entitlement.buy(offer));
                } else {
                  unawaited(entitlement.loadOffers());
                }
              },
              onRestore: () => unawaited(entitlement.restore()),
            );
          },
        ),
      ),
      GoRoute(
        path: '/premium/status',
        builder: (context, state) => ListenableBuilder(
          listenable: entitlement,
          builder: (context, _) => premiumStatus(context),
        ),
      ),
      GoRoute(
        path: '/round/deal',
        builder: (context, state) => ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[round, sound]),
          builder: (context, _) {
            final view = round.view;
            final player = switch (view) {
              DealClosedView(
                :final playerName,
                :final seatIndex,
                :final totalSeats,
              ) =>
                (playerName, seatIndex, totalSeats),
              DealOpenView(
                :final playerName,
                :final seatIndex,
                :final totalSeats,
              ) =>
                (playerName, seatIndex, totalSeats),
              DealConsumedView(
                :final playerName,
                :final seatIndex,
                :final totalSeats,
              ) =>
                (playerName, seatIndex, totalSeats),
              _ => null,
            };
            if (player == null) return const SizedBox.shrink();
            final (name, seat, total) = player;
            final colors = context.hayoooColors;
            final peek = round.cardPeek;
            return DealScreen(
              playerName: name,
              nextPlayerName: _nextPlayerName(bootstrap, seat + 1),
              seatNumber: seat + 1,
              totalPlayers: total,
              isLastPlayer: seat + 1 == total,
              isOpen: view is DealOpenView,
              cardWasDealt: view is DealConsumedView,
              soundEnabled: sound.isEnabled,
              onToggleSound: sound.toggle,
              revealedContent: view is DealOpenView
                  ? _buildCardContent(colors, view)
                  : null,
              peekContent: peek == null
                  ? null
                  : _buildCardContent(colors, peek),
              onPeekStart: () {
                sound.playSfx(HayoooSfx.cardPeek, volume: 0.7);
                unawaited(HayoooHaptics.cardPeek());
                round.beginCardPeek();
              },
              onPeekEnd: round.endCardPeek,
              onRevealCommitted: () async {
                if (view is! DealClosedView) return;
                unawaited(HayoooHaptics.cardReveal());
                try {
                  await round.dispatch(
                    OpenCard(expectedRevision: round.revision),
                  );
                } on Object {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text(AppStrings.cardOpenError)),
                    );
                  }
                } finally {
                  round.endCardPeek();
                }
              },
              onAdvance: () async {
                sound.playSfx(HayoooSfx.cardPass, volume: 0.85);
                unawaited(HayoooHaptics.cardPass());
                await roundAction(
                  context,
                  PassCard(expectedRevision: round.revision),
                );
              },
              onCancelRound: () => cancelRound(context),
              onBackToHome: () {
                round.concealCard();
                context.go('/');
              },
            );
          },
        ),
      ),
      GoRoute(
        path: '/round/table',
        builder: (context, state) => ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[round, sound]),
          builder: (context, _) {
            final view = round.view;
            if (view is! TableView) {
              return const SizedBox.shrink();
            }
            final seats = <TableSeat>[
              for (final p in view.activePlayers)
                TableSeat(
                  playerId: p.id,
                  name: p.name,
                  seat: p.seat,
                  isActive: true,
                ),
              for (final out in view.eliminatedPlayers)
                TableSeat(
                  playerId: out.player.id,
                  name: out.player.name,
                  seat: out.player.seat,
                  isActive: false,
                  revealedRole: out.role,
                ),
            ]..sort((a, b) => a.seat.compareTo(b.seat));

            return TableScreen(
              seats: seats,
              firstSpeakerName: view.firstSpeakerName,
              timerDuration: view.timerDuration,
              remainingMs: view.timerRemainingMs,
              isTimerRunning: view.isTimerRunning,
              soundEnabled: sound.isEnabled,
              onToggleSound: sound.toggle,
              onFinalCountdownTick: () =>
                  sound.playSfx(HayoooSfx.timerTick, volume: 0.65),
              onTimeUp: () {
                sound.playSfx(HayoooSfx.timerEnd, volume: 0.9);
                unawaited(HayoooHaptics.timeUp());
              },
              onToggleTimer: () {
                if (view.isTimerRunning) {
                  unawaited(round.pauseTimer());
                } else {
                  round.startTimer();
                }
              },
              onResetTimer: () => unawaited(round.pauseTimer(reset: true)),
              onNextSpeaker: () {
                sound.playSfx(HayoooSfx.cardPass, volume: 0.6);
                unawaited(HayoooHaptics.cardPeek());
                unawaited(round.nextSpeaker());
              },
              onSelectOut: round.beginElimination,
              onCancelRound: () => cancelRound(context),
              onBackToHome: () async {
                if (view.isTimerRunning || round.isBusy) {
                  await round.pauseTimer();
                }
                if (context.mounted) context.go('/');
              },
            );
          },
        ),
      ),
      GoRoute(
        path: '/round/eliminate',
        builder: (context, state) => ListenableBuilder(
          listenable: round,
          builder: (context, _) {
            final view = round.view;
            if (view is! EliminatePickView) {
              return const SizedBox.shrink();
            }
            if (view.candidate case final candidate?) {
              return confirmTarget(context, candidate, isReaperPull: false);
            }
            final seats = <TableSeat>[
              for (final p in view.activePlayers)
                TableSeat(
                  playerId: p.id,
                  name: p.name,
                  seat: p.seat,
                  isActive: true,
                ),
              for (final out in view.eliminatedPlayers)
                TableSeat(
                  playerId: out.player.id,
                  name: out.player.name,
                  seat: out.player.seat,
                  isActive: false,
                  revealedRole: out.role,
                ),
            ]..sort((a, b) => a.seat.compareTo(b.seat));
            void back() => unawaited(round.back());
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) back();
              },
              child: EliminateScreen(
                seats: seats,
                onBack: back,
                onSelectPlayer: (id) => unawaited(
                  roundAction(
                    context,
                    ChooseTarget(id, expectedRevision: round.revision),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/round/reveal',
        builder: (context, state) => _RevealRoute(round: round, sound: sound),
      ),
      GoRoute(
        path: '/round/reveal/target',
        builder: (context, state) => _RevealRoute(round: round, sound: sound),
      ),
      GoRoute(
        path: '/round/reveal/reaper',
        builder: (context, state) => ListenableBuilder(
          listenable: round,
          builder: (context, _) {
            final view = round.view;
            if (view is! ReaperPickView) {
              return const SizedBox.shrink();
            }
            if (view.candidate case final candidate?) {
              return confirmTarget(context, candidate, isReaperPull: true);
            }
            final candidates = <TableSeat>[
              for (final p in view.activeTargets)
                TableSeat(
                  playerId: p.id,
                  name: p.name,
                  seat: p.seat,
                  isActive: true,
                ),
            ];
            return PopScope(
              canPop: false,
              child: ReaperScreen(
                reaperName: view.reaperName,
                targetCandidates: candidates,
                onSelectTarget: (id) => unawaited(
                  roundAction(
                    context,
                    ChooseTarget(id, expectedRevision: round.revision),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/round/reveal/jester-win',
        builder: (context, state) => _WinRoute(
          moment: WinMoment.jester,
          sound: sound,
          onViewResult: () => unawaited(
            round.dispatch(AdvancePhase(expectedRevision: round.revision)),
          ),
        ),
      ),
      GoRoute(
        path: '/round/win/mortal',
        builder: (context, state) => _WinRoute(
          moment: WinMoment.mortal,
          sound: sound,
          onViewResult: () => unawaited(
            round.dispatch(AdvancePhase(expectedRevision: round.revision)),
          ),
        ),
      ),
      GoRoute(
        path: '/round/win/vampire',
        builder: (context, state) => _WinRoute(
          moment: WinMoment.vampire,
          sound: sound,
          onViewResult: () => unawaited(
            round.dispatch(AdvancePhase(expectedRevision: round.revision)),
          ),
        ),
      ),
      GoRoute(
        path: '/round/win/phantom',
        builder: (context, state) => _WinRoute(
          moment: WinMoment.phantom,
          sound: sound,
          onViewResult: () => unawaited(
            round.dispatch(AdvancePhase(expectedRevision: round.revision)),
          ),
        ),
      ),
      GoRoute(
        path: '/round/win/reaper',
        builder: (context, state) => _WinRoute(
          moment: WinMoment.reaper,
          sound: sound,
          onViewResult: () => unawaited(
            round.dispatch(AdvancePhase(expectedRevision: round.revision)),
          ),
        ),
      ),
      GoRoute(
        path: '/round/result',
        builder: (context, state) => ListenableBuilder(
          listenable: round,
          builder: (context, _) {
            final view = round.view;
            if (view is! ResultView) {
              return const SizedBox.shrink();
            }
            final roster = bootstrap.snapshot?.players ?? const <Player>[];
            Future<void> leave(String target) async {
              final ok = await round.dispatch(
                target == '/scoreboard'
                    ? ShowScores(expectedRevision: round.revision)
                    : AdvancePhase(expectedRevision: round.revision),
              );
              if (ok) {
                await bootstrap.syncBankIfDeferred();
                await bootstrap.reloadSnapshot();
                if (context.mounted) {
                  context.go(target);
                }
              }
            }

            return ResultScreen(
              result: view.result,
              winnerRole: Role.values.byName(view.headlineKey.name),
              players: roster,
              onNextRound: () => unawaited(leave('/setup/category')),
              onOpenScoreboard: () => unawaited(leave('/scoreboard')),
              onBackToHome: () => unawaited(leave('/')),
            );
          },
        ),
      ),
      GoRoute(
        path: '/scoreboard',
        builder: (context, state) => ListenableBuilder(
          listenable: bootstrap,
          builder: (context, _) => ScoreboardScreen(
            summary: bootstrap.buildSummary(),
            sessionTitle: bootstrap.snapshot?.title ?? '',
            playerNames: bootstrap.buildPlayerNames(),
            onBack: () => context.canPop() ? context.pop() : context.go('/'),
            onPlayAgain: () => context.go(resumeLocation()),
            onResetSession: () async {
              final confirmed = await showResetSessionSheet(context);
              if (!confirmed) return;
              final store = ref.read(sessionStoreProvider);
              final latest = await store.load();
              await bootstrap.changeSession(
                () => store.resetSessionKeepPlayers(latest.sessionRevision),
              );
              if (context.mounted) {
                context.go('/');
              }
            },
          ),
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

String? _nextPlayerName(AppBootstrapController bootstrap, int nextSeatIndex) {
  final players = bootstrap.snapshot?.players;
  if (players == null || nextSeatIndex < 0 || nextSeatIndex >= players.length) {
    return null;
  }
  return players[nextSeatIndex].name;
}

SecretCardContent _buildCardContent(HayoooColors colors, DealOpenView view) {
  return switch (view.role) {
    Role.phantom => SecretCardContent(
      isPhantom: true,
      roleLabel: AppStrings.rolePhantom,
      roleIconAsset: AppAssets.rolePhantom,
      roleAccent: colors.rolePhantom,
      note: view.note,
    ),
    Role.reaper => SecretCardContent(
      word: view.word,
      roleLabel: AppStrings.roleReaper,
      roleIconAsset: AppAssets.roleReaper,
      roleAccent: colors.roleReaper,
      note: view.note,
    ),
    Role.jester => SecretCardContent(
      word: view.word,
      roleLabel: AppStrings.roleJester,
      roleIconAsset: AppAssets.roleJester,
      roleAccent: colors.roleJester,
      note: view.note,
    ),
    _ => SecretCardContent(word: view.word, note: view.note),
  };
}

class _RevealRoute extends StatefulWidget {
  const new({required this.round, required this.sound});

  final RoundController round;
  final SoundController sound;

  @override
  State<_RevealRoute> createState() => _RevealRouteState();
}

class _RevealRouteState extends State<_RevealRoute> {
  int? _lastAnnouncedRevision;

  void _announce(RevealView view) {
    final rev = widget.round.revision;
    if (_lastAnnouncedRevision == rev) return;
    _lastAnnouncedRevision = rev;
    scheduleMicrotask(() {
      final isDark =
          view.role == Role.vampire ||
          view.role == Role.phantom ||
          (view.role == Role.jester && view.isPulled);
      widget.sound.playSfx(
        isDark ? HayoooSfx.revealDark : HayoooSfx.revealGood,
        volume: 0.85,
      );
      unawaited(HayoooHaptics.reveal());
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.round,
      builder: (context, _) {
        final view = widget.round.view;
        if (view is! RevealView) {
          return const SizedBox.shrink();
        }
        _announce(view);
        return PopScope(
          canPop: false,
          child: RevealScreen(
            playerName: view.playerName,
            role: view.role,
            wasPulledByReaper: view.isPulled,
            onNext: () => unawaited(
              widget.round.dispatch(
                AdvancePhase(expectedRevision: widget.round.revision),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WinRoute extends StatefulWidget {
  const new({
    required this.moment,
    required this.sound,
    required this.onViewResult,
  });

  final WinMoment moment;
  final SoundController sound;
  final VoidCallback onViewResult;

  @override
  State<_WinRoute> createState() => _WinRouteState();
}

class _WinRouteState extends State<_WinRoute> {
  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      final sfx = switch (widget.moment) {
        WinMoment.jester => HayoooSfx.winJester,
        WinMoment.vampire || WinMoment.phantom => HayoooSfx.winDark,
        WinMoment.mortal || WinMoment.reaper => HayoooSfx.winGood,
      };
      widget.sound.playSfx(sfx, volume: 0.92);
      unawaited(HayoooHaptics.win());
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: WinScreen(moment: widget.moment, onViewResult: widget.onViewResult),
  );
}

class _SetupCategoryRoute extends StatefulWidget {
  const new({required this.bootstrap});

  final AppBootstrapController bootstrap;

  @override
  State<_SetupCategoryRoute> createState() => _SetupCategoryRouteState();
}

class _SetupCategoryRouteState extends State<_SetupCategoryRoute> {
  bool _starting = false;
  String? _error;

  Future<void> _startRound() async {
    final bank = widget.bootstrap.wordBank;
    if (bank == null || _starting) {
      return;
    }
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      await widget.bootstrap.persistSetup();
      final entState = widget.bootstrap.entitlementController
          .stateForNextDraw();
      final roundId = 'r-${DateTime.now().microsecondsSinceEpoch}';
      final started = await widget.bootstrap.roundController.startRound(
        id: roundId,
        bank: bank,
        premium: entState.isPremiumActive,
      );
      if (!started && mounted) {
        setState(() {
          _error = 'Ronde belum bisa dimulai. Periksa pemain dan kategori.';
        });
      }
      if (started) {
        await widget.bootstrap.reloadSnapshot();
      }
    } on Object {
      if (mounted) {
        setState(() {
          _error = 'Pasangan kata gagal disiapkan. Coba ganti kategori.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _starting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final setup = widget.bootstrap.setupController;
    final entitlement = widget.bootstrap.entitlementController;

    void save(SetupStep step) =>
        unawaited(_saveDraft(context, widget.bootstrap, step));
    void back() {
      if (_starting) return;
      save(SetupStep.roles);
      context.go('/setup/roles');
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          setup,
          entitlement,
          widget.bootstrap,
        ]),
        builder: (context, _) {
          final isPremium = entitlement.state.isPremiumActive;
          return CategoryScreen(
            state: setup.state,
            categories: widget.bootstrap.categories,
            isPremiumActive: isPremium,
            errorMessage: _error,
            isStarting: _starting,
            onSelectRandom: () {
              setup.selectRandomCategories();
              save(SetupStep.category);
            },
            onSelectAllOpen: () {
              setup.selectAllOpenCategories(
                widget.bootstrap.categories,
                isPremium,
              );
              save(SetupStep.category);
            },
            onToggleCategory: (id) {
              final category = widget.bootstrap.categories.firstWhere(
                (c) => c.id == id,
              );
              setup.toggleCategory(id, isOpen: !category.premium || isPremium);
              save(SetupStep.category);
            },
            onLockedCategoryTap: () => context.push('/premium'),
            onTimerChanged: (timer) {
              setup.setTimer(timer);
              save(SetupStep.category);
            },
            onBack: back,
            onStartRound: () => unawaited(_startRound()),
          );
        },
      ),
    );
  }
}
