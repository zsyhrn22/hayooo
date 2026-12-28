import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/presentation/table_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Player selection shared by the elimination and Reaper flows.
class RoundTargetList extends StatelessWidget {
  const new({required this.seats, required this.onSelect, super.key});

  final List<TableSeat> seats;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HayoooRadius.panel),
        side: BorderSide(color: colors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, seat) in seats.indexed) ...[
            if (index > 0)
              Divider(
                height: 1,
                indent: HayoooSpacing.md,
                endIndent: HayoooSpacing.md,
                color: colors.divider,
              ),
            InkWell(
              onTap: () => onSelect(seat.playerId),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: HayoooSpacing.primaryButtonHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: HayoooSpacing.md,
                    vertical: HayoooSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Semantics(
                        label: 'Kursi ${seat.seat + 1}',
                        excludeSemantics: true,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 24),
                          child: Text(
                            '${seat.seat + 1}',
                            style: text.caption.copyWith(color: colors.rose),
                          ),
                        ),
                      ),
                      const SizedBox(width: HayoooSpacing.sm),
                      Expanded(
                        child: Text(
                          seat.name,
                          style: text.body.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: HayoooSpacing.sm),
                      HayoooSvg(
                        AppAssets.icChevronRight,
                        size: 18,
                        color: colors.onSurfaceMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
