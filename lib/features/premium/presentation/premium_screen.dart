import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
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
    final error = errorMessage;
    final hasError = !isSubscribing && error != null && error.isNotEmpty;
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
            label: AppStrings.premiumRestoreCta,
            iconAsset: AppAssets.icRestore,
            isLoading: isRestoring,
            loadingLabel: AppStrings.premiumRestoringLabel,
            onPressed: isBusy ? null : onRestore,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: HayoooSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: SizedBox(
                width: 240,
                height: 192,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: <Color>[
                              colors.amber.withValues(alpha: 0.16),
                              colors.primary.withValues(alpha: 0.10),
                              colors.background.withValues(alpha: 0),
                            ],
                            stops: const <double>[0, 0.55, 1],
                          ),
                        ),
                        child: const SizedBox(width: 224, height: 192),
                      ),
                    ),
                    const HayoooAssetImage(
                      AppAssets.illusPremiumDeck,
                      height: 184,
                    ),
                  ],
                ),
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
            HayoooPrintPanel(
              notchRadius: HayoooCardMetrics.notchPlaque,
              borderColor: colors.amber.withValues(alpha: 0.48),
              doubleLine: true,
              innerLineColor: colors.amber.withValues(alpha: 0.2),
              showDiamonds: true,
              diamondColor: colors.amber.withValues(alpha: 0.6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _BenefitRow(text: AppStrings.premiumBenefitCategories),
                  Divider(height: HayoooSpacing.lg, color: colors.divider),
                  const _BenefitRow(text: AppStrings.premiumBenefitOffline),
                ],
              ),
            ),
            const SizedBox(height: HayoooSpacing.lg),
            if (hasError) ...<Widget>[
              HayoooStatusBanner(tone: HayoooStatusTone.info, body: error),
              if (price != null) const SizedBox(height: HayoooSpacing.md),
            ],
            if (price != null)
              HayoooPrintPanel(
                notchRadius: HayoooCardMetrics.notchPlaque,
                backgroundColor: colors.surfaceRaised,
                borderColor: colors.amber.withValues(alpha: 0.68),
                doubleLine: true,
                innerLineColor: colors.amber.withValues(alpha: 0.24),
                showDiamonds: true,
                diamondColor: colors.amber.withValues(alpha: 0.7),
                child: Text(
                  AppStrings.formatMonthlyPrice(price),
                  textAlign: TextAlign.center,
                  style: text.title.tabular,
                ),
              )
            else if (!isSubscribing && !hasError)
              Text(
                AppStrings.premiumPriceUnavailable,
                textAlign: TextAlign.center,
                style: text.body.copyWith(color: colors.onSurfaceMuted),
              ),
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
