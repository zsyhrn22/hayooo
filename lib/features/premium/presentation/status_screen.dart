import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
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

  @override
  Widget build(BuildContext context) {
    final isRestoring = mode == SubscriptionStatusMode.restoring;
    final isExpired = mode == SubscriptionStatusMode.expired;
    final isOffline = mode == SubscriptionStatusMode.offline;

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
        padding: const EdgeInsets.only(bottom: HayoooSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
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
            if (feedbackMessage != null &&
                feedbackMessage!.isNotEmpty) ...<Widget>[
              const SizedBox(height: HayoooSpacing.md),
              HayoooStatusBanner(
                tone: HayoooStatusTone.info,
                body: feedbackMessage!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
