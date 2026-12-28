import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/presentation/round_target_list.dart';
import 'package:hayooo/features/game/presentation/table_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Combined Reaper reveal and mandatory target pull screen (`P31`).
///
/// Back navigation is disabled and no skip action exists per game rules.
class ReaperScreen extends StatelessWidget {
  const new({
    required this.reaperName,
    required this.targetCandidates,
    required this.onSelectTarget,
    super.key,
  });

  final String reaperName;
  final List<TableSeat> targetCandidates;
  final ValueChanged<String> onSelectTarget;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return PopScope(
      canPop: false,
      child: HayoooScaffold(
        topBar: const HayoooTopBar(title: AppStrings.revealReaperTitle),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: HayoooSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const HayoooAssetImage(AppAssets.illusReaperPull, height: 168),
              const SizedBox(height: HayoooSpacing.sm),
              Text(
                reaperName,
                textAlign: TextAlign.center,
                style: text.headline.copyWith(color: colors.roleReaper),
              ),
              const SizedBox(height: HayoooSpacing.sm),
              Text(
                AppStrings.revealReaperBody,
                textAlign: TextAlign.center,
                style: text.body.copyWith(color: colors.onSurfaceMuted),
              ),
              const SizedBox(height: HayoooSpacing.md),
              HayoooDiamondDivider(
                diamondColor: colors.roleReaper.withValues(alpha: 0.75),
              ),
              const SizedBox(height: HayoooSpacing.md),
              RoundTargetList(
                seats: targetCandidates,
                onSelect: onSelectTarget,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
