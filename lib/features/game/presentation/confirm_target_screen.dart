import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The selected target comes from the saved round, so a restart can render
/// the same confirmation without replaying a dialog.
class ConfirmTargetScreen extends StatelessWidget {
  const new({
    required this.playerName,
    required this.isReaperPull,
    required this.onConfirm,
    required this.onCancel,
    super.key,
  });

  final String playerName;
  final bool isReaperPull;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onCancel();
      },
      child: HayoooScaffold(
        topBar: HayoooTopBar(
          title: isReaperPull
              ? AppStrings.confirmReaperPullTitle
              : AppStrings.confirmEliminateTitle,
          onBack: onCancel,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HayoooIconMedallion(
                  iconAsset: isReaperPull
                      ? AppAssets.roleReaper
                      : AppAssets.icPlayerOut,
                  size: 80,
                  iconSize: 38,
                  accentColor: isReaperPull ? colors.roleReaper : colors.rose,
                  showSeal: isReaperPull,
                ),
                const SizedBox(height: HayoooSpacing.lg),
                HayoooPrintPanel(
                  notchRadius: HayoooCardMetrics.notchPlaque,
                  backgroundColor: colors.surfaceRaised,
                  borderColor: (isReaperPull ? colors.roleReaper : colors.rose)
                      .withValues(alpha: 0.52),
                  doubleLine: true,
                  innerLineColor:
                      (isReaperPull ? colors.roleReaper : colors.rose)
                          .withValues(alpha: 0.2),
                  showDiamonds: true,
                  diamondColor: (isReaperPull ? colors.roleReaper : colors.rose)
                      .withValues(alpha: 0.6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: HayoooSpacing.lg,
                    vertical: HayoooSpacing.xl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isReaperPull
                            ? AppStrings.reaperPullTitle(playerName)
                            : AppStrings.eliminateConfirmTitle(playerName),
                        textAlign: TextAlign.center,
                        style: text.headline,
                      ),
                      const SizedBox(height: HayoooSpacing.xs),
                      Text(
                        isReaperPull
                            ? AppStrings.reaperPullConfirmBody
                            : AppStrings.eliminateConfirmBody,
                        textAlign: TextAlign.center,
                        style: text.body.copyWith(color: colors.onSurfaceMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomBar: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HayoooPrimaryButton(
              label: isReaperPull
                  ? AppStrings.reaperPullCta(playerName)
                  : AppStrings.eliminateConfirmCta,
              onPressed: onConfirm,
            ),
            const SizedBox(height: HayoooSpacing.xs),
            HayoooOutlinedButton(label: AppStrings.cancel, onPressed: onCancel),
          ],
        ),
      ),
    );
  }
}
