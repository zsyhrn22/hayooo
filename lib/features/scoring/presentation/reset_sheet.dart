import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the session reset confirmation bottom sheet (`P42`).
///
/// Resets scores and word history while keeping player names and seat order.
Future<bool> showResetSessionSheet(BuildContext context) =>
    showHayoooConfirmSheet(
      context: context,
      title: AppStrings.resetSessionTitle,
      body: AppStrings.resetSessionBody,
      confirmLabel: AppStrings.resetSessionConfirmCta,
      confirmIconAsset: AppAssets.icReset,
      safeStyle: HayoooConfirmSafeStyle.ghost,
    );
