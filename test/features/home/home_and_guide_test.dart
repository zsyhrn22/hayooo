import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/guide/presentation/how_to_play_screen.dart';
import 'package:hayooo/features/guide/presentation/roles_guide_screen.dart';
import 'package:hayooo/features/home/presentation/home_screen.dart';
import 'package:hayooo/features/home/presentation/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: buildHayoooTheme(), home: child);
}

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('SplashScreen hides 1 HP tagline and shows retry on error', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    var retried = false;
    await tester.pumpWidget(_wrap(const SplashScreen()));
    expect(find.text(AppStrings.splashTagline), findsNothing);
    expect(find.textContaining('1 HP'), findsNothing);

    await tester.pumpWidget(
      _wrap(
        SplashScreen(
          errorMessage: 'Bank kata gagal dimuat.',
          onRetry: () => retried = true,
        ),
      ),
    );
    expect(find.text('Bank kata gagal dimuat.'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    expect(retried, isTrue);
  });

  testWidgets('HomeScreen P02 fresh session routes correctly', (tester) async {
    _usePhoneViewport(tester);
    var started = false;
    var openedGuide = false;
    var openedScore = false;
    var openedPremium = false;

    await tester.pumpWidget(
      _wrap(
        HomeScreen(
          onStartNew: () => started = true,
          onResumeSession: () {},
          onOpenHowToPlay: () => openedGuide = true,
          onOpenScoreboard: () => openedScore = true,
          onOpenPremium: () => openedPremium = true,
        ),
      ),
    );

    expect(find.text(AppStrings.homeStartNew), findsOneWidget);
    expect(find.text(AppStrings.homeResumeSession), findsNothing);

    await tester.tap(find.text(AppStrings.homeStartNew));
    await tester.tap(find.text(AppStrings.homeHowToPlay));
    await tester.tap(find.text(AppStrings.homeScoreboard));
    await tester.tap(find.text(AppStrings.homePremium));

    expect(started, isTrue);
    expect(openedGuide, isTrue);
    expect(openedScore, isTrue);
    expect(openedPremium, isTrue);
  });

  testWidgets('Home keeps the guide available while a round is in progress', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    var resumed = false;
    var openedGuide = false;

    await tester.pumpWidget(
      _wrap(
        HomeScreen(
          hasActiveSession: true,
          isRoundInProgress: true,
          activeRoundNumber: 3,
          completedRounds: 2,
          onStartNew: () {},
          onResumeSession: () => resumed = true,
          onOpenHowToPlay: () => openedGuide = true,
          onOpenScoreboard: () {},
          onOpenPremium: () {},
        ),
      ),
    );

    expect(find.text(AppStrings.homeResumeSession), findsOneWidget);
    expect(find.text(AppStrings.activeRoundBadge(3)), findsOneWidget);

    await tester.tap(find.text(AppStrings.homeResumeSession));
    await tester.tap(find.text(AppStrings.homeHowToPlay));
    expect(find.text(AppStrings.homeScoreboard), findsNothing);
    expect(find.text(AppStrings.homePremium), findsNothing);

    expect(resumed, isTrue);
    expect(openedGuide, isTrue);
  });

  testWidgets('HomeScreen P03 between rounds shows completed count pill', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        HomeScreen(
          hasActiveSession: true,
          completedRounds: 2,
          onStartNew: () {},
          onResumeSession: () {},
          onOpenHowToPlay: () {},
          onOpenScoreboard: () {},
          onOpenPremium: () {},
        ),
      ),
    );

    expect(find.text(AppStrings.completedRoundsLabel(2)), findsOneWidget);
  });

  testWidgets('HowToPlayScreen and RolesGuideScreen switch tabs cleanly', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    var openedRoles = false;
    var openedFlow = false;

    await tester.pumpWidget(
      _wrap(
        HowToPlayScreen(
          onBack: () {},
          onOpenRolesTab: () => openedRoles = true,
        ),
      ),
    );

    expect(find.text(AppStrings.howToPlayExampleWordA), findsOneWidget);
    expect(find.text(AppStrings.howToPlayExampleWordB), findsOneWidget);
    await tester.tap(find.text(AppStrings.howToPlayTabRoles));
    expect(openedRoles, isTrue);

    await tester.pumpWidget(
      _wrap(
        RolesGuideScreen(onBack: () {}, onOpenFlowTab: () => openedFlow = true),
      ),
    );

    expect(find.text(AppStrings.roleMortal), findsOneWidget);
    expect(find.text(AppStrings.roleVampire), findsOneWidget);
    expect(find.text(AppStrings.rolePhantom), findsOneWidget);
    expect(find.text(AppStrings.roleJester), findsOneWidget);
    expect(find.text(AppStrings.roleJesterDesc), findsOneWidget);
    expect(find.text(AppStrings.roleReaper), findsOneWidget);
    expect(find.textContaining('Semua peran gratis'), findsNothing);
    expect(find.textContaining(AppStrings.campGood), findsNothing);
    expect(find.textContaining(AppStrings.campInfiltrator), findsNothing);
    expect(find.textContaining(AppStrings.campNeutral), findsNothing);
    expect(find.text(AppStrings.roleRequiredBadge), findsNothing);
    expect(find.text(AppStrings.roleOptionalBadge), findsNothing);
    await tester.tap(find.text(AppStrings.howToPlayTabFlow));
    expect(openedFlow, isTrue);
  });
}
