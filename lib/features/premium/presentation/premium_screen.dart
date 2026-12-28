import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Premium paywall screen (`P13`).
class PremiumScreen extends StatelessWidget {
  const new({
    required this.onBack,
    required this.onSubscribe,
    required this.onRestore,
    super.key,
    this.localizedPrice,
    this.isSubscribing = false,
    this.isRestoring = false,
    this.errorMessage,
  });

  final VoidCallback onBack;
  final VoidCallback onSubscribe;
  final VoidCallback onRestore;

  /// Localized monthly price from Google Play when an offer is available.
  final String? localizedPrice;
  final bool isSubscribing;
  final bool isRestoring;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final price = localizedPrice;
    final isBusy = isSubscribing || isRestoring;

    return HayoooScaffold(
      topBar: HayoooTopBar(title: AppStrings.premiumTitle, onBack: onBack),
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HayoooPrimaryButton(
            label: price == null
                ? AppStrings.premiumCheckPriceCta
                : AppStrings.premiumSubscribeCta,
            isLoading: isSubscribing,
            loadingLabel: price == null
                ? AppStrings.premiumLoadingPrice
                : AppStrings.premiumOpeningPlay,
            onPressed: isBusy ? null : onSubscribe,
          ),
          const SizedBox(height: HayoooSpacing.xs),
          HayoooOutlinedButton(
            label: isRestoring
                ? AppStrings.premiumRestoringLabel
                : AppStrings.premiumRestoreCta,
            iconAsset: AppAssets.icRestore,
            onPressed: isBusy ? null : onRestore,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: HayoooSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!isSubscribing && errorMessage?.isNotEmpty == true) ...<Widget>[
              HayoooStatusBanner(
                tone: HayoooStatusTone.info,
                body: errorMessage!,
              ),
              const SizedBox(height: HayoooSpacing.md),
            ],
            ExcludeSemantics(
              child: SizedBox(
                height: 184,
                child: Image.asset(AppAssets.illusPremiumDeck),
              ),
            ),
            const SizedBox(height: HayoooSpacing.sm),
            Text(
              AppStrings.premiumHeadline,
              textAlign: TextAlign.center,
              style: text.headline,
            ),
            const SizedBox(height: HayoooSpacing.xs),
            Text(
              AppStrings.premiumSubtitle,
              textAlign: TextAlign.center,
              style: text.body.copyWith(color: colors.onSurfaceMuted),
            ),
            const SizedBox(height: HayoooSpacing.lg),
            if (price != null)
              Container(
                padding: const EdgeInsets.all(HayoooSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surfaceRaised,
                  borderRadius: BorderRadius.circular(HayoooRadius.panel),
                  border: Border.all(
                    color: colors.amber.withValues(alpha: 0.65),
                  ),
                ),
                child: Text(
                  AppStrings.formatMonthlyPrice(price),
                  textAlign: TextAlign.center,
                  style: text.title.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              )
            else if (!isSubscribing && errorMessage?.isNotEmpty != true)
              Text(
                AppStrings.premiumPriceUnavailable,
                textAlign: TextAlign.center,
                style: text.body.copyWith(color: colors.onSurfaceMuted),
              ),
            const SizedBox(height: HayoooSpacing.lg),
            const _BenefitRow(text: AppStrings.premiumBenefitCategories),
            const SizedBox(height: HayoooSpacing.sm),
            const _BenefitRow(text: AppStrings.premiumBenefitOffline),
          ],
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final textStyles = context.hayoooText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: HayoooSvg(
            AppAssets.icCheck,
            size: 20,
            color: colors.onSuccessContainer,
          ),
        ),
        const SizedBox(width: HayoooSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: textStyles.body.copyWith(color: colors.onSurface),
          ),
        ),
      ],
    );
  }
}
