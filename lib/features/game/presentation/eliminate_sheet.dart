import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:hayooo/features/game/presentation/round_target_list.dart';
import 'package:hayooo/features/game/presentation/table_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Player elimination selection screen (`P26`).
///
/// Only active players are selectable; eliminated players appear struck through
/// under the `Sudah gugur` section.
class EliminateScreen extends StatelessWidget {
  const new({
    required this.seats,
    required this.onSelectPlayer,
    required this.onBack,
    super.key,
  });

  final List<TableSeat> seats;
  final ValueChanged<String> onSelectPlayer;
  final VoidCallback onBack;

  String _roleLabel(Role role) => switch (role) {
    Role.mortal => AppStrings.roleMortal,
    Role.vampire => AppStrings.roleVampire,
    Role.phantom => AppStrings.rolePhantom,
    Role.jester => AppStrings.roleJester,
    Role.reaper => AppStrings.roleReaper,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final active = seats.where((seat) => seat.isActive).toList();
    final out = seats.where((seat) => !seat.isActive).toList();

    return HayoooScaffold(
      topBar: HayoooTopBar(title: AppStrings.selectOutTitle, onBack: onBack),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: HayoooSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (active.isNotEmpty)
              RoundTargetList(seats: active, onSelect: onSelectPlayer),
            if (out.isNotEmpty) ...<Widget>[
              const SizedBox(height: HayoooSpacing.xl),
              Text(
                AppStrings.tableOutPlayersHeader,
                style: text.label.copyWith(color: colors.onSurfaceMuted),
              ),
              const SizedBox(height: HayoooSpacing.xs),
              HayoooPrintPanel(
                padding: EdgeInsets.zero,
                notchRadius: HayoooCardMetrics.notchRow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (var i = 0; i < out.length; i++) ...<Widget>[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: HayoooSpacing.md,
                          endIndent: HayoooSpacing.md,
                          color: colors.divider,
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: HayoooSpacing.md,
                          vertical: HayoooSpacing.sm,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                out[i].name,
                                style: text.body.copyWith(
                                  color: colors.onSurfaceMuted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                            if (out[i].revealedRole != null) ...<Widget>[
                              const SizedBox(width: HayoooSpacing.sm),
                              HayoooRoleBadge(
                                roleSlug: out[i].revealedRole!.name,
                                label: _roleLabel(out[i].revealedRole!),
                                compact: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
