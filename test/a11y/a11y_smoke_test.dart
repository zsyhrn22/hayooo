import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/domain/scoring.dart';
import 'package:hayooo/features/game/domain/types.dart';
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
import 'package:hayooo/features/premium/presentation/premium_screen.dart';
import 'package:hayooo/features/premium/presentation/status_screen.dart';
import 'package:hayooo/features/scoring/presentation/result_screen.dart';
import 'package:hayooo/features/scoring/presentation/scoreboard_screen.dart';
import 'package:hayooo/features/setup/application/setup_state.dart';
import 'package:hayooo/features/setup/presentation/category_screen.dart';
import 'package:hayooo/features/setup/presentation/players_screen.dart';
import 'package:hayooo/features/setup/presentation/roles_screen.dart';
import 'package:material_ui/material_ui.dart';

const List<Size> _viewports = <Size>[
  Size(320, 640),
  Size(360, 780),
  Size(390, 844),
  Size(800, 1280),
];

const List<Player> _players = <Player>[
  Player(id: 'p1', name: 'Ayu', seat: 0),
  Player(id: 'p2', name: 'Budi', seat: 1),
  Player(id: 'p3', name: 'Cici', seat: 2),
  Player(id: 'p4', name: 'Dodi', seat: 3),
  Player(id: 'p5', name: 'Eka', seat: 4),
];

const List<Category> _categories = <Category>[
  Category(
    id: 'makanan-minuman',
    name: 'Makanan & Minuman',
    premium: false,
    position: 1,
  ),
  Category(id: 'tempat', name: 'Tempat', premium: false, position: 2),
  Category(
    id: 'hiburan-digital',
    name: 'Hiburan & Digital',
    premium: true,
    position: 3,
  ),
];

const List<TableSeat> _seats = <TableSeat>[
  TableSeat(playerId: 'p1', name: 'Ayu', seat: 0, isActive: true),
  TableSeat(playerId: 'p2', name: 'Budi', seat: 1, isActive: true),
  TableSeat(playerId: 'p3', name: 'Cici', seat: 2, isActive: true),
  TableSeat(playerId: 'p4', name: 'Dodi', seat: 3, isActive: false),
  TableSeat(playerId: 'p5', name: 'Eka', seat: 4, isActive: true),
];

void main() {
  testWidgets(
    'core screens avoid overflow across breakpoints and 1.3x/2.0x text scales',
    (tester) async {
      final setupState = SetupState.fromPlayers(_players);
      final roundResult = RoundResult(
        roundId: 'ronde',
        winner: Faction.good,
        original: 'Nasi goreng',
        similar: 'Nasi uduk',
        category: _categories.first,
        roles: {for (final player in _players) player.id: Role.reaper},
        scores: [
          for (final player in _players)
            ScoreDelta(
              playerId: player.id,
              won: true,
              base: 100,
              survival: 0,
              clean: 40,
              pull: 0,
            ),
        ],
      );
      final screens = <(String, Widget)>[
        (
          'Home',
          HomeScreen(
            onStartNew: () {},
            onResumeSession: () {},
            onOpenHowToPlay: () {},
            onOpenScoreboard: () {},
            onOpenPremium: () {},
            onManageSessions: () {},
            hasActiveSession: true,
            sessionTitle: 'Sesi Jumat malam bareng teman satu kantor',
          ),
        ),
        (
          'Sessions',
          SessionsScreen(
            store: InMemorySessionStore(
              SessionSnapshot(
                players: _players,
                title: 'Sesi Jumat malam bareng teman satu kantor',
              ),
            ),
            changeSession: (action) => action(),
            onResume: () {},
            onBack: () {},
          ),
        ),
        ('Splash', const SplashScreen()),
        ('Guide', HowToPlayScreen(onBack: () {}, onOpenRolesTab: () {})),
        ('Roles guide', RolesGuideScreen(onBack: () {}, onOpenFlowTab: () {})),
        (
          'Choose player',
          EliminateScreen(seats: _seats, onSelectPlayer: (_) {}, onBack: () {}),
        ),
        (
          'Target confirmation',
          ConfirmTargetScreen(
            playerName: 'Nama pemain yang cukup panjang',
            isReaperPull: true,
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
        (
          'Reaper',
          ReaperScreen(
            reaperName: 'Ayu Dengan Nama Pemain Panjang',
            targetCandidates: _seats,
            onSelectTarget: (_) {},
          ),
        ),
        (
          'Reveal',
          RevealScreen(
            playerName: 'Ayu Dengan Nama Pemain Panjang',
            role: Role.jester,
            wasPulledByReaper: true,
            onNext: () {},
          ),
        ),
        ('Win', WinScreen(moment: WinMoment.phantom, onViewResult: () {})),
        (
          'Round result',
          ResultScreen(
            result: roundResult,
            players: _players,
            winnerRole: Role.reaper,
            onNextRound: () {},
            onOpenScoreboard: () {},
            onBackToHome: () {},
          ),
        ),
        (
          'Scoreboard',
          ScoreboardScreen(
            summary: rankSession('sesi', _players, [roundResult]),
            playerNames: {for (final p in _players) p.id: p.name},
            onBack: () {},
            onPlayAgain: () {},
            onResetSession: () {},
          ),
        ),
        (
          'Subscription status',
          SubscriptionStatusScreen(
            mode: SubscriptionStatusMode.active,
            validUntilLabel: '30 Desember 2026',
            onBack: () {},
            onRestore: () {},
            onRenew: () {},
            onManage: () {},
          ),
        ),
        (
          'Players',
          PlayersScreen(
            players: _players,
            onAddPlayer: (_) => null,
            onRenamePlayer: (_, _) => null,
            onRemovePlayer: (_) {},
            onReorderPlayer: (_, _) {},
            onBack: () {},
            onNext: () {},
          ),
        ),
        (
          'Roles',
          RolesScreen(
            state: setupState,
            canIncrement: (_) => true,
            onAdjustRole: ({vampire, phantom, jester, reaper}) {},
            onApplyPreset: ({reaperAtSix}) {},
            onBack: () {},
            onNext: () {},
          ),
        ),
        (
          'Category',
          CategoryScreen(
            state: setupState,
            categories: _categories,
            isPremiumActive: false,
            onSelectRandom: () {},
            onSelectAllOpen: () {},
            onToggleCategory: (_) {},
            onLockedCategoryTap: () {},
            onTimerChanged: (_) {},
            onBack: () {},
            onStartRound: () {},
          ),
        ),
        (
          'DealOpen',
          DealScreen(
            playerName: 'Ayu',
            nextPlayerName: 'Budi',
            seatNumber: 1,
            totalPlayers: 5,
            isLastPlayer: false,
            isOpen: true,
            revealedContent: const SecretCardContent(word: 'Lontong', note: ''),
            onRevealCommitted: () {},
            onAdvance: () async {},
            onBackToHome: () {},
          ),
        ),
        (
          'Table',
          TableScreen(
            seats: _seats,
            firstSpeakerName: 'Ayu',
            timerDuration: TimerDuration.seconds15,
            remainingMs: 9000,
            isTimerRunning: false,
            onToggleTimer: () {},
            onResetTimer: () {},
            onSelectOut: () {},
            onCancelRound: () {},
            onBackToHome: () {},
          ),
        ),
        (
          'Premium',
          PremiumScreen(onBack: () {}, onSubscribe: () {}, onRestore: () {}),
        ),
      ];

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final viewport in _viewports) {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1;
        for (final scale in <double>[1, 1.3, 2]) {
          for (final (name, widget) in screens) {
            await tester.pumpWidget(
              MaterialApp(
                theme: buildHayoooTheme(),
                home: MediaQuery(
                  data: MediaQueryData(
                    size: viewport,
                    disableAnimations: true,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: widget,
                ),
              ),
            );
            await tester.pump();
            await tester.pump();
            final err = tester.takeException();
            expect(
              err,
              isNull,
              reason: 'Overflow on $name @ $viewport scale=$scale: $err',
            );
          }
        }
      }
    },
  );
}
