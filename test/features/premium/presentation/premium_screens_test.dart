import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/premium/presentation/premium_screen.dart';
import 'package:hayooo/features/premium/presentation/status_screen.dart';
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
  testWidgets('Premium offers price lookup when the store has no offer', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    var subscribed = false;
    var restored = false;

    await tester.pumpWidget(
      _wrap(
        PremiumScreen(
          onBack: () {},
          onSubscribe: () => subscribed = true,
          onRestore: () => restored = true,
        ),
      ),
    );

    expect(find.text(AppStrings.premiumPriceUnavailable), findsOneWidget);
    expect(find.textContaining('Semua peran gratis'), findsNothing);

    await tester.tap(find.text(AppStrings.premiumCheckPriceCta));
    await tester.tap(find.text(AppStrings.premiumRestoreCta));
    expect(subscribed, isTrue);
    expect(restored, isTrue);
  });

  testWidgets('Premium shows Google Play price for a live offer', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        PremiumScreen(
          localizedPrice: 'Rp19.000',
          onBack: () {},
          onSubscribe: () {},
          onRestore: () {},
        ),
      ),
    );

    expect(
      find.text(AppStrings.formatMonthlyPrice('Rp19.000')),
      findsOneWidget,
    );
    expect(find.text(AppStrings.premiumPriceUnavailable), findsNothing);
  });

  testWidgets('SubscriptionStatusScreen covers P14, P15, P16a, and P16b', (
    tester,
  ) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      _wrap(
        SubscriptionStatusScreen(
          mode: SubscriptionStatusMode.active,
          validUntilLabel: '30 Des 2026',
          onBack: () {},
          onRestore: () {},
          onRenew: () {},
          onManage: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.premiumStatusActiveTitle), findsOneWidget);
    expect(find.textContaining('30 Des 2026'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        SubscriptionStatusScreen(
          mode: SubscriptionStatusMode.expired,
          onBack: () {},
          onRestore: () {},
          onRenew: () {},
          onManage: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.premiumStatusExpiredTitle), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        SubscriptionStatusScreen(
          mode: SubscriptionStatusMode.restoring,
          onBack: () {},
          onRestore: () {},
          onRenew: () {},
          onManage: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.premiumRestoringLabel), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        SubscriptionStatusScreen(
          mode: SubscriptionStatusMode.offline,
          onBack: () {},
          onRestore: () {},
          onRenew: () {},
          onManage: () {},
        ),
      ),
    );
    expect(find.text(AppStrings.premiumOfflineError), findsOneWidget);
  });
}
