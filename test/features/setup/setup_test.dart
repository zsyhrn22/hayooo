import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/setup/application/setup_controller.dart';
import 'package:hayooo/features/setup/application/setup_state.dart';
import 'package:hayooo/features/setup/presentation/category_screen.dart';
import 'package:hayooo/features/setup/presentation/players_screen.dart';
import 'package:hayooo/features/setup/presentation/roles_screen.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {Size size = const Size(390, 844)}) {
  return MaterialApp(
    theme: buildHayoooTheme(),
    home: MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: true),
      child: child,
    ),
  );
}

List<Player> _players(int count) => <Player>[
  for (var i = 0; i < count; i++)
    Player(id: 'p$i', name: 'Pemain ${i + 1}', seat: i),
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

void main() {
  test('Roster can be edited below three players and recovers its preset', () {
    final controller = SetupController(
      initialState: SetupState.fromPlayers(_players(3)),
    );
    expect(controller.addPlayer('  '), AppStrings.playerNameEmptyError);
    expect(
      controller.addPlayer('pemain 1'),
      AppStrings.playerNameDuplicateError,
    );
    controller.removePlayer('p0');
    expect(controller.state.players, hasLength(2));
    expect(controller.state.canProceedFromPlayers, isFalse);

    expect(controller.addPlayer('Sari'), isNull);
    expect(controller.state.players, hasLength(3));
    expect(controller.state.isRoleConfigValid, isTrue);

    controller.reorderPlayer(0, 2);
    expect(controller.state.players[2].id, 'p1');
    expect(controller.state.players[2].seat, 2);
  });

  test('SetupController reconciles locked categories into P12 fallback', () {
    final controller =
        SetupController(
          initialState: SetupState.fromPlayers(
            _players(5),
            categoryMode: CategoryMode.manual,
            selectedCategoryIds: const <String>{'hiburan-digital'},
          ),
        )..reconcileCategoriesForEntitlement(
          categories: _categories,
          isPremiumActive: false,
        );
    expect(controller.state.premiumFallbackTriggered, isTrue);
    expect(controller.state.categoryMode, CategoryMode.random);
    expect(controller.state.selectedCategoryIds, isEmpty);
  });

  testWidgets(
    'PlayersScreen allows removal and explains the minimum before continuing',
    (tester) async {
      final controller = SetupController(
        initialState: SetupState.fromPlayers(_players(3)),
      );
      await tester.pumpWidget(
        _wrap(
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => PlayersScreen(
              players: controller.state.players,
              onAddPlayer: controller.addPlayer,
              onRenamePlayer: controller.renamePlayer,
              onRemovePlayer: controller.removePlayer,
              onReorderPlayer: controller.reorderPlayer,
              onBack: () {},
              onNext: () {},
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.setupPlayersMinHelper), findsNothing);
      final inputRect = tester.getRect(find.byType(TextField));
      final addRect = tester.getRect(
        find.bySemanticsLabel(AppStrings.addPlayerSemantics),
      );
      expect(addRect.top, inputRect.top);
      expect(addRect.height, inputRect.height);
      await tester.tap(
        find.byTooltip('${AppStrings.removePlayerSemantics} Pemain 1'),
      );
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.setupPlayersMinHelper), findsOneWidget);
      final nextButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text(AppStrings.next),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(nextButton.onPressed, isNull);
    },
  );

  testWidgets('RolesScreen P10 shows exact mortal error copy', (tester) async {
    final controller = SetupController(
      initialState: SetupState.fromPlayers(
        _players(6),
        config: const RoleConfig(
          total: 6,
          vampire: 2,
          phantom: 1,
          jester: 1,
          reaper: 1,
        ),
      ),
    );

    await tester.pumpWidget(
      _wrap(
        RolesScreen(
          state: controller.state,
          canIncrement: controller.canIncrementRole,
          onAdjustRole: ({vampire, phantom, jester, reaper}) {},
          onApplyPreset: ({reaperAtSix}) {},
          onBack: () {},
          onNext: () {},
        ),
      ),
    );

    expect(find.textContaining('Mortal harus lebih banyak'), findsNothing);
    expect(find.text(AppStrings.campInfiltrator), findsNothing);
    expect(find.text(AppStrings.campNeutral), findsNothing);
    expect(find.text(AppStrings.campGood), findsNothing);
    await tester.tap(find.text(AppStrings.next));
    await tester.pumpAndSettle();
    expect(
      find.text(
        AppStrings.mortalRemainingError(minRequired: 3, limitedByVampire: true),
      ),
      findsOneWidget,
    );
    // Uses steppers only, zero Switch widgets.
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('CategoryScreen shows P12 banner and locks premium tile', (
    tester,
  ) async {
    var paywallOpened = false;
    final state = SetupState.fromPlayers(
      _players(5),
      premiumFallbackTriggered: true,
    );
    await tester.pumpWidget(
      _wrap(
        CategoryScreen(
          state: state,
          categories: _categories,
          isPremiumActive: false,
          onSelectRandom: () {},
          onSelectAllOpen: () {},
          onToggleCategory: (_) {},
          onLockedCategoryTap: () => paywallOpened = true,
          onTimerChanged: (_) {},
          onBack: () {},
          onStartRound: () {},
        ),
      ),
    );

    final semantics = tester.ensureSemantics();
    expect(find.text(AppStrings.categoryFallbackBanner), findsOneWidget);
    await tester.ensureVisible(find.text('Hiburan & Digital'));
    await tester.pumpAndSettle();
    const label = 'Hiburan & Digital, ${AppStrings.categoryLockedSemantics}';
    final tile = find.bySemanticsLabel(label);
    expect(
      tester.getSemantics(tile),
      matchesSemantics(
        label: label,
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(tile);
    expect(paywallOpened, isTrue);
    semantics.dispose();
  });
}
