import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/setup/application/setup_state.dart';
import 'package:material_ui/material_ui.dart';

/// Role composition setup screen (`P09` preset and `P10` invalid custom).
///
/// Every adjustable role uses uniform `− n +` steppers (zero ON/OFF toggles).
class RolesScreen extends StatelessWidget {
  const new({
    required this.state,
    required this.canIncrement,
    required this.onAdjustRole,
    required this.onApplyPreset,
    required this.onBack,
    required this.onNext,
    super.key,
  });

  final SetupState state;
  final bool Function(Role role) canIncrement;
  final void Function({int? vampire, int? phantom, int? jester, int? reaper})
  onAdjustRole;
  final void Function({bool? reaperAtSix}) onApplyPreset;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final config = state.config;
    final isValid = state.isRoleConfigValid;
    final isSixPlayers = state.players.length == 6;

    return HayoooScaffold(
      topBar: HayoooTopBar(
        title: AppStrings.setupRolesTitle,
        stepLabel: '2 / 3',
        onBack: onBack,
      ),
      bottomBar: HayoooPrimaryButton(
        label: AppStrings.next,
        onPressed: isValid
            ? onNext
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppStrings.mortalRemainingError(
                        minRequired: state.minRequiredMortals,
                        limitedByVampire: state.isMortalLimitedByVampire,
                      ),
                    ),
                  ),
                );
              },
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final useSingleColumn =
              constraints.maxWidth < 340 || textScale >= 1.25;

          final stepperTiles = <Widget>[
            _RoleStepperTile(
              roleSlug: 'vampire',
              label: AppStrings.roleVampire,
              value: config.vampire,
              canDecrease: config.vampire > 1,
              canIncrease: canIncrement(Role.vampire),
              onDecrease: () => onAdjustRole(vampire: config.vampire - 1),
              onIncrease: () => onAdjustRole(vampire: config.vampire + 1),
            ),
            _RoleStepperTile(
              roleSlug: 'phantom',
              label: AppStrings.rolePhantom,
              value: config.phantom,
              canDecrease: config.phantom > 0,
              canIncrease: canIncrement(Role.phantom),
              onDecrease: () => onAdjustRole(phantom: config.phantom - 1),
              onIncrease: () => onAdjustRole(phantom: config.phantom + 1),
            ),
            _RoleStepperTile(
              roleSlug: 'jester',
              label: AppStrings.roleJester,
              value: config.jester,
              canDecrease: config.jester > 0,
              canIncrease: canIncrement(Role.jester),
              onDecrease: () => onAdjustRole(jester: config.jester - 1),
              onIncrease: () => onAdjustRole(jester: config.jester + 1),
            ),
            _RoleStepperTile(
              roleSlug: 'reaper',
              label: AppStrings.roleReaper,
              value: config.reaper,
              canDecrease: config.reaper > 0,
              canIncrease: canIncrement(Role.reaper),
              onDecrease: () => onAdjustRole(reaper: config.reaper - 1),
              onIncrease: () => onAdjustRole(reaper: config.reaper + 1),
            ),
          ];

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: HayoooSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  AppStrings.setupRolesSubtitle,
                  style: text.body.copyWith(color: colors.onSurfaceMuted),
                ),
                const SizedBox(height: HayoooSpacing.md),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: HayoooSpacing.xs,
                  runSpacing: HayoooSpacing.xs,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: HayoooSpacing.xxs,
                      ),
                      child: Text(
                        state.isUsingPreset
                            ? AppStrings.rolePresetLabel
                            : AppStrings.roleCustomLabel,
                        style: text.label.copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                    ),
                    if (!state.isUsingPreset)
                      HayoooGhostButton(
                        label: AppStrings.roleUsePreset,
                        iconAsset: AppAssets.icReset,
                        foregroundColor: colors.rose,
                        onPressed: onApplyPreset,
                      ),
                  ],
                ),
                if (isSixPlayers) ...<Widget>[
                  const SizedBox(height: HayoooSpacing.xs),
                  Wrap(
                    spacing: HayoooSpacing.xs,
                    runSpacing: HayoooSpacing.xs,
                    children: <Widget>[
                      _PresetChoiceChip(
                        label: AppStrings.rolePresetJester,
                        selected: state.isUsingPreset && !state.reaperAtSix,
                        onTap: () => onApplyPreset(reaperAtSix: false),
                      ),
                      _PresetChoiceChip(
                        label: AppStrings.rolePresetReaper,
                        selected: state.isUsingPreset && state.reaperAtSix,
                        onTap: () => onApplyPreset(reaperAtSix: true),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: HayoooSpacing.md),
                // Mortal summary row (auto-computed).
                Container(
                  padding: const EdgeInsets.all(HayoooSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surfaceRaised,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(HayoooRadius.panel),
                    ),
                    border: Border.all(color: colors.divider),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const HayoooRoleBadge(
                              roleSlug: 'mortal',
                              label: AppStrings.roleMortal,
                              compact: true,
                            ),
                            const SizedBox(height: HayoooSpacing.xxs),
                            Text(
                              AppStrings.mortalAutoNote,
                              style: text.caption.copyWith(
                                color: colors.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: HayoooSpacing.sm),
                      Text(
                        '${config.mortal}',
                        style: text.reveal.copyWith(
                          color: colors.onSurface,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: HayoooSpacing.md),
                if (useSingleColumn)
                  Column(
                    children: <Widget>[
                      for (var i = 0; i < stepperTiles.length; i++) ...<Widget>[
                        stepperTiles[i],
                        if (i < stepperTiles.length - 1)
                          const SizedBox(height: HayoooSpacing.sm),
                      ],
                    ],
                  )
                else
                  Column(
                    children: <Widget>[
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(child: stepperTiles[0]),
                            const SizedBox(width: HayoooSpacing.gridGutter),
                            Expanded(child: stepperTiles[1]),
                          ],
                        ),
                      ),
                      const SizedBox(height: HayoooSpacing.gridGutter),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(child: stepperTiles[2]),
                            const SizedBox(width: HayoooSpacing.gridGutter),
                            Expanded(child: stepperTiles[3]),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PresetChoiceChip extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.surfaceRaised : colors.surface,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.compact),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(
            Radius.circular(HayoooRadius.compact),
          ),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: HayoooSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: HayoooSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(
                Radius.circular(HayoooRadius.compact),
              ),
              border: Border.all(
                color: selected ? colors.rose : colors.divider,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (selected) ...<Widget>[
                  HayoooSvg(AppAssets.icCheck, size: 16, color: colors.rose),
                  const SizedBox(width: HayoooSpacing.xxs),
                ],
                Text(
                  label,
                  style: text.label.copyWith(
                    color: selected ? colors.onSurface : colors.onSurfaceMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleStepperTile extends StatelessWidget {
  const new({
    required this.roleSlug,
    required this.label,
    required this.value,
    required this.canDecrease,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String roleSlug;
  final String label;
  final int value;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Container(
      padding: const EdgeInsets.all(HayoooSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.panel),
        ),
        border: Border.all(color: value > 0 ? colors.outline : colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          HayoooRoleBadge(roleSlug: roleSlug, label: label, compact: true),
          const SizedBox(height: HayoooSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _StepperButton(
                iconAsset: AppAssets.icRemove,
                tooltip: '${AppStrings.stepperDecreaseSemantics} $label',
                enabled: canDecrease,
                onTap: onDecrease,
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: HayoooSpacing.xxs,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$value',
                      style: text.title.copyWith(
                        color: colors.onSurface,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _StepperButton(
                iconAsset: AppAssets.icAdd,
                tooltip: '${AppStrings.stepperIncreaseSemantics} $label',
                enabled: canIncrease,
                onTap: onIncrease,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const new({
    required this.iconAsset,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  final String iconAsset;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;

    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Material(
        color: enabled ? colors.surfaceRaised : colors.surfaceDisabled,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.control),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: const BorderRadius.all(
            Radius.circular(HayoooRadius.control),
          ),
          child: Container(
            width: HayoooSpacing.minTouchTarget,
            height: HayoooSpacing.minTouchTarget,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(
                Radius.circular(HayoooRadius.control),
              ),
              border: Border.all(
                color: enabled ? colors.outline : colors.divider,
              ),
            ),
            child: HayoooSvg(
              iconAsset,
              size: 20,
              color: enabled
                  ? colors.onSurface
                  : colors.onSurfaceMuted.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}
