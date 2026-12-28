import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/setup/application/setup_state.dart';
import 'package:material_ui/material_ui.dart';

/// Category & clue timer setup screen (`P11` and `P12` Premium fallback).
class CategoryScreen extends StatelessWidget {
  const new({
    required this.state,
    required this.categories,
    required this.isPremiumActive,
    required this.onSelectRandom,
    required this.onSelectAllOpen,
    required this.onToggleCategory,
    required this.onLockedCategoryTap,
    required this.onTimerChanged,
    required this.onBack,
    required this.onStartRound,
    super.key,
    this.errorMessage,
    this.isStarting = false,
  });

  final SetupState state;
  final List<Category> categories;
  final bool isPremiumActive;
  final VoidCallback onSelectRandom;
  final VoidCallback onSelectAllOpen;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onLockedCategoryTap;
  final ValueChanged<TimerDuration> onTimerChanged;
  final VoidCallback onBack;
  final VoidCallback onStartRound;
  final String? errorMessage;
  final bool isStarting;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final effectiveOpen = state.effectiveOpenCategoryIds(
      categories,
      isPremiumActive,
    );
    final available = categories.where((c) => !c.premium || isPremiumActive);
    final allSelected =
        available.isNotEmpty &&
        available.every(
          (category) => state.selectedCategoryIds.contains(category.id),
        );
    final canStart =
        state.isRoleConfigValid && effectiveOpen.isNotEmpty && !isStarting;

    return HayoooScaffold(
      topBar: HayoooTopBar(
        title: AppStrings.setupCategoryTitle,
        stepLabel: '3 / 3',
        onBack: onBack,
      ),
      bottomBar: HayoooPrimaryButton(
        label: AppStrings.startRoundCta,
        iconAsset: AppAssets.icPlay,
        isLoading: isStarting,
        onPressed: canStart ? onStartRound : null,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final useSingleColumn =
              constraints.maxWidth < 340 || textScale >= 1.25;
          final sorted = List<Category>.of(categories)
            ..sort((a, b) => a.position.compareTo(b.position));

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: HayoooSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (state.premiumFallbackTriggered) ...<Widget>[
                  const HayoooStatusBanner(
                    tone: HayoooStatusTone.warn,
                    body: AppStrings.categoryFallbackBanner,
                  ),
                  const SizedBox(height: HayoooSpacing.md),
                ],
                if (errorMessage != null &&
                    errorMessage!.isNotEmpty) ...<Widget>[
                  HayoooStatusBanner(
                    tone: HayoooStatusTone.error,
                    body: errorMessage!,
                  ),
                  const SizedBox(height: HayoooSpacing.md),
                ],
                Row(
                  children: <Widget>[
                    HayoooSvg(
                      AppAssets.icTimer,
                      size: 20,
                      color: colors.onSurfaceMuted,
                    ),
                    const SizedBox(width: HayoooSpacing.xs),
                    Expanded(
                      child: Text(
                        AppStrings.timerSectionTitle,
                        style: text.title,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HayoooSpacing.sm),
                Wrap(
                  spacing: HayoooSpacing.xs,
                  runSpacing: HayoooSpacing.xs,
                  children: <Widget>[
                    for (final duration in TimerDuration.values)
                      _TimerOptionChip(
                        label: AppStrings.timerSecondsLabel(duration.seconds),
                        selected: state.timer == duration,
                        onTap: () => onTimerChanged(duration),
                      ),
                  ],
                ),
                const SizedBox(height: HayoooSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: HayoooSpacing.xs,
                  children: <Widget>[
                    Text(AppStrings.categorySectionTitle, style: text.title),
                    HayoooGhostButton(
                      label: allSelected
                          ? AppStrings.categoryAllSelected
                          : AppStrings.categorySelectAll,
                      foregroundColor: colors.rose,
                      horizontalPadding: HayoooSpacing.xxs,
                      onPressed: available.isEmpty || allSelected
                          ? null
                          : onSelectAllOpen,
                    ),
                  ],
                ),
                const SizedBox(height: HayoooSpacing.xs),
                _RandomCategoryTile(
                  selected: state.categoryMode == CategoryMode.random,
                  onTap: onSelectRandom,
                ),
                const SizedBox(height: HayoooSpacing.sm),
                if (useSingleColumn)
                  Column(
                    children: <Widget>[
                      for (var i = 0; i < sorted.length; i++) ...<Widget>[
                        _CategoryTile(
                          category: sorted[i],
                          isLocked: sorted[i].premium && !isPremiumActive,
                          selected: state.selectedCategoryIds.contains(
                            sorted[i].id,
                          ),
                          onTap: () {
                            if (sorted[i].premium && !isPremiumActive) {
                              onLockedCategoryTap();
                            } else {
                              onToggleCategory(sorted[i].id);
                            }
                          },
                        ),
                        if (i < sorted.length - 1)
                          const SizedBox(height: HayoooSpacing.sm),
                      ],
                    ],
                  )
                else
                  Column(
                    children: <Widget>[
                      for (var i = 0; i < sorted.length; i += 2) ...<Widget>[
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(
                                child: _CategoryTile(
                                  category: sorted[i],
                                  isLocked:
                                      sorted[i].premium && !isPremiumActive,
                                  selected: state.selectedCategoryIds.contains(
                                    sorted[i].id,
                                  ),
                                  onTap: () {
                                    if (sorted[i].premium && !isPremiumActive) {
                                      onLockedCategoryTap();
                                    } else {
                                      onToggleCategory(sorted[i].id);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: HayoooSpacing.gridGutter),
                              Expanded(
                                child: i + 1 < sorted.length
                                    ? _CategoryTile(
                                        category: sorted[i + 1],
                                        isLocked:
                                            sorted[i + 1].premium &&
                                            !isPremiumActive,
                                        selected: state.selectedCategoryIds
                                            .contains(sorted[i + 1].id),
                                        onTap: () {
                                          if (sorted[i + 1].premium &&
                                              !isPremiumActive) {
                                            onLockedCategoryTap();
                                          } else {
                                            onToggleCategory(sorted[i + 1].id);
                                          }
                                        },
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                        if (i + 2 < sorted.length)
                          const SizedBox(height: HayoooSpacing.gridGutter),
                      ],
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

class _RandomCategoryTile extends StatelessWidget {
  const new({required this.selected, required this.onTap});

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
          Radius.circular(HayoooRadius.panel),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(
            Radius.circular(HayoooRadius.panel),
          ),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: HayoooSpacing.primaryButtonHeight,
            ),
            padding: const EdgeInsets.all(HayoooSpacing.md),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(
                Radius.circular(HayoooRadius.panel),
              ),
              border: Border.all(
                color: selected ? colors.rose : colors.divider,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: <Widget>[
                HayoooSvg(
                  AppAssets.icShuffle,
                  size: 22,
                  color: selected ? colors.rose : colors.onSurfaceMuted,
                ),
                const SizedBox(width: HayoooSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(AppStrings.categoryRandom, style: text.label),
                      Text(
                        AppStrings.categoryRandomSubtitle,
                        style: text.caption.copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  HayoooSvg(AppAssets.icCheck, size: 20, color: colors.rose),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const new({
    required this.category,
    required this.isLocked,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool isLocked;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Semantics(
      button: true,
      selected: selected && !isLocked,
      label: isLocked
          ? '${category.name}, ${AppStrings.categoryLockedSemantics}'
          : category.name,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected && !isLocked ? colors.surfaceRaised : colors.surface,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.panel),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(
            Radius.circular(HayoooRadius.panel),
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.all(HayoooSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(
                Radius.circular(HayoooRadius.panel),
              ),
              border: Border.all(
                color: selected && !isLocked ? colors.rose : colors.divider,
                width: selected && !isLocked ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    HayoooSvg(
                      AppAssets.categoryIcon(category.id),
                      size: 22,
                      color: isLocked
                          ? colors.onSurfaceMuted.withValues(alpha: 0.7)
                          : (selected ? colors.rose : colors.onSurfaceMuted),
                    ),
                    if (isLocked)
                      HayoooSvg(AppAssets.icLock, size: 16, color: colors.amber)
                    else if (selected)
                      HayoooSvg(
                        AppAssets.icCheck,
                        size: 18,
                        color: colors.rose,
                      ),
                  ],
                ),
                const SizedBox(height: HayoooSpacing.xs),
                Text(
                  category.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.label.copyWith(
                    color: isLocked ? colors.onSurfaceMuted : colors.onSurface,
                  ),
                ),
                if (isLocked)
                  Text(
                    AppStrings.categoryPremiumBadge,
                    style: text.caption.copyWith(color: colors.amber),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerOptionChip extends StatelessWidget {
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
          Radius.circular(HayoooRadius.control),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(
            Radius.circular(HayoooRadius.control),
          ),
          child: Container(
            constraints: const BoxConstraints(
              minWidth: 72,
              minHeight: HayoooSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: HayoooSpacing.md,
              vertical: HayoooSpacing.xs,
            ),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(
                Radius.circular(HayoooRadius.control),
              ),
              border: Border.all(
                color: selected ? colors.rose : colors.divider,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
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
