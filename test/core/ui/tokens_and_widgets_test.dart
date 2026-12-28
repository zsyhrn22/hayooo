import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/privacy_curtain.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {Size surfaceSize = const Size(390, 844)}) {
  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: MaterialApp(theme: buildHayoooTheme(), home: child),
  );
}

void main() {
  group('HayoooColors & buildHayoooTheme', () {
    test('uses canonical DESIGN.md hex tokens', () {
      const colors = HayoooColors.dark;
      expect(colors.background, const Color(0xFF0A0A0A));
      expect(colors.surface, const Color(0xFF181418));
      expect(colors.surfaceRaised, const Color(0xFF25191F));
      expect(colors.surfaceOverlay, const Color(0xFF31222C));
      expect(colors.surfaceDisabled, const Color(0xFF141013));
      expect(colors.onSurface, const Color(0xFFF6F1E7));
      expect(colors.onSurfaceMuted, const Color(0xFFBFB0B8));
      expect(colors.primary, const Color(0xFFA94765));
      expect(colors.primaryPressed, const Color(0xFF89324F));
      expect(colors.onPrimary, const Color(0xFFFFF9EE));
      expect(colors.cardCover, const Color(0xFF762D44));
      expect(colors.cardFace, const Color(0xFFF6F1E7));
      expect(colors.cardFaceSlot, const Color(0xFFEDE5D6));
      expect(colors.onCardFace, const Color(0xFF0A0A0A));
      expect(colors.onCardFaceMuted, const Color(0xFF5C4B53));
      expect(colors.rose, const Color(0xFFCA738B));
      expect(colors.amber, const Color(0xFFE9B949));
      expect(colors.onAmber, const Color(0xFF0A0A0A));
      expect(colors.outline, const Color(0xFF9B818E));
      expect(colors.divider, const Color(0xFF3D3037));
      expect(colors.sheetTopRim, const Color(0xFF5C4954));
      expect(colors.scrim, const Color(0xB3000000));
      expect(colors.errorContainer, const Color(0xFF552535));
      expect(colors.onErrorContainer, const Color(0xFFFFB3BE));
      expect(colors.successContainer, const Color(0xFF293E37));
      expect(colors.onSuccessContainer, const Color(0xFFA8D7BC));
      expect(colors.warningContainer, const Color(0xFF4F3D26));
      expect(colors.onWarningContainer, const Color(0xFFF7D889));
      expect(colors.infoContainer, const Color(0xFF2C1F2D));
      expect(colors.onInfoContainer, const Color(0xFFE4D5EA));
      expect(colors.roleMortal, const Color(0xFFF6F1E7));
      expect(colors.roleVampire, const Color(0xFFCA738B));
      expect(colors.rolePhantom, const Color(0xFFC8BCE9));
      expect(colors.roleJester, const Color(0xFFE9B949));
      expect(colors.roleReaper, const Color(0xFFA7CDD7));
    });

    test(
      'surface luminance keeps disabled sunken below interactive surfaces',
      () {
        const colors = HayoooColors.dark;
        expect(
          colors.background.computeLuminance(),
          lessThan(colors.surfaceDisabled.computeLuminance()),
        );
        expect(
          colors.surfaceDisabled.computeLuminance(),
          lessThan(colors.surface.computeLuminance()),
        );
        expect(
          colors.surface.computeLuminance(),
          lessThan(colors.surfaceRaised.computeLuminance()),
        );
        expect(
          colors.surfaceRaised.computeLuminance(),
          lessThan(colors.surfaceOverlay.computeLuminance()),
        );
      },
    );

    test('buildHayoooTheme registers HayoooColors and dark M3 surface', () {
      final theme = buildHayoooTheme();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF0A0A0A));
      expect(theme.extension<HayoooColors>(), HayoooColors.dark);
    });

    test('HayoooRoleColor.fromSlug resolves all 5 roles', () {
      const colors = HayoooColors.dark;
      expect(HayoooRoleColor.fromSlug(colors, 'mortal'), colors.roleMortal);
      expect(HayoooRoleColor.fromSlug(colors, 'Vampire'), colors.roleVampire);
      expect(HayoooRoleColor.fromSlug(colors, 'phantom'), colors.rolePhantom);
      expect(HayoooRoleColor.fromSlug(colors, 'jester'), colors.roleJester);
      expect(HayoooRoleColor.fromSlug(colors, 'reaper'), colors.roleReaper);
      expect(
        () => HayoooRoleColor.fromSlug(colors, 'unknown'),
        throwsArgumentError,
      );
    });
  });

  group('HayoooTypography', () {
    test('secretWordStyle steps 48 -> 44 -> 36 sp by word length', () {
      final shortWord = HayoooTypography.secretWordStyle('Kopi');
      final mediumWord = HayoooTypography.secretWordStyle('Martabak Manis');
      final longWord = HayoooTypography.secretWordStyle(
        'Perpustakaan Nasional',
      );

      expect(shortWord.fontSize, 48);
      expect(mediumWord.fontSize, 44);
      expect(longWord.fontSize, 36);

      for (final style in <TextStyle>[shortWord, mediumWord, longWord]) {
        expect(style.fontFamily, HayoooTypography.displayFontFamily);
        final axes = <String, double>{
          for (final v in style.fontVariations ?? const <FontVariation>[])
            v.axis: v.value,
        };
        expect(axes['wght'], 800);
        expect(axes['opsz'], style.fontSize);
        expect(axes['wdth'], 100);
      }
    });

    test('timer and caption include tabularFigures and explicit axes', () {
      expect(
        HayoooTypography.timer.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(
        HayoooTypography.caption.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      final timerAxes = <String, double>{
        for (final v
            in HayoooTypography.timer.fontVariations ?? const <FontVariation>[])
          v.axis: v.value,
      };
      expect(timerAxes['wght'], 700);
      expect(timerAxes['opsz'], 34);
    });
  });

  group('HayoooScaffold responsiveness', () {
    testWidgets('constrains content to maxWidth 480 dp on wide screens', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(720, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const bodyKey = Key('scaffold-body');
      await tester.pumpWidget(
        _wrap(
          const HayoooScaffold(body: SizedBox.expand(key: bodyKey)),
          surfaceSize: const Size(720, 900),
        ),
      );

      final bodySize = tester.getSize(find.byKey(bodyKey));
      // Outer 32 dp margins sit outside the centered 480 dp content column.
      expect(bodySize.width, 480);
      expect(HayoooSpacing.horizontalMargin(320), 16);
      expect(HayoooSpacing.horizontalMargin(390), 24);
      expect(HayoooSpacing.horizontalMargin(720), 32);
    });

    testWidgets('uses 16 dp horizontal margin on <360 dp screens', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      const bodyKey = Key('compact-body');
      await tester.pumpWidget(
        _wrap(
          const HayoooScaffold(body: SizedBox.expand(key: bodyKey)),
          surfaceSize: const Size(320, 640),
        ),
      );

      final bodySize = tester.getSize(find.byKey(bodyKey));
      expect(bodySize.width, 320 - 32);
    });
  });

  group('Touch targets & core widgets', () {
    testWidgets('top bar and buttons satisfy >=48x48 dp touch targets', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          HayoooScaffold(
            topBar: HayoooTopBar(
              title: 'Daftar pemain',
              stepLabel: '1 / 3',
              onBack: () {},
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  HayoooPrimaryButton(label: 'Lanjut', onPressed: () {}),
                  const SizedBox(height: 12),
                  HayoooOutlinedButton(
                    label: 'Batal',
                    danger: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 12),
                  HayoooGhostButton(label: 'Lewati', onPressed: () {}),
                  const SizedBox(height: 12),
                  HayoooStatusBanner(
                    tone: HayoooStatusTone.warn,
                    title: 'Peringatan',
                    body: 'Langganan berakhir.',
                    actionLabel: 'Pulihkan',
                    onAction: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final backSize = tester.getSize(find.byType(IconButton));
      expect(backSize.width, greaterThanOrEqualTo(48));
      expect(backSize.height, greaterThanOrEqualTo(48));

      final primarySize = tester.getSize(find.byType(ElevatedButton));
      expect(primarySize.height, greaterThanOrEqualTo(56));

      final outlinedSize = tester.getSize(find.byType(OutlinedButton));
      expect(outlinedSize.height, greaterThanOrEqualTo(48));

      final ghostSize = tester.getSize(find.byType(HayoooGhostButton));
      expect(ghostSize.height, greaterThanOrEqualTo(48));

      final bannerActionSize = tester.getSize(
        find.widgetWithText(TextButton, 'Pulihkan'),
      );
      expect(bannerActionSize.width, greaterThanOrEqualTo(48));
      expect(bannerActionSize.height, greaterThanOrEqualTo(48));

      expect(find.text('1 / 3'), findsOneWidget);
    });

    testWidgets('HayoooPrimaryButton locks width while loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Center(
            child: HayoooPrimaryButton(
              label: 'Pulihkan langganan',
              expanded: false,
              onPressed: () {},
            ),
          ),
        ),
      );
      final idleWidth = tester.getSize(find.byType(ElevatedButton)).width;

      await tester.pumpWidget(
        _wrap(
          const Center(
            child: HayoooPrimaryButton(
              label: 'Pulihkan langganan',
              expanded: false,
              isLoading: true,
              onPressed: null,
            ),
          ),
        ),
      );
      final loadingWidth = tester.getSize(find.byType(ElevatedButton)).width;

      expect(loadingWidth, idleWidth);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('HayoooTextField renders label and inline validation error', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const HayoooScaffold(
            body: HayoooTextField(
              label: AppStrings.playerNameLabel,
              hintText: AppStrings.playerNameHint,
              errorText: AppStrings.playerNameEmptyError,
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.playerNameLabel), findsOneWidget);
      expect(find.text(AppStrings.playerNameEmptyError), findsOneWidget);
      final fieldSize = tester.getSize(find.byType(TextField));
      expect(fieldSize.height, greaterThanOrEqualTo(56));
    });

    testWidgets('HayoooRoleBadge renders both SVG icon and text semantics', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _wrap(
            const HayoooScaffold(
              body: Column(
                children: <Widget>[
                  HayoooRoleBadge(
                    roleSlug: 'reaper',
                    label: AppStrings.roleReaper,
                  ),
                  HayoooRoleBadge(
                    roleSlug: 'phantom',
                    label: AppStrings.rolePhantom,
                    compact: true,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text(AppStrings.roleReaper), findsOneWidget);
        expect(find.text(AppStrings.rolePhantom), findsOneWidget);
        expect(find.byType(SvgPicture), findsNWidgets(2));
        expect(find.bySemanticsLabel(AppStrings.roleReaper), findsWidgets);
        expect(find.bySemanticsLabel(AppStrings.rolePhantom), findsWidgets);
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets('showHayoooSheet renders modal sheet content', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => HayoooScaffold(
              body: Center(
                child: HayoooPrimaryButton(
                  label: 'Buka sheet',
                  onPressed: () {
                    unawaited(
                      showHayoooSheet<void>(
                        context: context,
                        builder: (_) => const Text('Isi konfirmasi'),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka sheet'));
      await tester.pumpAndSettle();

      expect(find.byType(HayoooModalSheet), findsOneWidget);
      expect(find.text('Isi konfirmasi'), findsOneWidget);
    });
  });

  group('PrivacyCurtain (P06)', () {
    testWidgets('renders zero secret words or roles and invokes onContinue', (
      tester,
    ) async {
      var continued = false;
      const secretWordSentinel = 'SATE_PADANG_SECRET';
      const secretRoleSentinel = 'Vampire';

      await tester.pumpWidget(
        _wrap(
          PrivacyCurtain(
            playerName: 'Raka',
            onContinue: () => continued = true,
          ),
        ),
      );

      expect(find.text('Kartu Raka ditutup'), findsOneWidget);
      expect(find.text(AppStrings.privacyCurtainBody), findsOneWidget);
      expect(find.text('Lanjutkan buka kartu'), findsOneWidget);
      expect(find.byType(HayoooOrnamentFrame), findsOneWidget);
      expect(find.byType(SvgPicture), findsNWidgets(2));

      // Must never render secret word, role, or forbidden copy.
      expect(find.textContaining(secretWordSentinel), findsNothing);
      expect(find.textContaining(secretRoleSentinel), findsNothing);
      expect(find.textContaining(AppAssets.icEyeOff), findsNothing);

      await tester.tap(find.text('Lanjutkan buka kartu'));
      await tester.pump();
      expect(continued, isTrue);
    });
  });
}
