import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Clean wrapper around [SvgPicture.asset] applying `BlendMode.srcIn` tinting.
class HayoooSvg extends StatelessWidget {
  const new(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.size,
    this.color,
    this.fit = BoxFit.contain,
    this.semanticsLabel,
    this.excludeFromSemantics,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final double? size;
  final Color? color;
  final BoxFit fit;
  final String? semanticsLabel;
  final bool? excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final resolvedExclude = excludeFromSemantics ?? (semanticsLabel == null);
    return SvgPicture.asset(
      assetPath,
      width: width ?? size,
      height: height ?? size,
      fit: fit,
      semanticsLabel: semanticsLabel,
      excludeFromSemantics: resolvedExclude,
      colorFilter: color != null
          ? ColorFilter.mode(color!, BlendMode.srcIn)
          : null,
    );
  }
}

/// Resolves role accent colors from canonical role slugs.
abstract final class HayoooRoleColor {
  static Color fromSlug(HayoooColors colors, String slug) {
    final normalized = slug.trim().toLowerCase();
    return switch (normalized) {
      'mortal' => colors.roleMortal,
      'vampire' => colors.roleVampire,
      'phantom' => colors.rolePhantom,
      'jester' => colors.roleJester,
      'reaper' => colors.roleReaper,
      _ => throw ArgumentError.value(slug, 'slug', 'Unknown role slug'),
    };
  }
}

/// Edge-to-edge dark scaffold with responsive margins (`16`/`24`/`32 dp`)
/// and a centered `maxWidth: 480 dp` content column.
class HayoooScaffold extends StatelessWidget {
  const new({
    required this.body,
    super.key,
    this.topBar,
    this.bottomBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.safeAreaTop = true,
    this.safeAreaBottom = true,
    this.applyHorizontalPadding = true,
  });

  final Widget? topBar;
  final Widget body;
  final Widget? bottomBar;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final bool safeAreaTop;
  final bool safeAreaBottom;
  final bool applyHorizontalPadding;

  static const SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalMargin = applyHorizontalPadding
        ? HayoooSpacing.horizontalMargin(screenWidth)
        : 0.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: backgroundColor ?? colors.background,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        body: SafeArea(
          top: safeAreaTop,
          bottom: safeAreaBottom,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: HayoooSpacing.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ?topBar,
                    Expanded(child: body),
                    if (bottomBar != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: HayoooSpacing.xs,
                          bottom: HayoooSpacing.bottomBarInset,
                        ),
                        child: bottomBar,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top navigation bar with `48×48 dp` back/close touch targets, centered title,
/// and optional right step text (e.g. `1 / 3`) or trailing widget.
class HayoooTopBar extends StatelessWidget {
  const new({
    super.key,
    this.title,
    this.onBack,
    this.onClose,
    this.stepLabel,
    this.trailing,
  });

  final String? title;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final String? stepLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    Widget? leadingWidget;
    if (onBack != null) {
      leadingWidget = _TopBarIconButton(
        assetPath: AppAssets.icArrowBack,
        tooltip: AppStrings.back,
        onPressed: onBack!,
      );
    } else if (onClose != null) {
      leadingWidget = _TopBarIconButton(
        assetPath: AppAssets.icClose,
        tooltip: AppStrings.close,
        onPressed: onClose!,
      );
    }

    Widget? trailingWidget;
    if (trailing != null) {
      trailingWidget = trailing;
    } else if (stepLabel != null) {
      trailingWidget = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: HayoooSpacing.minTouchTarget,
          minHeight: HayoooSpacing.minTouchTarget,
        ),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text(
            stepLabel!,
            style: text.label.tabular.copyWith(color: colors.onSurfaceMuted),
          ),
        ),
      );
    } else if (onBack != null && onClose != null) {
      trailingWidget = _TopBarIconButton(
        assetPath: AppAssets.icClose,
        tooltip: AppStrings.close,
        onPressed: onClose!,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.xs),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: HayoooSpacing.minTouchTarget,
        ),
        child: Row(
          children: <Widget>[
            SizedBox(width: HayoooSpacing.minTouchTarget, child: leadingWidget),
            const SizedBox(width: HayoooSpacing.xs),
            Expanded(
              child: title != null
                  ? Text(
                      title!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.title,
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(width: HayoooSpacing.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: HayoooSpacing.minTouchTarget,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: trailingWidget ?? const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBarIconButton extends StatelessWidget {
  const new({
    required this.assetPath,
    required this.tooltip,
    required this.onPressed,
  });

  final String assetPath;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints(
        minWidth: HayoooSpacing.minTouchTarget,
        minHeight: HayoooSpacing.minTouchTarget,
      ),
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
      icon: HayoooSvg(assetPath, size: 24, color: colors.onSurface),
    );
  }
}

/// Primary CTA button (`minHeight: 56 dp`, `radius: 12 dp`) with locked width
/// during loading and `#332A30` disabled surface.
class HayoooPrimaryButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.iconAsset,
    this.isLoading = false,
    this.loadingLabel,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? iconAsset;
  final bool isLoading;
  final String? loadingLabel;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final isDisabled = onPressed == null && !isLoading;

    final foregroundColor = isDisabled
        ? colors.onSurfaceMuted
        : colors.onPrimary;

    final style = ButtonStyle(
      minimumSize: WidgetStateProperty.all<Size>(
        Size(
          expanded ? double.infinity : HayoooSpacing.minTouchTarget,
          HayoooSpacing.primaryButtonHeight,
        ),
      ),
      padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
        const EdgeInsets.symmetric(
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
        if (isLoading) {
          return colors.primary;
        }
        if (states.contains(WidgetState.disabled)) {
          return colors.surfaceDisabled;
        }
        if (states.contains(WidgetState.pressed)) {
          return colors.primaryPressed;
        }
        return colors.primary;
      }),
      foregroundColor: WidgetStateProperty.all<Color>(foregroundColor),
      overlayColor: WidgetStateProperty.all<Color>(
        colors.primaryPressed.withValues(alpha: 0.35),
      ),
      elevation: WidgetStateProperty.all<double>(0),
      textStyle: WidgetStateProperty.all<TextStyle>(HayoooTypography.button),
    );

    final idleContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (iconAsset != null) ...<Widget>[
          HayoooSvg(iconAsset!, size: 20, color: foregroundColor),
          const SizedBox(width: HayoooSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: HayoooTypography.button.copyWith(color: foregroundColor),
          ),
        ),
      ],
    );

    final loadingContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: colors.onPrimary,
          ),
        ),
        if (loadingLabel != null) ...<Widget>[
          const SizedBox(width: HayoooSpacing.xs),
          Flexible(
            child: Text(
              loadingLabel!,
              textAlign: TextAlign.center,
              style: HayoooTypography.button.copyWith(color: colors.onPrimary),
            ),
          ),
        ],
      ],
    );

    // Keep button width locked across idle and loading states.
    final child = Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Visibility(
          visible: !isLoading,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: idleContent,
        ),
        if (isLoading) loadingContent,
      ],
    );

    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: style,
      child: child,
    );
  }
}

/// Secondary outlined button (`minHeight: 48 dp`, `radius: 12 dp`) with
/// optional custom border color, danger styling, and leading SVG icon.
class HayoooOutlinedButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.iconAsset,
    this.borderColor,
    this.danger = false,
    this.expanded = true,
    this.isLoading = false,
    this.loadingLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? iconAsset;
  final Color? borderColor;
  final bool danger;
  final bool expanded;
  final bool isLoading;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final isDisabled = onPressed == null && !isLoading;

    final resolvedBorder = isDisabled
        ? colors.divider
        : borderColor ?? (danger ? colors.onErrorContainer : colors.outline);
    final resolvedForeground = isDisabled
        ? colors.onSurfaceMuted
        : (danger ? colors.onErrorContainer : colors.onSurface);

    final style = ButtonStyle(
      minimumSize: WidgetStateProperty.all<Size>(
        Size(
          expanded ? double.infinity : HayoooSpacing.minTouchTarget,
          HayoooSpacing.outlinedButtonHeight,
        ),
      ),
      padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
        const EdgeInsets.symmetric(
          horizontal: HayoooSpacing.md,
          vertical: HayoooSpacing.sm,
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (isLoading) {
          return Colors.transparent;
        }
        if (states.contains(WidgetState.disabled)) {
          return colors.surfaceDisabled.withValues(alpha: 0.45);
        }
        if (states.contains(WidgetState.pressed)) {
          return danger ? colors.errorContainer : colors.surfaceRaised;
        }
        return Colors.transparent;
      }),
      foregroundColor: WidgetStateProperty.all<Color>(resolvedForeground),
      side: WidgetStateProperty.resolveWith<BorderSide>((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: colors.amber, width: 2);
        }
        return BorderSide(color: resolvedBorder);
      }),
      shape: WidgetStateProperty.all<OutlinedBorder>(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(HayoooRadius.control)),
        ),
      ),
      textStyle: WidgetStateProperty.all<TextStyle>(HayoooTypography.button),
    );

    final idleContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (iconAsset != null) ...<Widget>[
          HayoooSvg(iconAsset!, size: 20, color: resolvedForeground),
          const SizedBox(width: HayoooSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: HayoooTypography.button.copyWith(color: resolvedForeground),
          ),
        ),
      ],
    );

    final loadingContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: resolvedForeground,
          ),
        ),
        if (loadingLabel != null) ...<Widget>[
          const SizedBox(width: HayoooSpacing.xs),
          Flexible(
            child: Text(
              loadingLabel!,
              textAlign: TextAlign.center,
              style: HayoooTypography.button.copyWith(
                color: resolvedForeground,
              ),
            ),
          ),
        ],
      ],
    );

    return OutlinedButton(
      onPressed: effectiveOnPressed,
      style: style,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Visibility(
            visible: !isLoading,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: idleContent,
          ),
          if (isLoading) loadingContent,
        ],
      ),
    );
  }
}

/// Borderless text button enforcing a `48 dp` minimum touch target.
class HayoooGhostButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    super.key,
    this.iconAsset,
    this.foregroundColor,
    this.horizontalPadding = HayoooSpacing.md,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? iconAsset;
  final Color? foregroundColor;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final resolvedForeground = onPressed == null
        ? colors.onSurfaceMuted
        : (foregroundColor ?? colors.onSurface);

    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        minimumSize: WidgetStateProperty.all<Size>(
          const Size(
            HayoooSpacing.minTouchTarget,
            HayoooSpacing.minTouchTarget,
          ),
        ),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: HayoooSpacing.sm,
          ),
        ),
        foregroundColor: WidgetStateProperty.all<Color>(resolvedForeground),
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
        textStyle: WidgetStateProperty.all<TextStyle>(HayoooTypography.button),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (iconAsset != null) ...<Widget>[
            HayoooSvg(iconAsset!, size: 20, color: resolvedForeground),
            const SizedBox(width: HayoooSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: HayoooTypography.button.copyWith(
                color: resolvedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Accessible text input (`minHeight: 56 dp`, `radius: 12 dp`) with persistent
/// label, `2 dp` amber focus ring, and inline validation message.
class HayoooTextField extends StatelessWidget {
  const new({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.errorText,
    this.helperText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.words,
    this.maxLength,
    this.autofocus = false,
    this.enabled = true,
    this.suffixIcon,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? errorText;
  final String? helperText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final bool autofocus;
  final bool enabled;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final hasError = errorText != null && errorText!.isNotEmpty;

    const borderRadius = BorderRadius.all(
      Radius.circular(HayoooRadius.control),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(label!, style: text.label.copyWith(color: colors.onSurface)),
          const SizedBox(height: HayoooSpacing.xs),
        ],
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HayoooSpacing.inputMinHeight,
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            autofocus: autofocus,
            maxLength: maxLength,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            cursorColor: colors.amber,
            style: text.body.copyWith(color: colors.onSurface),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: enabled ? colors.surface : colors.surfaceDisabled,
              hintText: hintText,
              hintStyle: text.body.copyWith(color: colors.onSurfaceMuted),
              suffixIcon: suffixIcon,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: HayoooSpacing.md,
                vertical: HayoooSpacing.md,
              ),
              border: OutlineInputBorder(
                borderRadius: borderRadius,
                borderSide: BorderSide(
                  color: hasError ? colors.onErrorContainer : colors.outline,
                  width: hasError ? 2 : 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: borderRadius,
                borderSide: BorderSide(
                  color: hasError ? colors.onErrorContainer : colors.outline,
                  width: hasError ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: borderRadius,
                borderSide: BorderSide(
                  color: hasError ? colors.onErrorContainer : colors.amber,
                  width: 2,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: borderRadius,
                borderSide: BorderSide(color: colors.divider),
              ),
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: HayoooSpacing.xs),
          Text(
            errorText!,
            style: text.caption.copyWith(color: colors.onErrorContainer),
          ),
        ] else if (helperText != null && helperText!.isNotEmpty) ...<Widget>[
          const SizedBox(height: HayoooSpacing.xs),
          Text(
            helperText!,
            style: text.caption.copyWith(color: colors.onSurfaceMuted),
          ),
        ],
      ],
    );
  }
}

/// Semantic tone for [HayoooStatusBanner].
enum HayoooStatusTone { error, ok, warn, info }

/// Flat tonal status banner with `24 dp` SVG icon, title/body, and optional
/// `48 dp` trailing action link.
class HayoooStatusBanner extends StatelessWidget {
  const new({
    required this.tone,
    required this.body,
    super.key,
    this.title,
    this.iconAsset,
    this.actionLabel,
    this.onAction,
  });

  final HayoooStatusTone tone;
  final String? title;
  final String body;
  final String? iconAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    final (
      Color backgroundColor,
      Color foregroundColor,
      String defaultIcon,
    ) = switch (tone) {
      HayoooStatusTone.error => (
        colors.errorContainer,
        colors.onErrorContainer,
        AppAssets.icWarning,
      ),
      HayoooStatusTone.ok => (
        colors.successContainer,
        colors.onSuccessContainer,
        AppAssets.icCheck,
      ),
      HayoooStatusTone.warn => (
        colors.warningContainer,
        colors.onWarningContainer,
        AppAssets.icWarning,
      ),
      HayoooStatusTone.info => (
        colors.infoContainer,
        colors.onInfoContainer,
        AppAssets.icInfo,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(HayoooSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.panel),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: HayoooSvg(
              iconAsset ?? defaultIcon,
              size: 24,
              color: foregroundColor,
            ),
          ),
          const SizedBox(width: HayoooSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (title != null && title!.isNotEmpty) ...<Widget>[
                  Text(
                    title!,
                    style: text.label.copyWith(color: foregroundColor),
                  ),
                  const SizedBox(height: HayoooSpacing.xxs),
                ],
                Text(body, style: text.body.copyWith(color: foregroundColor)),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(width: HayoooSpacing.xs),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  HayoooSpacing.minTouchTarget,
                  HayoooSpacing.minTouchTarget,
                ),
                foregroundColor: foregroundColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: HayoooSpacing.sm,
                ),
                textStyle: HayoooTypography.label,
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Modal bottom sheet container with top-only `24 dp` radius, `1 px` top rim
/// (`#5C4954`), `40×4 dp` drag handle, and `SafeArea` bottom inset.
class HayoooModalSheet extends StatelessWidget {
  const new({required this.child, super.key, this.showDragHandle = true});

  final Widget child;
  final bool showDragHandle;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPad = screenWidth < HayoooSpacing.compactBreakpoint
        ? HayoooSpacing.md
        : HayoooSpacing.xl;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: HayoooSpacing.maxContentWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceOverlay,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(HayoooRadius.sheet),
              ),
              border: Border(top: BorderSide(color: colors.sheetTopRim)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  HayoooSpacing.sm,
                  horizontalPad,
                  HayoooSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (showDragHandle) ...<Widget>[
                      Center(
                        child: ExcludeSemantics(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colors.outline,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(HayoooRadius.full),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: HayoooSpacing.lg),
                    ],
                    Flexible(child: SingleChildScrollView(child: child)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Presents a [HayoooModalSheet] with canonical `70%` scrim (`#000000B3`).
Future<T?> showHayoooSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
  bool showDragHandle = true,
}) {
  final colors = context.hayoooColors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: colors.scrim,
    elevation: 0,
    builder: (sheetContext) => HayoooModalSheet(
      showDragHandle: showDragHandle,
      child: builder(sheetContext),
    ),
  );
}

/// Role badge always pairing the role SVG icon with a text label (never color
/// alone). Supports standard pill and compact outlined medallion variants.
class HayoooRoleBadge extends StatelessWidget {
  const new({
    required this.roleSlug,
    required this.label,
    super.key,
    this.compact = false,
    this.onCardFace = false,
  });

  final String roleSlug;
  final String label;
  final bool compact;
  final bool onCardFace;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final roleAccent = HayoooRoleColor.fromSlug(colors, roleSlug);
    final iconAsset = AppAssets.roleIcon(roleSlug);

    final effectiveForeground = onCardFace ? colors.onCardFace : roleAccent;
    final effectiveBackground = onCardFace
        ? colors.cardFaceSlot
        : colors.surfaceRaised;
    final effectiveBorder = onCardFace
        ? colors.cardCover.withValues(alpha: 0.45)
        : roleAccent.withValues(alpha: 0.65);

    if (compact) {
      return Semantics(
        container: true,
        excludeSemantics: true,
        label: label,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: effectiveBackground,
                shape: BoxShape.circle,
                border: Border.all(color: effectiveBorder),
              ),
              child: HayoooSvg(iconAsset, size: 16, color: effectiveForeground),
            ),
            const SizedBox(width: HayoooSpacing.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.label.copyWith(color: effectiveForeground),
              ),
            ),
          ],
        ),
      );
    }

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: HayoooSpacing.sm,
          vertical: HayoooSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: effectiveBackground,
          borderRadius: const BorderRadius.all(
            Radius.circular(HayoooRadius.full),
          ),
          border: Border.all(color: effectiveBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            HayoooSvg(iconAsset, size: 18, color: effectiveForeground),
            const SizedBox(width: HayoooSpacing.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.label.copyWith(color: effectiveForeground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decorative gothic pointed-arch frame (`pointed-frame.svg`) excluded from
/// accessibility semantics.
class HayoooOrnamentFrame extends StatelessWidget {
  const new({
    super.key,
    this.child,
    this.color,
    this.opacity = 1,
    this.padding = const EdgeInsets.all(HayoooSpacing.xl),
  });

  static const double standardWidth = 324;
  static const double standardAspectRatio = standardWidth / 480;

  final Widget? child;
  final Color? color;
  final double opacity;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ornament = ExcludeSemantics(
      child: Opacity(
        opacity: opacity,
        child: HayoooSvg(
          AppAssets.ornamentPointedFrame,
          fit: BoxFit.fill,
          color: color,
        ),
      ),
    );

    if (child == null) {
      return ornament;
    }

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Positioned.fill(child: ornament),
        Padding(padding: padding, child: child),
      ],
    );
  }
}
