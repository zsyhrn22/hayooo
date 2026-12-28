import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/game/presentation/secret_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const wordCard = SecretCardContent(
    word: 'Lontong',
    roleLabel: AppStrings.roleReaper,
    roleIconAsset: AppAssets.roleReaper,
    note: 'Kalau gugur, tarik 1 pemain.',
  );

  Widget wrap(Widget widget) => MaterialApp(
    theme: buildHayoooTheme(),
    home: Scaffold(body: Center(child: widget)),
  );

  testWidgets('the sleeve follows the finger and hides the secret on release', (
    tester,
  ) async {
    final changes = <bool>[];
    var commits = 0;
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      wrap(
        SecretCardDeck(
          playerName: 'Ayu',
          isOpen: false,
          peekContent: wordCard,
          onRevealCommitted: () => commits++,
          onReadyChanged: changes.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final deck = find.byType(SecretCardDeck);
    expect(find.text('Ayu'), findsOneWidget);
    expect(find.text('Lontong'), findsNothing);
    expect(find.bySemanticsLabel(AppStrings.cardOpenSemantics), findsOneWidget);

    Future<TestGesture> lift() async {
      final bottom = tester.getBottomLeft(deck);
      final gesture = await tester.startGesture(
        bottom + const Offset(162, -60),
      );
      await gesture.moveBy(const Offset(0, -25));
      return gesture;
    }

    final short = await lift();
    await short.moveBy(const Offset(0, -80));
    await tester.pump();
    expect(find.text('Lontong'), findsOneWidget);
    expect(find.bySemanticsLabel('Lontong'), findsNothing);
    expect(changes, isEmpty);
    await short.up();
    await tester.pumpAndSettle();
    expect(find.text('Lontong'), findsNothing);

    final full = await lift();
    await full.moveBy(const Offset(0, -340));
    await tester.pump();
    expect(find.text('Lontong'), findsOneWidget);
    expect(find.text('Reaper'), findsOneWidget);
    expect(find.text(AppStrings.cardCloseSemantics), findsNothing);
    expect(changes, [true]);
    expect(commits, 1);

    await full.moveBy(const Offset(0, 85));
    await tester.pump();
    expect(changes, [true, false]);
    await full.up();
    await tester.pumpAndSettle();
    expect(find.text('Lontong'), findsNothing);

    final again = await lift();
    await again.moveBy(const Offset(0, -340));
    await tester.pump();
    expect(changes, [true, false, true]);
    expect(commits, 1);
    await again.up();
    await tester.pumpAndSettle();
    expect(changes, [true, false, true, false]);
    handle.dispose();
    expect(find.text('Lontong'), findsNothing);
  });

  testWidgets('screen reader users can reveal and cover Phantom by action', (
    tester,
  ) async {
    var commits = 0;
    await tester.pumpWidget(
      wrap(
        SecretCardDeck(
          playerName: 'Ayu',
          isOpen: false,
          peekContent: const SecretCardContent(
            isPhantom: true,
            roleLabel: AppStrings.rolePhantom,
            roleIconAsset: AppAssets.rolePhantom,
            note: AppStrings.cardPhantomHint,
          ),
          onRevealCommitted: () => commits++,
        ),
      ),
    );
    Semantics action(String label) => tester.widget<Semantics>(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == label,
      ),
    );

    action(AppStrings.cardOpenSemantics).properties.onTap!();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.rolePhantom), findsOneWidget);
    expect(find.text(AppStrings.cardPhantomEmpty), findsOneWidget);
    expect(commits, 1);
    action(AppStrings.cardCloseSemantics).properties.onTap!();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.rolePhantom), findsNothing);
  });
}
