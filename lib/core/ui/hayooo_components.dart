import 'dart:math' as math;

import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shared geometry constants for secret cards and pointed ornament frames.
abstract final class HayoooCardMetrics {
  static const double width = 324;
  static const double height = 480;
  static const double aspectRatio = width / height;
  static const double minDisplayWidth = 236;

  /// Concave gothic notch radius for compact rows and grid tiles.
  static const double notchRow = 6;

  /// Concave gothic notch radius for standard cards.
  static const double notchCard = 8;

  /// Concave gothic notch radius for hero / feature plaques.
  static const double notchPlaque = 10;
}

/// Concave-notched gothic playing-card border shared across all Hayooo card
/// surfaces.
///
/// Optionally paints a mathematically parallel inner engraved rule
/// (`doubleLine`) and tiny top/bottom diamond pips (`showDiamonds`) echoing
/// `secret-face.svg`.
class HayoooCardShape extends OutlinedBorder {
  const new({
    this.notchRadius = HayoooCardMetrics.notchCard,
    super.side = BorderSide.none,
    this.doubleLine = false,
    this.innerInset = 4,
    this.innerLineColor,
    this.innerLineWidth = 0.85,
    this.showDiamonds = false,
    this.diamondSize = 3.5,
    this.diamondColor,
    this.diamondBackingColor,
  });

  final double notchRadius;
  final bool doubleLine;
  final double innerInset;
  final Color? innerLineColor;
  final double innerLineWidth;
  final bool showDiamonds;
  final double diamondSize;
  final Color? diamondColor;
  final Color? diamondBackingColor;

  Path _outerPath(Rect rect, double rad) {
    final l = rect.left;
    final t = rect.top;
    final r = rect.right;
    final b = rect.bottom;
    final radius = Radius.circular(rad);

    return Path()
      ..moveTo(l + rad, t)
      ..lineTo(r - rad, t)
      ..arcToPoint(Offset(r, t + rad), radius: radius, clockwise: false)
      ..lineTo(r, b - rad)
      ..arcToPoint(Offset(r - rad, b), radius: radius, clockwise: false)
      ..lineTo(l + rad, b)
      ..arcToPoint(Offset(l, b - rad), radius: radius, clockwise: false)
      ..lineTo(l, t + rad)
      ..arcToPoint(Offset(l + rad, t), radius: radius, clockwise: false)
      ..close();
  }

  /// Parallel inner curve sharing corner centers `(l, t)` etc. with radius
  /// `outerRad + inset` so spacing stays uniform along edges and arcs.
  Path _innerPath(Rect outerRect, double outerRad, double inset) {
    final l = outerRect.left;
    final t = outerRect.top;
    final r = outerRect.right;
    final b = outerRect.bottom;
    final innerR = outerRad + inset;
    final delta = math.sqrt(outerRad * outerRad + 2 * outerRad * inset);
    final radius = Radius.circular(innerR);

    return Path()
      ..moveTo(l + delta, t + inset)
      ..lineTo(r - delta, t + inset)
      ..arcToPoint(
        Offset(r - inset, t + delta),
        radius: radius,
        clockwise: false,
      )
      ..lineTo(r - inset, b - delta)
      ..arcToPoint(
        Offset(r - delta, b - inset),
        radius: radius,
        clockwise: false,
      )
      ..lineTo(l + delta, b - inset)
      ..arcToPoint(
        Offset(l + inset, b - delta),
        radius: radius,
        clockwise: false,
      )
      ..lineTo(l + inset, t + delta)
      ..arcToPoint(
        Offset(l + delta, t + inset),
        radius: radius,
        clockwise: false,
      )
      ..close();
  }

  double _clampedNotch(Rect rect) {
    if (rect.width <= 0 || rect.height <= 0) return 0;
    final maxN = math.min(rect.width, rect.height) * 0.24;
    return notchRadius.clamp(0.0, maxN);
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final deflated = rect.deflate(side.width);
    return _outerPath(deflated, _clampedNotch(deflated));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _outerPath(rect, _clampedNotch(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) return;

    final outerRad = _clampedNotch(rect);
    final drawDouble =
        doubleLine &&
        rect.width > innerInset * 4 + outerRad * 2 &&
        rect.height > innerInset * 4 + outerRad * 2;

    if (drawDouble) {
      final resolvedInnerColor =
          innerLineColor ??
          (side.style == BorderStyle.solid
              ? side.color.withValues(alpha: 0.34)
              : const Color(0x559B818E));
      final innerPaint = Paint()
        ..color = resolvedInnerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = innerLineWidth;
      final innerPath = _innerPath(rect, outerRad, innerInset);
      canvas.drawPath(innerPath, innerPaint);

      if (showDiamonds && rect.width >= 96 && rect.height >= 48) {
        final cx = rect.center.dx;
        final resolvedDiamondColor = diamondColor ?? resolvedInnerColor;
        final backingPaint = diamondBackingColor == null
            ? null
            : (Paint()
                ..color = diamondBackingColor!
                ..style = PaintingStyle.fill);
        final pipStroke = Paint()
          ..color = resolvedDiamondColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.05
          ..strokeJoin = StrokeJoin.miter;
        final pipFill = Paint()
          ..color = resolvedDiamondColor.withValues(alpha: 0.25)
          ..style = PaintingStyle.fill;

        for (final cy in <double>[
          rect.top + innerInset,
          rect.bottom - innerInset,
        ]) {
          final d = diamondSize;
          final clearPath = Path()
            ..moveTo(cx, cy - d - 1.5)
            ..lineTo(cx + d + 2, cy)
            ..lineTo(cx, cy + d + 1.5)
            ..lineTo(cx - d - 2, cy)
            ..close();
          final pipPath = Path()
            ..moveTo(cx, cy - d)
            ..lineTo(cx + d, cy)
            ..lineTo(cx, cy + d)
            ..lineTo(cx - d, cy)
            ..close();
          if (backingPaint != null) {
            canvas.drawPath(clearPath, backingPaint);
          }
          canvas
            ..drawPath(pipPath, pipFill)
            ..drawPath(pipPath, pipStroke);
        }
      }
    }

    if (side.style == BorderStyle.solid && side.width > 0) {
      final strokeRect = rect.deflate(side.width / 2);
      final strokeRad = _clampedNotch(strokeRect);
      canvas.drawPath(_outerPath(strokeRect, strokeRad), side.toPaint());
    }
  }

  @override
  HayoooCardShape copyWith({
    BorderSide? side,
    double? notchRadius,
    bool? doubleLine,
    double? innerInset,
    Color? innerLineColor,
    double? innerLineWidth,
    bool? showDiamonds,
    double? diamondSize,
    Color? diamondColor,
    Color? diamondBackingColor,
  }) => HayoooCardShape(
    side: side ?? this.side,
    notchRadius: notchRadius ?? this.notchRadius,
    doubleLine: doubleLine ?? this.doubleLine,
    innerInset: innerInset ?? this.innerInset,
    innerLineColor: innerLineColor ?? this.innerLineColor,
    innerLineWidth: innerLineWidth ?? this.innerLineWidth,
    showDiamonds: showDiamonds ?? this.showDiamonds,
    diamondSize: diamondSize ?? this.diamondSize,
    diamondColor: diamondColor ?? this.diamondColor,
    diamondBackingColor: diamondBackingColor ?? this.diamondBackingColor,
  );

  @override
  ShapeBorder scale(double t) => HayoooCardShape(
    side: side.scale(t),
    notchRadius: notchRadius * t,
    doubleLine: doubleLine,
    innerInset: innerInset * t,
    innerLineColor: innerLineColor,
    innerLineWidth: innerLineWidth * t,
    showDiamonds: showDiamonds,
    diamondSize: diamondSize * t,
    diamondColor: diamondColor,
    diamondBackingColor: diamondBackingColor,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HayoooCardShape &&
        other.side == side &&
        other.notchRadius == notchRadius &&
        other.doubleLine == doubleLine &&
        other.innerInset == innerInset &&
        other.innerLineColor == innerLineColor &&
        other.innerLineWidth == innerLineWidth &&
        other.showDiamonds == showDiamonds &&
        other.diamondSize == diamondSize &&
        other.diamondColor == diamondColor &&
        other.diamondBackingColor == diamondBackingColor;
  }

  @override
  int get hashCode => Object.hash(
    side,
    notchRadius,
    doubleLine,
    innerInset,
    innerLineColor,
    innerLineWidth,
    showDiamonds,
    diamondSize,
    diamondColor,
    diamondBackingColor,
  );
}

/// Interactive card/chip surface with a single border shape (rounded for
/// controls, or [HayoooCardShape] for gothic cards), zero border-width jitter,
/// and a `2 dp` amber focus ring.
class HayoooSelectableTile extends StatefulWidget {
  const new({
    required this.child,
    required this.onTap,
    super.key,
    this.selected = false,
    this.enabled = true,
    this.borderRadius = HayoooRadius.panel,
    this.shapeBuilder,
    this.padding = const EdgeInsets.all(HayoooSpacing.md),
    this.color,
    this.selectedColor,
    this.borderColor,
    this.selectedBorderColor,
    this.borderWidth = 1.5,
    this.minHeight,
    this.minWidth,
    this.alignment,
    this.semanticsLabel,
    this.excludeChildSemantics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final bool enabled;
  final double borderRadius;

  /// Optional custom shape builder (e.g. [HayoooCardShape]). Receives the
  /// resolved [BorderSide] and effective fill color.
  final OutlinedBorder Function(BorderSide side, Color fillColor)? shapeBuilder;

  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? selectedColor;
  final Color? borderColor;
  final Color? selectedBorderColor;
  final double borderWidth;
  final double? minHeight;
  final double? minWidth;
  final AlignmentGeometry? alignment;
  final String? semanticsLabel;
  final bool excludeChildSemantics;

  @override
  State<HayoooSelectableTile> createState() => _HayoooSelectableTileState();
}

class _HayoooSelectableTileState extends State<HayoooSelectableTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final isInteractive = widget.enabled && widget.onTap != null;

    final resolvedFill = !widget.enabled
        ? colors.surfaceDisabled
        : (widget.selected
              ? (widget.selectedColor ?? colors.surfaceRaised)
              : (widget.color ?? colors.surface));

    final resolvedBorderColor = _focused
        ? colors.amber
        : (!widget.enabled
              ? colors.divider
              : (widget.selected
                    ? (widget.selectedBorderColor ?? colors.rose)
                    : (widget.borderColor ?? colors.divider)));

    final resolvedBorderWidth = _focused ? 2.0 : widget.borderWidth;
    final side = BorderSide(
      color: resolvedBorderColor,
      width: resolvedBorderWidth,
    );
    final shape =
        widget.shapeBuilder?.call(side, resolvedFill) ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(widget.borderRadius)),
          side: side,
        );

    Widget content = Padding(padding: widget.padding, child: widget.child);
    if (widget.alignment != null) {
      content = Align(alignment: widget.alignment!, child: content);
    }
    if (widget.minHeight != null || widget.minWidth != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: widget.minHeight ?? 0,
          minWidth: widget.minWidth ?? 0,
        ),
        child: content,
      );
    }

    return Semantics(
      button: true,
      enabled: widget.enabled,
      selected: widget.selected,
      label: widget.semanticsLabel,
      onTap: isInteractive ? widget.onTap : null,
      excludeSemantics: widget.excludeChildSemantics,
      child: Material(
        color: resolvedFill,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isInteractive ? widget.onTap : null,
          onFocusChange: (value) {
            if (_focused != value) {
              setState(() => _focused = value);
            }
          },
          splashColor: colors.primaryPressed.withValues(alpha: 0.28),
          highlightColor: colors.primaryPressed.withValues(alpha: 0.14),
          focusColor: colors.amber.withValues(alpha: 0.12),
          child: content,
        ),
      ),
    );
  }
}

/// Circular gothic emblem container for hero icons across empty states,
/// reveals, win moments, confirmations, and privacy curtains.
class HayoooIconMedallion extends StatelessWidget {
  const new({
    required this.iconAsset,
    super.key,
    this.size = 72,
    this.iconSize,
    this.accentColor,
    this.iconColor,
    this.backgroundColor,
    this.showSeal = false,
  });

  final String iconAsset;
  final double size;
  final double? iconSize;
  final Color? accentColor;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool showSeal;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final resolvedAccent = accentColor ?? colors.rose;
    final resolvedIconColor = iconColor ?? resolvedAccent;
    final resolvedIconSize = iconSize ?? size * 0.48;

    final inner = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceRaised,
        shape: BoxShape.circle,
        border: Border.all(
          color: showSeal
              ? resolvedAccent.withValues(alpha: 0.55)
              : resolvedAccent.withValues(alpha: 0.72),
        ),
      ),
      child: HayoooSvg(
        iconAsset,
        size: resolvedIconSize,
        color: resolvedIconColor,
      ),
    );

    if (!showSeal) {
      return ExcludeSemantics(child: inner);
    }

    final sealDiameter = size * 1.28;
    return ExcludeSemantics(
      child: SizedBox(
        width: sealDiameter,
        height: sealDiameter,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            HayoooSvg(
              AppAssets.ornamentResultSeal,
              size: sealDiameter,
              color: resolvedAccent.withValues(alpha: 0.7),
            ),
            inner,
          ],
        ),
      ),
    );
  }
}

/// Thin gothic print rule with a tiny centered diamond ornament.
class HayoooDiamondDivider extends StatelessWidget {
  const new({super.key, this.color, this.diamondColor, this.height = 16});

  final Color? color;
  final Color? diamondColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final lineColor = color ?? colors.divider;
    final gemColor = diamondColor ?? colors.rose.withValues(alpha: 0.75);

    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Row(
          children: <Widget>[
            Expanded(
              child: ColoredBox(
                color: lineColor,
                child: const SizedBox(height: 1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: HayoooSpacing.xs),
              child: Transform.rotate(
                angle: 0.78539816339, // 45 degrees
                child: SizedBox(
                  width: 6,
                  height: 6,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: gemColor),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: lineColor,
                child: const SizedBox(height: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Unified gothic playing-card plaque using concave-notched [HayoooCardShape].
///
/// Replaces both floating sharp corner brackets and thick left accent bars
/// with a single engraved card silhouette across all Hayooo modules.
class HayoooPrintPanel extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(HayoooSpacing.md),
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1,
    this.notchRadius = HayoooCardMetrics.notchCard,
    this.doubleLine = false,
    this.innerLineColor,
    this.showDiamonds = false,
    this.diamondColor,
    this.shadows,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final double notchRadius;
  final bool doubleLine;
  final Color? innerLineColor;
  final bool showDiamonds;
  final Color? diamondColor;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final bg = backgroundColor ?? colors.surface;
    final border = borderColor ?? colors.divider;

    final shape = HayoooCardShape(
      notchRadius: notchRadius,
      side: BorderSide(color: border, width: borderWidth),
      doubleLine: doubleLine,
      innerLineColor: innerLineColor,
      showDiamonds: showDiamonds,
      diamondColor: diamondColor,
      diamondBackingColor: bg,
    );

    Widget panel = Material(
      color: bg,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );

    if (shadows != null && shadows!.isNotEmpty) {
      panel = DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: shadows),
        child: panel,
      );
    }

    return panel;
  }
}

/// Resolution-aware wrapper around [Image.asset] capping decode dimensions
/// (`cacheHeight`) so `1024 px` WebP woodcuts avoid multi-megabyte bitmaps.
class HayoooAssetImage extends StatelessWidget {
  const new(
    this.assetPath, {
    super.key,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
    this.semanticLabel,
    this.excludeFromSemantics = true,
  });

  final String assetPath;
  final double? height;
  final double? width;
  final BoxFit fit;
  final String? semanticLabel;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final cacheHeight = height != null
        ? (height! * dpr).round().clamp(1, 1024)
        : null;
    final cacheWidth = cacheHeight == null && width != null
        ? (width! * dpr).round().clamp(1, 1024)
        : null;

    final image = Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      cacheHeight: cacheHeight,
      cacheWidth: cacheWidth,
      semanticLabel: semanticLabel,
    );

    if (excludeFromSemantics && semanticLabel == null) {
      return ExcludeSemantics(child: image);
    }
    return image;
  }
}

/// Button style for the safe/dismiss action in [showHayoooConfirmSheet].
enum HayoooConfirmSafeStyle { primary, outlined, ghost }

/// Standard destructive confirmation sheet shared by cancel-round,
/// reset-session, and delete-session flows.
Future<bool> showHayoooConfirmSheet({
  required BuildContext context,
  required String title,
  required String body,
  required String confirmLabel,
  String cancelLabel = AppStrings.cancel,
  String? confirmIconAsset,
  bool warnTone = false,
  HayoooConfirmSafeStyle safeStyle = HayoooConfirmSafeStyle.outlined,
}) async {
  final confirmed = await showHayoooSheet<bool>(
    context: context,
    builder: (sheetContext) => _HayoooConfirmSheetBody(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      confirmIconAsset: confirmIconAsset,
      warnTone: warnTone,
      safeStyle: safeStyle,
    ),
  );
  return confirmed ?? false;
}

class _HayoooConfirmSheetBody extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.confirmIconAsset,
    required this.warnTone,
    required this.safeStyle,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;
  final String? confirmIconAsset;
  final bool warnTone;
  final HayoooConfirmSafeStyle safeStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final iconColor = warnTone
        ? colors.onWarningContainer
        : colors.onErrorContainer;

    final safeButton = switch (safeStyle) {
      HayoooConfirmSafeStyle.primary => HayoooPrimaryButton(
        label: cancelLabel,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      HayoooConfirmSafeStyle.outlined => HayoooOutlinedButton(
        label: cancelLabel,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      HayoooConfirmSafeStyle.ghost => HayoooGhostButton(
        label: cancelLabel,
        onPressed: () => Navigator.of(context).pop(false),
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            HayoooIconMedallion(
              iconAsset: AppAssets.icWarning,
              size: 44,
              iconSize: 22,
              accentColor: iconColor,
              backgroundColor: warnTone
                  ? colors.warningContainer
                  : colors.errorContainer,
            ),
            const SizedBox(width: HayoooSpacing.sm),
            Expanded(child: Text(title, style: text.title)),
          ],
        ),
        const SizedBox(height: HayoooSpacing.sm),
        Text(body, style: text.body.copyWith(color: colors.onSurfaceMuted)),
        const SizedBox(height: HayoooSpacing.xl),
        HayoooOutlinedButton(
          label: confirmLabel,
          iconAsset: confirmIconAsset,
          danger: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: HayoooSpacing.xs),
        safeButton,
      ],
    );
  }
}

/// Canonical destructive menu item text keeping `DMSans` body styling.
class HayoooPopupDestructiveText extends StatelessWidget {
  const new(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    return Text(
      label,
      style: context.hayoooText.body.copyWith(color: colors.onErrorContainer),
    );
  }
}
