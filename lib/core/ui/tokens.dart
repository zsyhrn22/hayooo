import 'package:material_ui/material_ui.dart';

/// Canonical color tokens for Hayooo (`DESIGN.md` / `DESIGN_HANDOFF.md` v4.1).
@immutable
class HayoooColors extends ThemeExtension<HayoooColors> {
  const new({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceOverlay,
    required this.surfaceDisabled,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.cardCover,
    required this.cardFace,
    required this.cardFaceSlot,
    required this.onCardFace,
    required this.onCardFaceMuted,
    required this.rose,
    required this.amber,
    required this.onAmber,
    required this.outline,
    required this.divider,
    required this.sheetTopRim,
    required this.scrim,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.roleMortal,
    required this.roleVampire,
    required this.rolePhantom,
    required this.roleJester,
    required this.roleReaper,
  });

  static const HayoooColors dark = HayoooColors(
    background: Color(0xFF0A0A0A),
    surface: Color(0xFF181418),
    surfaceRaised: Color(0xFF25191F),
    surfaceOverlay: Color(0xFF31222C),
    surfaceDisabled: Color(0xFF141013),
    onSurface: Color(0xFFF6F1E7),
    onSurfaceMuted: Color(0xFFBFB0B8),
    primary: Color(0xFFA94765),
    primaryPressed: Color(0xFF89324F),
    onPrimary: Color(0xFFFFF9EE),
    cardCover: Color(0xFF762D44),
    cardFace: Color(0xFFF6F1E7),
    cardFaceSlot: Color(0xFFEDE5D6),
    onCardFace: Color(0xFF0A0A0A),
    onCardFaceMuted: Color(0xFF5C4B53),
    rose: Color(0xFFCA738B),
    amber: Color(0xFFE9B949),
    onAmber: Color(0xFF0A0A0A),
    outline: Color(0xFF9B818E),
    divider: Color(0xFF3D3037),
    sheetTopRim: Color(0xFF5C4954),
    scrim: Color(0xB3000000),
    errorContainer: Color(0xFF552535),
    onErrorContainer: Color(0xFFFFB3BE),
    successContainer: Color(0xFF293E37),
    onSuccessContainer: Color(0xFFA8D7BC),
    warningContainer: Color(0xFF4F3D26),
    onWarningContainer: Color(0xFFF7D889),
    infoContainer: Color(0xFF2C1F2D),
    onInfoContainer: Color(0xFFE4D5EA),
    roleMortal: Color(0xFFF6F1E7),
    roleVampire: Color(0xFFCA738B),
    rolePhantom: Color(0xFFC8BCE9),
    roleJester: Color(0xFFE9B949),
    roleReaper: Color(0xFFA7CDD7),
  );

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceOverlay;
  final Color surfaceDisabled;
  final Color onSurface;
  final Color onSurfaceMuted;
  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color cardCover;
  final Color cardFace;
  final Color cardFaceSlot;
  final Color onCardFace;
  final Color onCardFaceMuted;
  final Color rose;
  final Color amber;
  final Color onAmber;
  final Color outline;
  final Color divider;
  final Color sheetTopRim;
  final Color scrim;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color roleMortal;
  final Color roleVampire;
  final Color rolePhantom;
  final Color roleJester;
  final Color roleReaper;

  @override
  HayoooColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceOverlay,
    Color? surfaceDisabled,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? cardCover,
    Color? cardFace,
    Color? cardFaceSlot,
    Color? onCardFace,
    Color? onCardFaceMuted,
    Color? rose,
    Color? amber,
    Color? onAmber,
    Color? outline,
    Color? divider,
    Color? sheetTopRim,
    Color? scrim,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? roleMortal,
    Color? roleVampire,
    Color? rolePhantom,
    Color? roleJester,
    Color? roleReaper,
  }) {
    return HayoooColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceOverlay: surfaceOverlay ?? this.surfaceOverlay,
      surfaceDisabled: surfaceDisabled ?? this.surfaceDisabled,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      cardCover: cardCover ?? this.cardCover,
      cardFace: cardFace ?? this.cardFace,
      cardFaceSlot: cardFaceSlot ?? this.cardFaceSlot,
      onCardFace: onCardFace ?? this.onCardFace,
      onCardFaceMuted: onCardFaceMuted ?? this.onCardFaceMuted,
      rose: rose ?? this.rose,
      amber: amber ?? this.amber,
      onAmber: onAmber ?? this.onAmber,
      outline: outline ?? this.outline,
      divider: divider ?? this.divider,
      sheetTopRim: sheetTopRim ?? this.sheetTopRim,
      scrim: scrim ?? this.scrim,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      roleMortal: roleMortal ?? this.roleMortal,
      roleVampire: roleVampire ?? this.roleVampire,
      rolePhantom: rolePhantom ?? this.rolePhantom,
      roleJester: roleJester ?? this.roleJester,
      roleReaper: roleReaper ?? this.roleReaper,
    );
  }

  @override
  HayoooColors lerp(ThemeExtension<HayoooColors>? other, double t) {
    if (other is! HayoooColors) {
      return this;
    }
    return HayoooColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceOverlay: Color.lerp(surfaceOverlay, other.surfaceOverlay, t)!,
      surfaceDisabled: Color.lerp(surfaceDisabled, other.surfaceDisabled, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceMuted: Color.lerp(onSurfaceMuted, other.onSurfaceMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      cardCover: Color.lerp(cardCover, other.cardCover, t)!,
      cardFace: Color.lerp(cardFace, other.cardFace, t)!,
      cardFaceSlot: Color.lerp(cardFaceSlot, other.cardFaceSlot, t)!,
      onCardFace: Color.lerp(onCardFace, other.onCardFace, t)!,
      onCardFaceMuted: Color.lerp(onCardFaceMuted, other.onCardFaceMuted, t)!,
      rose: Color.lerp(rose, other.rose, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      onAmber: Color.lerp(onAmber, other.onAmber, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      sheetTopRim: Color.lerp(sheetTopRim, other.sheetTopRim, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer: Color.lerp(
        onErrorContainer,
        other.onErrorContainer,
        t,
      )!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      roleMortal: Color.lerp(roleMortal, other.roleMortal, t)!,
      roleVampire: Color.lerp(roleVampire, other.roleVampire, t)!,
      rolePhantom: Color.lerp(rolePhantom, other.rolePhantom, t)!,
      roleJester: Color.lerp(roleJester, other.roleJester, t)!,
      roleReaper: Color.lerp(roleReaper, other.roleReaper, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HayoooColors &&
        other.background == background &&
        other.surface == surface &&
        other.surfaceRaised == surfaceRaised &&
        other.surfaceOverlay == surfaceOverlay &&
        other.surfaceDisabled == surfaceDisabled &&
        other.onSurface == onSurface &&
        other.onSurfaceMuted == onSurfaceMuted &&
        other.primary == primary &&
        other.primaryPressed == primaryPressed &&
        other.onPrimary == onPrimary &&
        other.cardCover == cardCover &&
        other.cardFace == cardFace &&
        other.cardFaceSlot == cardFaceSlot &&
        other.onCardFace == onCardFace &&
        other.onCardFaceMuted == onCardFaceMuted &&
        other.rose == rose &&
        other.amber == amber &&
        other.onAmber == onAmber &&
        other.outline == outline &&
        other.divider == divider &&
        other.sheetTopRim == sheetTopRim &&
        other.scrim == scrim &&
        other.errorContainer == errorContainer &&
        other.onErrorContainer == onErrorContainer &&
        other.successContainer == successContainer &&
        other.onSuccessContainer == onSuccessContainer &&
        other.warningContainer == warningContainer &&
        other.onWarningContainer == onWarningContainer &&
        other.infoContainer == infoContainer &&
        other.onInfoContainer == onInfoContainer &&
        other.roleMortal == roleMortal &&
        other.roleVampire == roleVampire &&
        other.rolePhantom == rolePhantom &&
        other.roleJester == roleJester &&
        other.roleReaper == roleReaper;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    background,
    surface,
    surfaceRaised,
    surfaceOverlay,
    surfaceDisabled,
    onSurface,
    onSurfaceMuted,
    primary,
    primaryPressed,
    onPrimary,
    cardCover,
    cardFace,
    cardFaceSlot,
    onCardFace,
    onCardFaceMuted,
    rose,
    amber,
    onAmber,
    outline,
    divider,
    sheetTopRim,
    scrim,
    errorContainer,
    onErrorContainer,
    successContainer,
    onSuccessContainer,
    warningContainer,
    onWarningContainer,
    infoContainer,
    onInfoContainer,
    roleMortal,
    roleVampire,
    rolePhantom,
    roleJester,
    roleReaper,
  ]);
}

/// Spacing and responsive layout constants.
abstract final class HayoooSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 40;
  static const double bottomBarInset = 16;
  static const double topBarGap = xs;

  static const double minTouchTarget = 48;
  static const double primaryButtonHeight = 56;
  static const double outlinedButtonHeight = 48;
  static const double inputMinHeight = 56;
  static const double maxContentWidth = 480;
  static const double gridGutter = 12;

  static const double compactBreakpoint = 360;
  static const double twoColumnMinWidth = 340;
  static const double tabletBreakpoint = 600;
  static const double largeTextScale = 1.25;
  static const double compactTextScale = 1.3;

  static double horizontalMargin(double screenWidth) {
    if (screenWidth < compactBreakpoint) {
      return md;
    }
    if (screenWidth < tabletBreakpoint) {
      return xl;
    }
    return xxl;
  }
}

/// Corner radius scale.
abstract final class HayoooRadius {
  static const double none = 0;
  static const double xs = 4;
  static const double compact = 8;
  static const double control = 12;
  static const double panel = 16;
  static const double card = 20;
  static const double sheet = 24;
  static const double full = 9999;
}

/// Motion durations and curves.
abstract final class HayoooMotion {
  static const Duration quick = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration reveal = Duration(milliseconds: 280);
  static const Duration reduced = Duration.zero;

  static const Curve standardCurve = Cubic(0.2, 0, 0, 1);
  static const Curve decelerateCurve = Cubic(0.05, 0.7, 0.1, 1);

  static Duration resolve(BuildContext context, Duration normal) {
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      return reduced;
    }
    return normal;
  }
}

/// Typography roles with explicit variable font axes (`wght`, `opsz`, `wdth`).
abstract final class HayoooTypography {
  static const String displayFontFamily = 'BricolageGrotesque';
  static const String bodyFontFamily = 'DMSans';

  static FontWeight _fontWeight(double weight) {
    if (weight >= 800) return FontWeight.w800;
    if (weight >= 700) return FontWeight.w700;
    if (weight >= 600) return FontWeight.w600;
    if (weight >= 500) return FontWeight.w500;
    return FontWeight.w400;
  }

  static TextStyle _displayStyle({
    required double fontSize,
    required double lineHeight,
    required double weight,
    required double opticalSize,
    required double letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: displayFontFamily,
      fontSize: fontSize,
      fontWeight: _fontWeight(weight),
      height: lineHeight / fontSize,
      letterSpacing: letterSpacing,
      color: color,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight),
        FontVariation('opsz', opticalSize),
        const FontVariation('wdth', 100),
      ],
      fontFeatures: const <FontFeature>[
        FontFeature.enable('liga'),
        FontFeature.enable('kern'),
      ],
    );
  }

  static TextStyle _bodyStyle({
    required double fontSize,
    required double lineHeight,
    required double weight,
    required double opticalSize,
    required double letterSpacing,
    bool tabularFigures = false,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: fontSize,
      fontWeight: _fontWeight(weight),
      height: lineHeight / fontSize,
      letterSpacing: letterSpacing,
      color: color,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight),
        FontVariation('opsz', opticalSize),
      ],
      fontFeatures: <FontFeature>[
        if (tabularFigures) const FontFeature.tabularFigures(),
        const FontFeature.enable('kern'),
      ],
    );
  }

  static final TextStyle wordmark = _displayStyle(
    fontSize: 52,
    lineHeight: 54,
    weight: 800,
    opticalSize: 96,
    letterSpacing: -1.56,
  );

  static final TextStyle secretWord = _displayStyle(
    fontSize: 48,
    lineHeight: 52,
    weight: 800,
    opticalSize: 48,
    letterSpacing: -1.20,
  );

  static final TextStyle reveal = _displayStyle(
    fontSize: 32,
    lineHeight: 38,
    weight: 800,
    opticalSize: 32,
    letterSpacing: -0.80,
  );

  static final TextStyle headline = _displayStyle(
    fontSize: 26,
    lineHeight: 32,
    weight: 700,
    opticalSize: 26,
    letterSpacing: -0.52,
  );

  static final TextStyle timer = _bodyStyle(
    fontSize: 34,
    lineHeight: 40,
    weight: 700,
    opticalSize: 34,
    letterSpacing: 0,
    tabularFigures: true,
  );

  static final TextStyle title = _bodyStyle(
    fontSize: 18,
    lineHeight: 24,
    weight: 700,
    opticalSize: 18,
    letterSpacing: -0.18,
  );

  static final TextStyle body = _bodyStyle(
    fontSize: 15,
    lineHeight: 22,
    weight: 400,
    opticalSize: 15,
    letterSpacing: 0,
  );

  static final TextStyle bodyStrong = _bodyStyle(
    fontSize: 15,
    lineHeight: 22,
    weight: 600,
    opticalSize: 15,
    letterSpacing: 0,
  );

  static final TextStyle button = _bodyStyle(
    fontSize: 15.5,
    lineHeight: 20,
    weight: 700,
    opticalSize: 15.5,
    letterSpacing: 0,
  );

  static final TextStyle label = _bodyStyle(
    fontSize: 13.5,
    lineHeight: 18,
    weight: 600,
    opticalSize: 13.5,
    letterSpacing: 0.135,
  );

  static final TextStyle caption = _bodyStyle(
    fontSize: 12,
    lineHeight: 16,
    weight: 500,
    opticalSize: 12,
    letterSpacing: 0.12,
    tabularFigures: true,
  );

  /// Steps secret-word display size (`48 -> 44 -> 36 -> 30 -> 24 sp`) so whole
  /// words stay intact on narrow screens and large text scales without
  /// mid-word breaking or ellipsis truncation.
  static TextStyle secretWordStyle(
    String word, {
    Color? color,
    double? maxWidth,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final trimmed = word.trim();
    final length = trimmed.length;
    const steps = <(double, double)>[
      (48, 52),
      (44, 48),
      (36, 42),
      (30, 36),
      (24, 30),
    ];

    final minIndex = length <= 10 ? 0 : (length <= 16 ? 1 : 2);
    TextStyle styleAt(int idx) {
      final (size, lh) = steps[idx];
      return _displayStyle(
        fontSize: size,
        lineHeight: lh,
        weight: 800,
        opticalSize: size,
        letterSpacing: -0.025 * size,
        color: color,
      );
    }

    if (maxWidth == null || maxWidth <= 0 || trimmed.isEmpty) {
      return styleAt(minIndex);
    }

    final tokens = trimmed.split(RegExp(r'\s+'));
    var longestToken = tokens.first;
    for (final token in tokens) {
      if (token.length > longestToken.length) {
        longestToken = token;
      }
    }

    for (var i = minIndex; i < steps.length; i++) {
      final candidate = styleAt(i);
      final painter = TextPainter(
        text: TextSpan(text: longestToken, style: candidate),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final fits = painter.width <= maxWidth;
      painter.dispose();
      if (fits) {
        return candidate;
      }
    }
    return styleAt(steps.length - 1);
  }
}

/// Instance accessor for Hayooo text styles bound to the active color theme.
@immutable
class HayoooTextStyles {
  const new(this._colors);

  final HayoooColors _colors;

  TextStyle get wordmark =>
      HayoooTypography.wordmark.copyWith(color: _colors.onSurface);

  TextStyle get secretWord =>
      HayoooTypography.secretWord.copyWith(color: _colors.onCardFace);

  TextStyle get reveal =>
      HayoooTypography.reveal.copyWith(color: _colors.onSurface);

  TextStyle get headline =>
      HayoooTypography.headline.copyWith(color: _colors.onSurface);

  TextStyle get timer =>
      HayoooTypography.timer.copyWith(color: _colors.onSurface);

  TextStyle get title =>
      HayoooTypography.title.copyWith(color: _colors.onSurface);

  TextStyle get body =>
      HayoooTypography.body.copyWith(color: _colors.onSurface);

  TextStyle get bodyStrong =>
      HayoooTypography.bodyStrong.copyWith(color: _colors.onSurface);

  TextStyle get button =>
      HayoooTypography.button.copyWith(color: _colors.onPrimary);

  TextStyle get label =>
      HayoooTypography.label.copyWith(color: _colors.onSurface);

  TextStyle get caption =>
      HayoooTypography.caption.copyWith(color: _colors.onSurfaceMuted);

  TextStyle secretWordStyle(
    String word, {
    Color? color,
    double? maxWidth,
    TextScaler textScaler = TextScaler.noScaling,
  }) => HayoooTypography.secretWordStyle(
    word,
    color: color ?? _colors.onCardFace,
    maxWidth: maxWidth,
    textScaler: textScaler,
  );
}

/// Preserves kerning when enabling tabular numerals (`tnum`).
extension HayoooTabularTextX on TextStyle {
  TextStyle get tabular => copyWith(
    fontFeatures: const <FontFeature>[
      FontFeature.tabularFigures(),
      FontFeature.enable('kern'),
    ],
  );
}

/// Convenience accessors on [BuildContext] for Hayooo design tokens.
extension HayoooThemeX on BuildContext {
  HayoooColors get hayoooColors =>
      Theme.of(this).extension<HayoooColors>() ?? HayoooColors.dark;

  HayoooTextStyles get hayoooText => HayoooTextStyles(hayoooColors);
}
