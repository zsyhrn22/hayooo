import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the session reset confirmation bottom sheet (`P42`).
///
/// Resets scores and word history while keeping player names and seat order.
Future<bool> showResetSessionSheet(BuildContext context) async {
  final confirmed = await showHayoooSheet<bool>(
    context: context,
    builder: (sheetContext) => const _ResetSessionSheetContent(),
  );
  return confirmed ?? false;
}

class _ResetSessionSheetContent extends StatelessWidget {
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
              color: colors.onErrorContainer,
            ),
            const SizedBox(width: HayoooSpacing.sm),
            Expanded(
              child: Text(AppStrings.resetSessionTitle, style: text.title),
            ),
          ],
        ),
        const SizedBox(height: HayoooSpacing.sm),
        Text(
          AppStrings.resetSessionBody,
          style: text.body.copyWith(color: colors.onSurfaceMuted),
        ),
        const SizedBox(height: HayoooSpacing.xl),
        HayoooOutlinedButton(
          label: AppStrings.resetSessionConfirmCta,
          iconAsset: AppAssets.icReset,
          danger: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: HayoooSpacing.xs),
        HayoooGhostButton(
          label: AppStrings.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
