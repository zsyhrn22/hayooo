import 'dart:async';

import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class SecretCardContent {
  const new({
    required this.note,
    this.word,
    this.roleLabel,
    this.roleIconAsset,
    this.roleAccent,
    this.isPhantom = false,
  });

  final String? word;
  final String? roleLabel;
  final String? roleIconAsset;
  final Color? roleAccent;
  final String note;
  final bool isPhantom;
}

class SecretCardDeck extends StatefulWidget {
  const new({
    required this.playerName,
    required this.isOpen,
    required this.onRevealCommitted,
    this.onReadyChanged,
    this.revealedContent,
    this.peekContent,
    this.onPeekStart,
    this.onPeekEnd,
    super.key,
  });

  final String playerName;
  final bool isOpen;
  final VoidCallback onRevealCommitted;
  final ValueChanged<bool>? onReadyChanged;
  final SecretCardContent? revealedContent;
  final SecretCardContent? peekContent;
  final VoidCallback? onPeekStart;
  final VoidCallback? onPeekEnd;

  @override
  State<SecretCardDeck> createState() => SecretCardDeckState();
}

class SecretCardDeckState extends State<SecretCardDeck>
    with SingleTickerProviderStateMixin {
  // Positions the sleeve tab cleanly above the face content without clipping
  // the bottom inner arch apex at the top edge of the card frame.
  static const double _maximumLift = 396 / HayoooCardMetrics.height;
  // Commits reveal once the face content is comfortably uncovered.
  static const _readyLift = 0.88;

  late final AnimationController _lift;
  var _ready = false;
  var _requested = false;
  var _resetting = false;
  var _dragging = false;
  var _accessibleOpen = false;
  var _showFace = false;
  var _showArrow = true;

  bool get isLifted => _lift.value > 0;
  bool get isReady => _ready;

  @override
  void initState() {
    super.initState();
    _ready = widget.isOpen;
    _accessibleOpen = _ready;
    _showFace = _ready;
    _showArrow = !_ready;
    _lift = AnimationController(vsync: this, value: _ready ? 1 : 0)
      ..addListener(_liftChanged);
  }

  @override
  void didUpdateWidget(covariant SecretCardDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hadContent =
        oldWidget.peekContent != null || oldWidget.revealedContent != null;
    if (hadContent &&
        widget.peekContent == null &&
        widget.revealedContent == null) {
      _resetting = true;
      _lift.value = 0;
      _ready = _requested = _dragging = _accessibleOpen = false;
      _showFace = false;
      _showArrow = true;
      _resetting = false;
    } else if (!oldWidget.isOpen && widget.isOpen && !_requested) {
      _resetting = true;
      _lift.value = 1;
      _ready = _accessibleOpen = true;
      _showFace = true;
      _showArrow = false;
      _resetting = false;
    }
  }

  void _liftChanged({bool forceRebuild = false}) {
    if (_resetting || !mounted) return;
    final ready = (_dragging || _accessibleOpen) && _lift.value >= _readyLift;
    final showFace = _lift.value > 0;
    final showArrow = _lift.value == 0;
    var needsRebuild =
        forceRebuild || showFace != _showFace || showArrow != _showArrow;
    _showFace = showFace;
    _showArrow = showArrow;

    if (ready != _ready) {
      _ready = ready;
      needsRebuild = true;
      widget.onReadyChanged?.call(ready);
    }
    if (ready && !widget.isOpen && !_requested) {
      _requested = true;
      needsRebuild = true;
      widget.onRevealCommitted();
    }
    if (needsRebuild && mounted) {
      setState(() {});
    }
  }

  void _moveCover(bool open) {
    final changed = _dragging || _accessibleOpen != open;
    _dragging = false;
    _accessibleOpen = open;
    _liftChanged(forceRebuild: changed);
    if (open) widget.onPeekStart?.call();
    final disabled =
        HayoooMotion.resolve(context, HayoooMotion.reveal) == Duration.zero;
    if (disabled) {
      _lift.value = open ? 1 : 0;
      if (!open) widget.onPeekEnd?.call();
      return;
    }
    unawaited(
      _lift
          .animateTo(
            open ? 1 : 0,
            duration: open ? HayoooMotion.reveal : HayoooMotion.quick,
            curve: HayoooMotion.decelerateCurve,
          )
          .whenComplete(() {
            if (mounted && !open) widget.onPeekEnd?.call();
          }),
    );
  }

  void close() => _moveCover(false);

  void _drag(DragUpdateDetails details, double maxSlide) {
    if (!_dragging) return;
    final next = (_lift.value - details.delta.dy * 1.25 / maxSlide).clamp(
      0.0,
      1.0,
    );
    if (next > 0 && _lift.value == 0) widget.onPeekStart?.call();
    _lift.value = next;
  }

  @override
  void dispose() {
    _lift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: HayoooCardMetrics.width),
    child: AspectRatio(
      aspectRatio: HayoooCardMetrics.aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / HayoooCardMetrics.width;
          final maxSlide = constraints.maxHeight * _maximumLift;
          final content = (_dragging || _accessibleOpen)
              ? (widget.peekContent ??
                    ((widget.isOpen || _requested)
                        ? widget.revealedContent
                        : null))
              : null;
          final readable = _ready && (widget.isOpen || _requested);
          final colors = context.hayoooColors;

          final cover = Stack(
            fit: StackFit.expand,
            children: [
              const RepaintBoundary(
                child: HayoooSvg(AppAssets.cardSecretSleeve),
              ),
              if (!_ready)
                Positioned(
                  top: 106 * scale,
                  bottom: 109 * scale,
                  left: 31 * scale,
                  right: 31 * scale,
                  child: _CoverText(
                    playerName: widget.playerName,
                    scale: scale,
                    hint: _showFace
                        ? AppStrings.cardPeekHint
                        : AppStrings.cardLiftHint,
                    showArrow: _showArrow,
                  ),
                ),
            ],
          );

          void toggle() => _moveCover(!_ready);
          final interactiveCover = Semantics(
            button: true,
            label: _ready
                ? AppStrings.cardCloseSemantics
                : AppStrings.cardOpenSemantics,
            onTap: toggle,
            excludeSemantics: true,
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onVerticalDragStart: (_) {
                _lift.stop();
                final changed = _accessibleOpen || !_dragging;
                _accessibleOpen = false;
                _dragging = true;
                _liftChanged(forceRebuild: changed);
              },
              onVerticalDragUpdate: (details) => _drag(details, maxSlide),
              onVerticalDragEnd: (_) => close(),
              onVerticalDragCancel: close,
              child: cover,
            ),
          );

          final faceWidget = _showFace && content != null
              ? ExcludeSemantics(
                  excluding: !readable,
                  child: IgnorePointer(
                    ignoring: !readable,
                    child: _CardFace(content: content, scale: scale),
                  ),
                )
              : null;

          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(HayoooRadius.card * scale),
              boxShadow: [
                BoxShadow(
                  color: colors.scrim,
                  blurRadius: 24 * scale,
                  offset: Offset(0, 8 * scale),
                ),
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.14),
                  blurRadius: 28 * scale,
                  offset: Offset(0, 10 * scale),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(HayoooRadius.card * scale),
              child: ColoredBox(
                color: colors.background,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const RepaintBoundary(
                      child: HayoooSvg(AppAssets.cardSecretBacking),
                    ),
                    const RepaintBoundary(
                      child: HayoooSvg(AppAssets.cardSecretFace),
                    ),
                    if (faceWidget != null)
                      AnimatedBuilder(
                        key: const ValueKey<String>('secret-face'),
                        animation: _lift,
                        child: faceWidget,
                        builder: (context, child) => ClipRect(
                          clipper: readable
                              ? null
                              : _CardLiftClip(_lift.value * maxSlide),
                          child: child,
                        ),
                      ),
                    AnimatedBuilder(
                      key: const ValueKey<String>('secret-sleeve'),
                      animation: _lift,
                      child: interactiveCover,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(0, -_lift.value * maxSlide),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _CardLiftClip extends CustomClipper<Rect> {
  const new(this.offset);
  final double offset;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height - offset, size.width, size.height);

  @override
  bool shouldReclip(_CardLiftClip oldClipper) => offset != oldClipper.offset;
}

class _CoverText extends StatelessWidget {
  const new({
    required this.playerName,
    required this.scale,
    required this.hint,
    required this.showArrow,
  });

  final String playerName;
  final double scale;
  final String hint;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final text = context.hayoooText;
    final colors = context.hayoooColors;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Flexible(
          child: Text(
            playerName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: text.reveal.copyWith(color: colors.onPrimary),
          ),
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showArrow)
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 1, end: 0),
                  duration: HayoooMotion.resolve(
                    context,
                    const Duration(milliseconds: 640),
                  ),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, child) => Transform.translate(
                    offset: Offset(0, -6 * scale * (1 - (1 - 2 * t).abs())),
                    child: child,
                  ),
                  child: HayoooSvg(
                    AppAssets.icArrowUp,
                    size: 18 * scale,
                    color: colors.rose,
                  ),
                ),
              Flexible(
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: text.label.copyWith(color: colors.onPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CardFace extends StatefulWidget {
  const new({required this.content, required this.scale});

  final SecretCardContent content;
  final double scale;

  @override
  State<_CardFace> createState() => _CardFaceState();
}

class _CardFaceState extends State<_CardFace> {
  String? _cachedTitle;
  double? _cachedMaxWidth;
  TextScaler? _cachedScaler;
  Color? _cachedColor;
  TextStyle? _cachedStyle;

  TextStyle _resolveBaseStyle({
    required String title,
    required double maxWidth,
    required TextScaler textScaler,
    required Color color,
  }) {
    if (_cachedStyle != null &&
        _cachedTitle == title &&
        _cachedMaxWidth == maxWidth &&
        _cachedScaler == textScaler &&
        _cachedColor == color) {
      return _cachedStyle!;
    }
    _cachedTitle = title;
    _cachedMaxWidth = maxWidth;
    _cachedScaler = textScaler;
    _cachedColor = color;
    return _cachedStyle = HayoooTypography.secretWordStyle(
      title,
      color: color,
      maxWidth: maxWidth,
      textScaler: textScaler,
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
    final scale = widget.scale;
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final title = content.isPhantom
        ? (content.roleLabel ?? AppStrings.rolePhantom)
        : content.word ?? '';
    final roleLabel = content.roleLabel;
    final hasRoleHeader = !content.isPhantom && roleLabel != null;

    // Cream face inner frame in secret-face.svg spans y = 66..398 (height 332).
    return Padding(
      padding: EdgeInsets.fromLTRB(
        32 * scale,
        66 * scale,
        32 * scale,
        82 * scale,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final baseWordStyle = _resolveBaseStyle(
            title: title,
            color: colors.onCardFace,
            maxWidth: constraints.maxWidth / (scale > 0 ? scale : 1),
            textScaler: MediaQuery.textScalerOf(context),
          );
          final scaledWordStyle = baseWordStyle.copyWith(
            fontSize: (baseWordStyle.fontSize ?? 48) * scale,
            letterSpacing: (baseWordStyle.letterSpacing ?? 0) * scale,
          );
          return SingleChildScrollView(
            primary: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (content.isPhantom) ...<Widget>[
                    if (content.roleIconAsset case final icon?) ...<Widget>[
                      _CardRoleMedallion(iconAsset: icon, scale: scale),
                      SizedBox(height: 12 * scale),
                    ],
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: scaledWordStyle,
                    ),
                    SizedBox(height: 8 * scale),
                    Text(
                      AppStrings.cardPhantomEmpty,
                      textAlign: TextAlign.center,
                      style: text.label.copyWith(color: colors.onCardFaceMuted),
                    ),
                    if (content.note.isNotEmpty) ...<Widget>[
                      SizedBox(height: 16 * scale),
                      Text(
                        content.note,
                        textAlign: TextAlign.center,
                        style: text.caption.copyWith(
                          color: colors.onCardFaceMuted,
                        ),
                      ),
                    ],
                  ] else ...<Widget>[
                    if (hasRoleHeader) ...<Widget>[
                      if (content.roleIconAsset case final icon?) ...<Widget>[
                        _CardRoleMedallion(iconAsset: icon, scale: scale),
                        SizedBox(height: 8 * scale),
                      ],
                      Text(
                        roleLabel,
                        textAlign: TextAlign.center,
                        style: text.label.copyWith(color: colors.onCardFace),
                      ),
                      SizedBox(height: 18 * scale),
                    ] else ...<Widget>[
                      Text(
                        AppStrings.cardSecretWordLabel,
                        textAlign: TextAlign.center,
                        style: text.label.copyWith(
                          color: colors.onCardFaceMuted,
                        ),
                      ),
                      SizedBox(height: 8 * scale),
                    ],
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: scaledWordStyle,
                    ),
                    if (content.note.isNotEmpty) ...<Widget>[
                      SizedBox(height: 18 * scale),
                      Text(
                        content.note,
                        textAlign: TextAlign.center,
                        style: text.caption.copyWith(
                          color: colors.onCardFaceMuted,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardRoleMedallion extends StatelessWidget {
  const new({required this.iconAsset, required this.scale});

  final String iconAsset;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final diameter = 52 * scale;
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.cardFaceSlot,
        shape: BoxShape.circle,
        border: Border.all(color: colors.cardCover.withValues(alpha: 0.45)),
      ),
      child: HayoooSvg(iconAsset, size: 26 * scale, color: colors.cardCover),
    );
  }
}
