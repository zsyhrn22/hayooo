import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the round cancellation confirmation bottom sheet (`P41`).
Future<bool> showCancelRoundSheet(BuildContext context) {
  return showHayoooConfirmSheet(
    context: context,
    title: AppStrings.cancelRoundTitle,
    body:
        '${AppStrings.cancelRoundBody} '
        '${AppStrings.cancelRoundScoreSafeNote}',
    confirmLabel: AppStrings.cancelRoundConfirmCta,
    cancelLabel: AppStrings.cancelRoundKeepPlayingCta,
    confirmIconAsset: AppAssets.icReset,
    warnTone: true,
    safeStyle: HayoooConfirmSafeStyle.primary,
  );
}
