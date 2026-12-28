import 'package:flutter/services.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the canonical dark Material 3 [ThemeData] for Hayooo.
ThemeData buildHayoooTheme() {
  const colors = HayoooColors.dark;

  final colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    secondary: colors.rose,
    onSecondary: colors.onCardFace,
    tertiary: colors.amber,
    onTertiary: colors.onAmber,
    error: colors.onErrorContainer,
    onError: colors.errorContainer,
    errorContainer: colors.errorContainer,
    onErrorContainer: colors.onErrorContainer,
    surface: colors.background,
    onSurface: colors.onSurface,
    surfaceContainerLowest: colors.background,
    surfaceContainerLow: colors.surface,
    surfaceContainer: colors.surfaceRaised,
    surfaceContainerHigh: colors.surfaceOverlay,
    surfaceContainerHighest: colors.surfaceOverlay,
    onSurfaceVariant: colors.onSurfaceMuted,
    outline: colors.outline,
    outlineVariant: colors.divider,
    scrim: colors.scrim,
  );

  final textTheme = TextTheme(
    displayLarge: HayoooTypography.wordmark.copyWith(color: colors.onSurface),
    displayMedium: HayoooTypography.secretWord.copyWith(
      color: colors.onSurface,
    ),
    displaySmall: HayoooTypography.reveal.copyWith(color: colors.onSurface),
    headlineMedium: HayoooTypography.headline.copyWith(color: colors.onSurface),
    titleLarge: HayoooTypography.title.copyWith(color: colors.onSurface),
    titleMedium: HayoooTypography.title.copyWith(color: colors.onSurface),
    bodyLarge: HayoooTypography.body.copyWith(color: colors.onSurface),
    bodyMedium: HayoooTypography.body.copyWith(color: colors.onSurface),
    labelLarge: HayoooTypography.button.copyWith(color: colors.onPrimary),
    labelMedium: HayoooTypography.label.copyWith(color: colors.onSurface),
    bodySmall: HayoooTypography.caption.copyWith(color: colors.onSurfaceMuted),
    labelSmall: HayoooTypography.caption.copyWith(color: colors.onSurfaceMuted),
  );

  const inputRadius = BorderRadius.all(Radius.circular(HayoooRadius.control));

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.background,
    focusColor: colors.amber,
    dividerColor: colors.divider,
    textTheme: textTheme,
    fontFamily: HayoooTypography.bodyFontFamily,
    extensions: const <ThemeExtension<dynamic>>[colors],
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: HayoooTypography.title.copyWith(color: colors.onSurface),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colors.divider,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: HayoooSpacing.md,
        vertical: HayoooSpacing.md,
      ),
      labelStyle: HayoooTypography.label.copyWith(color: colors.onSurfaceMuted),
      floatingLabelStyle: HayoooTypography.label.copyWith(color: colors.amber),
      hintStyle: HayoooTypography.body.copyWith(color: colors.onSurfaceMuted),
      helperStyle: HayoooTypography.caption.copyWith(
        color: colors.onSurfaceMuted,
      ),
      errorStyle: HayoooTypography.caption.copyWith(
        color: colors.onErrorContainer,
      ),
      border: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: colors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: colors.outline),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: colors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: colors.amber, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: colors.onErrorContainer, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: colors.onErrorContainer, width: 2),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceOverlay,
      modalBackgroundColor: colors.surfaceOverlay,
      modalBarrierColor: colors.scrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(HayoooRadius.sheet),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: colors.surfaceOverlay,
      contentTextStyle: HayoooTypography.body.copyWith(color: colors.onSurface),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.control),
        ),
        side: BorderSide(color: colors.outline),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surfaceOverlay,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      textStyle: HayoooTypography.body.copyWith(color: colors.onSurface),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.control),
        ),
        side: BorderSide(color: colors.divider),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(double.infinity, HayoooSpacing.primaryButtonHeight),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(
            horizontal: HayoooSpacing.lg,
            vertical: HayoooSpacing.md,
          ),
        ),
        shape: WidgetStateProperty.resolveWith<OutlinedBorder>((states) {
          final focused = states.contains(WidgetState.focused);
          return RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(
              Radius.circular(HayoooRadius.control),
            ),
            side: focused
                ? BorderSide(color: colors.amber, width: 2)
                : BorderSide.none,
          );
        }),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.surfaceDisabled;
          }
          if (states.contains(WidgetState.pressed)) {
            return colors.primaryPressed;
          }
          return colors.primary;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.onSurfaceMuted;
          }
          return colors.onPrimary;
        }),
        overlayColor: WidgetStatePropertyAll<Color>(
          colors.primaryPressed.withValues(alpha: 0.35),
        ),
        elevation: const WidgetStatePropertyAll<double>(0),
        textStyle: WidgetStatePropertyAll<TextStyle>(HayoooTypography.button),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(double.infinity, HayoooSpacing.outlinedButtonHeight),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(
            horizontal: HayoooSpacing.md,
            vertical: HayoooSpacing.sm,
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.surfaceDisabled;
          }
          if (states.contains(WidgetState.pressed)) {
            return colors.surfaceRaised;
          }
          return Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.onSurfaceMuted;
          }
          return colors.onSurface;
        }),
        side: WidgetStateProperty.resolveWith<BorderSide>((states) {
          if (states.contains(WidgetState.focused)) {
            return BorderSide(color: colors.amber, width: 2);
          }
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(color: colors.divider);
          }
          return BorderSide(color: colors.outline);
        }),
        shape: const WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(HayoooRadius.control),
            ),
          ),
        ),
        textStyle: WidgetStatePropertyAll<TextStyle>(HayoooTypography.button),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(HayoooSpacing.minTouchTarget, HayoooSpacing.minTouchTarget),
        ),
        padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(
            horizontal: HayoooSpacing.md,
            vertical: HayoooSpacing.sm,
          ),
        ),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.onSurfaceMuted;
          }
          return colors.onSurface;
        }),
        shape: WidgetStateProperty.resolveWith<OutlinedBorder>((states) {
          final focused = states.contains(WidgetState.focused);
          return RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(
              Radius.circular(HayoooRadius.control),
            ),
            side: focused
                ? BorderSide(color: colors.amber, width: 2)
                : BorderSide.none,
          );
        }),
        textStyle: WidgetStatePropertyAll<TextStyle>(HayoooTypography.button),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll<Size>(
          Size(HayoooSpacing.minTouchTarget, HayoooSpacing.minTouchTarget),
        ),
        shape: WidgetStateProperty.resolveWith<OutlinedBorder>((states) {
          final focused = states.contains(WidgetState.focused);
          return RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(
              Radius.circular(HayoooRadius.control),
            ),
            side: focused
                ? BorderSide(color: colors.amber, width: 2)
                : BorderSide.none,
          );
        }),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: _HayoooPageTransitionsBuilder(),
        TargetPlatform.iOS: _HayoooPageTransitionsBuilder(),
        TargetPlatform.linux: _HayoooPageTransitionsBuilder(),
        TargetPlatform.macOS: _HayoooPageTransitionsBuilder(),
        TargetPlatform.windows: _HayoooPageTransitionsBuilder(),
      },
    ),
  );
}

/// Smooth 220ms fade + subtle vertical slide transition respecting reduced
/// motion preferences.
class _HayoooPageTransitionsBuilder extends PageTransitionsBuilder {
  const new();

  @override
  Duration get transitionDuration => HayoooMotion.standard;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      return child;
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: HayoooMotion.standardCurve,
      reverseCurve: HayoooMotion.standardCurve.flipped,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
