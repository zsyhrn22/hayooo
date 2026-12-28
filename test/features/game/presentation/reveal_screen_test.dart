import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/presentation/reveal_screen.dart';
import 'package:hayooo/features/home/presentation/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the reveal frame matches the boot loading frame', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    final frame = find.byType(HayoooOrnamentFrame);

    for (final screenWidth in [320.0, 390.0, 800.0]) {
      tester.view.physicalSize = Size(screenWidth, 844);
      await tester.pumpWidget(
        MaterialApp(theme: buildHayoooTheme(), home: const SplashScreen()),
      );
      await tester.pump();
      final loadingFrame = tester.getSize(frame);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildHayoooTheme(),
          home: RevealScreen(
            playerName: 'Ayu',
            role: Role.mortal,
            onNext: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final revealFrame = tester.getSize(frame);
      expect(revealFrame.width, loadingFrame.width);
      expect(revealFrame.height, closeTo(loadingFrame.height, 0.01));
    }
  });

  testWidgets('a long reveal name wraps inside the frame at 200% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 580);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    const name = 'Ayu Wulandari Panjang';
    var advanced = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildHayoooTheme(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 580),
            textScaler: TextScaler.linear(2),
          ),
          child: RevealScreen(
            playerName: name,
            role: Role.jester,
            wasPulledByReaper: true,
            onNext: () => advanced = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final card = tester.getRect(find.byType(HayoooOrnamentFrame));
    final playerName = tester.getRect(find.text(name));
    expect(playerName.left, greaterThan(card.left));
    expect(playerName.right, lessThan(card.right));
    expect(playerName.height, greaterThan(64));
    final explanation = find.text(AppStrings.revealPulledJesterBody);
    expect(explanation, findsOneWidget);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(explanation).bottom,
      lessThan(tester.getTopLeft(find.text(AppStrings.next)).dy),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(AppStrings.next));
    expect(advanced, isTrue);
  });
}
