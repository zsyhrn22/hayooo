import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the round cancellation confirmation bottom sheet (`P41`).
Future<bool> showCancelRoundSheet(BuildContext context) async {
  final confirmed = await showHayoooSheet<bool>(
    context: context,
    builder: (sheetContext) => const _CancelRoundSheetContent(),
  );
  return confirmed ?? false;
}

class _CancelRoundSheetContent extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            HayoooSvg(
              AppAssets.icWarning,
              size: 24,
              color: colors.onWarningContainer,
            ),
            const SizedBox(width: HayoooSpacing.sm),
            Expanded(
              child: Text(AppStrings.cancelRoundTitle, style: text.title),
            ),
          ],
        ),
        const SizedBox(height: HayoooSpacing.sm),
        Text(
          '${AppStrings.cancelRoundBody} '
          '${AppStrings.cancelRoundScoreSafeNote}',
          style: text.body.copyWith(color: colors.onSurfaceMuted),
        ),
        const SizedBox(height: HayoooSpacing.xl),
        HayoooOutlinedButton(
          label: AppStrings.cancelRoundConfirmCta,
          iconAsset: AppAssets.icReset,
          danger: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: HayoooSpacing.xs),
        HayoooPrimaryButton(
          label: AppStrings.cancelRoundKeepPlayingCta,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
