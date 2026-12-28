import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/guide/presentation/how_to_play_screen.dart';
import 'package:material_ui/material_ui.dart';

/// How to play screen: 5 roles tab (`P05`).
class RolesGuideScreen extends StatelessWidget {
  const new({required this.onBack, required this.onOpenFlowTab, super.key});

  final VoidCallback onBack;
  final VoidCallback onOpenFlowTab;

  static const List<_RoleGuideEntry> _entries = <_RoleGuideEntry>[
    _RoleGuideEntry(
      slug: 'mortal',
      label: AppStrings.roleMortal,
      description: AppStrings.roleMortalDesc,
    ),
    _RoleGuideEntry(
      slug: 'vampire',
      label: AppStrings.roleVampire,
      description: AppStrings.roleVampireDesc,
    ),
    _RoleGuideEntry(
      slug: 'phantom',
      label: AppStrings.rolePhantom,
      description: AppStrings.rolePhantomDesc,
    ),
    _RoleGuideEntry(
      slug: 'jester',
      label: AppStrings.roleJester,
      description: AppStrings.roleJesterDesc,
    ),
    _RoleGuideEntry(
      slug: 'reaper',
      label: AppStrings.roleReaper,
      description: AppStrings.roleReaperDesc,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return HayoooScaffold(
      topBar: HayoooTopBar(title: AppStrings.howToPlayTitle, onBack: onBack),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: HayoooSpacing.xs,
          bottom: HayoooSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            GuideTabBar(
              activeIndex: 1,
              onSelectTab: (index) {
                if (index == 0) {
                  onOpenFlowTab();
                }
              },
            ),
            const SizedBox(height: HayoooSpacing.lg),
            for (var i = 0; i < _entries.length; i++) ...<Widget>[
              _RoleGuideRow(entry: _entries[i]),
              if (i < _entries.length - 1)
                const SizedBox(height: HayoooSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoleGuideEntry {
  const new({
    required this.slug,
    required this.label,
    required this.description,
  });

  final String slug;
  final String label;
  final String description;
}

class _RoleGuideRow extends StatelessWidget {
  const new({required this.entry});

  final _RoleGuideEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final roleAccent = HayoooRoleColor.fromSlug(colors, entry.slug);

    return HayoooPrintPanel(
      borderColor: roleAccent.withValues(alpha: 0.42),
      doubleLine: true,
      innerLineColor: roleAccent.withValues(alpha: 0.16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          HayoooRoleBadge(
            roleSlug: entry.slug,
            label: entry.label,
            compact: true,
          ),
          const SizedBox(height: HayoooSpacing.xs),
          Text(
            entry.description,
            style: text.body.copyWith(color: colors.onSurfaceMuted),
          ),
        ],
      ),
    );
  }
}
