import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Two-tab navigation bar shared between `P04` (Alur main) and `P05` (5 Peran).
class GuideTabBar extends StatelessWidget {
  const new({required this.activeIndex, required this.onSelectTab, super.key});

  final int activeIndex;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;

    return Container(
      padding: const EdgeInsets.all(HayoooSpacing.xxs),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.control),
        ),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _GuideTabItem(
              label: AppStrings.howToPlayTabFlow,
              selected: activeIndex == 0,
              onTap: () => onSelectTab(0),
            ),
          ),
          const SizedBox(width: HayoooSpacing.xxs),
          Expanded(
            child: _GuideTabItem(
              label: AppStrings.howToPlayTabRoles,
              selected: activeIndex == 1,
              onTap: () => onSelectTab(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideTabItem extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return HayoooSelectableTile(
      selected: selected,
      onTap: onTap,
      borderRadius: HayoooRadius.compact,
      borderWidth: 1,
      minHeight: HayoooSpacing.minTouchTarget,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(
        horizontal: HayoooSpacing.sm,
        vertical: HayoooSpacing.xs,
      ),
      color: Colors.transparent,
      selectedColor: colors.surfaceRaised,
      borderColor: Colors.transparent,
      selectedBorderColor: colors.rose.withValues(alpha: 0.7),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: text.label.copyWith(
          color: selected ? colors.onSurface : colors.onSurfaceMuted,
        ),
      ),
    );
  }
}

/// How to play screen: gameplay flow tab (`P04`).
class HowToPlayScreen extends StatelessWidget {
  const new({required this.onBack, required this.onOpenRolesTab, super.key});

  final VoidCallback onBack;
  final VoidCallback onOpenRolesTab;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return HayoooScaffold(
      topBar: HayoooTopBar(title: AppStrings.howToPlayTitle, onBack: onBack),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: HayoooSpacing.xs,
          bottom: HayoooSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GuideTabBar(
              activeIndex: 0,
              onSelectTab: (index) {
                if (index == 1) {
                  onOpenRolesTab();
                }
              },
            ),
            const SizedBox(height: HayoooSpacing.lg),
            const HayoooAssetImage(AppAssets.illusHowToPeek, height: 176),
            const SizedBox(height: HayoooSpacing.md),
            Text(
              AppStrings.howToPlayIntro,
              textAlign: TextAlign.center,
              style: text.body.copyWith(color: colors.onSurfaceMuted),
            ),
            const SizedBox(height: HayoooSpacing.xl),
            const _FlowStepRow(
              title: AppStrings.howToPlayStep1Title,
              body: AppStrings.howToPlayStep1Body,
              iconAsset: AppAssets.icPassDevice,
            ),
            Divider(height: HayoooSpacing.xl, color: colors.divider),
            const _FlowStepRow(
              title: AppStrings.howToPlayStep2Title,
              body: AppStrings.howToPlayStep2Body,
              iconAsset: AppAssets.icFirstSpeaker,
            ),
            Divider(height: HayoooSpacing.xl, color: colors.divider),
            const _FlowStepRow(
              title: AppStrings.howToPlayStep3Title,
              body: AppStrings.howToPlayStep3Body,
              iconAsset: AppAssets.icPlayerOut,
            ),
            Divider(height: HayoooSpacing.xl, color: colors.divider),
            const _FlowStepRow(
              title: AppStrings.howToPlayStep4Title,
              body: AppStrings.howToPlayStep4Body,
              iconAsset: AppAssets.icScore,
            ),
            const SizedBox(height: HayoooSpacing.xl),
            HayoooPrintPanel(
              notchRadius: HayoooCardMetrics.notchPlaque,
              borderColor: colors.rose.withValues(alpha: 0.42),
              doubleLine: true,
              innerLineColor: colors.rose.withValues(alpha: 0.18),
              showDiamonds: true,
              diamondColor: colors.rose.withValues(alpha: 0.55),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(AppStrings.howToPlayExampleTitle, style: text.title),
                  const SizedBox(height: HayoooSpacing.sm),
                  const Wrap(
                    spacing: HayoooSpacing.xs,
                    runSpacing: HayoooSpacing.xs,
                    children: <Widget>[
                      _ExampleWordChip(word: AppStrings.howToPlayExampleWordA),
                      _ExampleWordChip(word: AppStrings.howToPlayExampleWordB),
                    ],
                  ),
                  const SizedBox(height: HayoooSpacing.sm),
                  Text(
                    AppStrings.howToPlayExampleClue,
                    style: text.body.copyWith(color: colors.onSurfaceMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HayoooSpacing.xl),
            Text(AppStrings.howToPlayClueRulesTitle, style: text.title),
            const SizedBox(height: HayoooSpacing.xs),
            Text(
              AppStrings.howToPlayClueRulesBody,
              style: text.body.copyWith(color: colors.onSurfaceMuted),
            ),
            const SizedBox(height: HayoooSpacing.lg),
            const HayoooStatusBanner(
              tone: HayoooStatusTone.info,
              title: AppStrings.howToPlayTipTitle,
              body: AppStrings.howToPlayTipBody,
            ),
          ],
        ),
      ),
    );
  }
}

class _FlowStepRow extends StatelessWidget {
  const new({required this.title, required this.body, required this.iconAsset});

  final String title;
  final String body;
  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ExcludeSemantics(
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(color: colors.divider),
            ),
            child: HayoooSvg(iconAsset, size: 20, color: colors.rose),
          ),
        ),
        const SizedBox(width: HayoooSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: text.title),
              const SizedBox(height: HayoooSpacing.xxs),
              Text(
                body,
                style: text.body.copyWith(color: colors.onSurfaceMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExampleWordChip extends StatelessWidget {
  const new({required this.word});

  final String word;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HayoooSpacing.sm,
        vertical: HayoooSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.cardFace,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.compact),
        ),
      ),
      child: Text(word, style: text.label.copyWith(color: colors.onCardFace)),
    );
  }
}
