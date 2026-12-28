import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Visual state for the subscription status screen (`P14`-`P16b`).
enum SubscriptionStatusMode {
  /// Active subscription (`P14`).
  active,

  /// Expired subscription (`P15`).
  expired,

  /// Restore request in flight (`P16a`).
  restoring,

  /// Restore attempted without internet connectivity (`P16b`).
  offline,
}

/// Subscription status screen covering `P14`, `P15`, `P16a`, and `P16b`.
class SubscriptionStatusScreen extends StatelessWidget {
  const new({
    required this.mode,
    required this.onBack,
    required this.onRestore,
    required this.onRenew,
    required this.onManage,
    super.key,
    this.validUntilLabel,
    this.feedbackMessage,
  });

  final SubscriptionStatusMode mode;
  final String? validUntilLabel;
  final String? feedbackMessage;
  final VoidCallback onBack;
  final VoidCallback onRestore;
  final VoidCallback onRenew;
  final VoidCallback onManage;

  static const List<String> _premiumCategorySlugs = <String>[
    'hiburan-digital',
    'emosi-situasi',
    'tokoh',
    'negara',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final isActive = mode == SubscriptionStatusMode.active;
    final isRestoring = mode == SubscriptionStatusMode.restoring;
    final isExpired = mode == SubscriptionStatusMode.expired;
    final isOffline = mode == SubscriptionStatusMode.offline;
    final feedback = feedbackMessage;

    return HayoooScaffold(
      topBar: HayoooTopBar(title: AppStrings.premiumTitle, onBack: onBack),
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (isExpired) ...<Widget>[
            HayoooPrimaryButton(
              label: AppStrings.premiumRenewCta,
              onPressed: onRenew,
            ),
            const SizedBox(height: HayoooSpacing.xs),
            HayoooOutlinedButton(
              label: AppStrings.premiumRestoreCta,
              iconAsset: AppAssets.icRestore,
              onPressed: onRestore,
            ),
          ] else ...<Widget>[
            HayoooPrimaryButton(
              label: AppStrings.premiumRestoreCta,
              iconAsset: AppAssets.icRestore,
              isLoading: isRestoring,
              loadingLabel: AppStrings.premiumRestoringLabel,
              onPressed: isRestoring ? null : onRestore,
            ),
            const SizedBox(height: HayoooSpacing.xs),
            HayoooOutlinedButton(
              label: AppStrings.premiumManageCta,
              onPressed: isRestoring ? null : onManage,
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: HayoooSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: SizedBox(
                width: 180,
                height: 136,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: <Color>[
                              (isActive ? colors.amber : colors.rose)
                                  .withValues(alpha: 0.14),
                              colors.primary.withValues(alpha: 0.08),
                              colors.background.withValues(alpha: 0),
                            ],
                            stops: const <double>[0, 0.55, 1],
                          ),
                        ),
                        child: const SizedBox(width: 168, height: 136),
                      ),
                    ),
                    const HayoooAssetImage(
                      AppAssets.illusPremiumDeck,
                      height: 128,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: HayoooSpacing.md),
            if (isExpired)
              const HayoooStatusBanner(
                tone: HayoooStatusTone.warn,
                title: AppStrings.premiumStatusExpiredTitle,
                body: AppStrings.premiumStatusExpiredBody,
              )
            else if (isOffline)
              const HayoooStatusBanner(
                tone: HayoooStatusTone.info,
                iconAsset: AppAssets.icOffline,
                title: AppStrings.premiumTitle,
                body: AppStrings.premiumOfflineError,
              )
            else if (isRestoring)
              const HayoooStatusBanner(
                tone: HayoooStatusTone.info,
                iconAsset: AppAssets.icRestore,
                body: AppStrings.premiumRestoringBody,
              )
            else
              HayoooStatusBanner(
                tone: HayoooStatusTone.ok,
                iconAsset: AppAssets.icPremium,
                title: AppStrings.premiumStatusActiveTitle,
                body: validUntilLabel != null
                    ? '${AppStrings.premiumStatusActiveBody}\n'
                          '${AppStrings.premiumValidUntil(validUntilLabel!)}'
                    : AppStrings.premiumStatusActiveBody,
              ),
            if (feedback != null && feedback.isNotEmpty) ...<Widget>[
              const SizedBox(height: HayoooSpacing.md),
              HayoooStatusBanner(tone: HayoooStatusTone.info, body: feedback),
            ],
            const SizedBox(height: HayoooSpacing.lg),
            HayoooPrintPanel(
              notchRadius: HayoooCardMetrics.notchPlaque,
              borderColor: (isActive ? colors.amber : colors.rose).withValues(
                alpha: 0.45,
              ),
              doubleLine: true,
              innerLineColor: (isActive ? colors.amber : colors.rose)
                  .withValues(alpha: 0.18),
              showDiamonds: true,
              diamondColor: (isActive ? colors.amber : colors.rose).withValues(
                alpha: 0.55,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    AppStrings.homeMenuSubtitlePremium,
                    style: text.label.copyWith(
                      color: isActive ? colors.amber : colors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: HayoooSpacing.sm),
                  for (
                    var i = 0;
                    i < _premiumCategorySlugs.length;
                    i++
                  ) ...<Widget>[
                    _PremiumCategoryStatusRow(
                      slug: _premiumCategorySlugs[i],
                      isUnlocked: isActive,
                    ),
                    if (i < _premiumCategorySlugs.length - 1)
                      Divider(height: HayoooSpacing.md, color: colors.divider),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumCategoryStatusRow extends StatelessWidget {
  const new({required this.slug, required this.isUnlocked});

  final String slug;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Row(
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surfaceRaised,
            shape: BoxShape.circle,
            border: Border.all(color: colors.divider),
          ),
          child: HayoooSvg(
            AppAssets.categoryIcon(slug),
            size: 18,
            color: isUnlocked ? colors.amber : colors.onSurfaceMuted,
          ),
        ),
        const SizedBox(width: HayoooSpacing.sm),
        Expanded(
          child: Text(
            AppStrings.categoryDisplayName(slug),
            style: isUnlocked
                ? text.bodyStrong
                : text.body.copyWith(color: colors.onSurfaceMuted),
          ),
        ),
        const SizedBox(width: HayoooSpacing.xs),
        HayoooSvg(
          isUnlocked ? AppAssets.icCheck : AppAssets.icLock,
          size: 18,
          color: isUnlocked ? colors.onSuccessContainer : colors.onSurfaceMuted,
        ),
      ],
    );
  }
}
