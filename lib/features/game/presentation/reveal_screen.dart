import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:material_ui/material_ui.dart';

/// Role reveal screen for eliminated players (`P28`-`P30`, `P33`, `P34`).
///
/// Reveals only the role label; secret words and category stay locked.
class RevealScreen extends StatelessWidget {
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

  String get _roleLabel => switch (role) {
    Role.mortal => AppStrings.roleMortal,
    Role.vampire => AppStrings.roleVampire,
    Role.phantom => AppStrings.rolePhantom,
    Role.jester => AppStrings.roleJester,
    Role.reaper => AppStrings.roleReaper,
  };

  String get _description {
    if (wasPulledByReaper && role == Role.jester) {
      return AppStrings.revealPulledJesterBody;
    }
    return '$_roleLabel gugur.';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final accent = HayoooRoleColor.fromSlug(colors, role.name);
    final compact =
        MediaQuery.sizeOf(context).width < HayoooSpacing.compactBreakpoint;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.55;
    final nameStyle = compact && largeText ? text.title : text.headline;
    final roleStyle = compact && largeText ? text.label : text.title;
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
          Container(
            width: sealSize,
            height: sealSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(color: accent.withValues(alpha: 0.75)),
            ),
            child: HayoooSvg(
              AppAssets.roleIcon(role.name),
              size: compact ? 32 : 38,
              color: accent,
            ),
          ),
          SizedBox(height: compact ? HayoooSpacing.sm : HayoooSpacing.lg),
          Semantics(
            header: true,
            child: Text(
              playerName,
              textAlign: TextAlign.center,
              style: nameStyle,
            ),
          ),
          const SizedBox(height: HayoooSpacing.sm),
          Text(
            _roleLabel,
            textAlign: TextAlign.center,
            style: roleStyle.copyWith(color: accent),
          ),
          const SizedBox(height: HayoooSpacing.xs),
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
          onPressed: onNext,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.lg),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: HayoooMotion.resolve(context, HayoooMotion.reveal),
              curve: HayoooMotion.decelerateCurve,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
              ),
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
                    maxWidth: HayoooOrnamentFrame.standardWidth,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                        minHeight:
                            constraints.maxWidth /
                            HayoooOrnamentFrame.standardAspectRatio,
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
    );
  }
}
