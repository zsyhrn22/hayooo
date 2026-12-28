import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:material_ui/material_ui.dart';

/// Role reveal screen for eliminated players (`P28`-`P30`, `P33`, `P34`).
///
/// Reveals only the role label; secret words and category stay locked.
class RevealScreen extends StatefulWidget {
  const new({
    required this.playerName,
    required this.role,
    required this.onNext,
    super.key,
    this.wasPulledByReaper = false,
  });

  final String playerName;
  final Role role;
  final bool wasPulledByReaper;
  final VoidCallback onNext;

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: HayoooMotion.reveal,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: HayoooMotion.decelerateCurve,
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(curved);
    _scale = Tween<double>(begin: 0.92, end: 1).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final duration = HayoooMotion.resolve(context, HayoooMotion.reveal);
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller
        ..duration = duration
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _roleLabel => switch (widget.role) {
    Role.mortal => AppStrings.roleMortal,
    Role.vampire => AppStrings.roleVampire,
    Role.phantom => AppStrings.rolePhantom,
    Role.jester => AppStrings.roleJester,
    Role.reaper => AppStrings.roleReaper,
  };

  String get _description {
    if (widget.wasPulledByReaper && widget.role == Role.jester) {
      return AppStrings.revealPulledJesterBody;
    }
    return switch (widget.role) {
      Role.mortal => AppStrings.revealMortalBody,
      Role.vampire => AppStrings.revealVampireBody,
      Role.phantom => AppStrings.revealPhantomBody,
      Role.jester => AppStrings.revealJesterBody,
      Role.reaper => '${AppStrings.revealReaperTitle}.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final accent = HayoooRoleColor.fromSlug(colors, widget.role.name);
    final compact =
        MediaQuery.sizeOf(context).width < HayoooSpacing.compactBreakpoint;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.55;
    final roleStyle = compact && largeText ? text.headline : text.reveal;
    final nameStyle = compact && largeText ? text.label : text.title;
    final frameInset = compact ? HayoooSpacing.xl : HayoooSpacing.xxl;
    final sealSize = compact ? 64.0 : 72.0;

    final frame = HayoooOrnamentFrame(
      color: accent.withValues(alpha: 0.65),
      padding: EdgeInsets.fromLTRB(
        frameInset,
        HayoooSpacing.section +
            (compact ? HayoooSpacing.md : HayoooSpacing.xxl),
        frameInset,
        HayoooSpacing.section + (compact ? 0 : HayoooSpacing.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          HayoooIconMedallion(
            iconAsset: AppAssets.roleIcon(widget.role.name),
            size: sealSize,
            iconSize: compact ? 32 : 38,
            accentColor: accent,
            showSeal: true,
          ),
          SizedBox(height: compact ? HayoooSpacing.sm : HayoooSpacing.lg),
          Text(
            widget.playerName,
            textAlign: TextAlign.center,
            style: nameStyle.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: HayoooSpacing.xs),
          Semantics(
            header: true,
            child: Text(
              _roleLabel,
              textAlign: TextAlign.center,
              style: roleStyle.copyWith(color: accent),
            ),
          ),
          const SizedBox(height: HayoooSpacing.sm),
          Text(
            _description,
            textAlign: TextAlign.center,
            style: text.body.copyWith(color: colors.onSurfaceMuted),
          ),
        ],
      ),
    );

    return PopScope(
      canPop: false,
      child: HayoooScaffold(
        topBar: const HayoooTopBar(title: AppStrings.revealBadgeLabel),
        bottomBar: HayoooPrimaryButton(
          label: AppStrings.next,
          onPressed: widget.onNext,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.lg),
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      radius: 0.68,
                      colors: [
                        accent.withValues(alpha: 0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: HayoooCardMetrics.width,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) => ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                          minHeight:
                              constraints.maxWidth /
                              HayoooCardMetrics.aspectRatio,
                        ),
                        child: frame,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
