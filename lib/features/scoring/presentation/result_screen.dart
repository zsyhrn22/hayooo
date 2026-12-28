import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:material_ui/material_ui.dart';

/// Round result summary screen (`P36` Infiltrator, `P37` Good, `P38` Jester).
class ResultScreen extends StatelessWidget {
  const new({
    required this.result,
    required this.players,
    required this.onNextRound,
    required this.onOpenScoreboard,
    required this.onBackToHome,
    super.key,
    this.winnerRole,
  });

  final RoundResult result;
  final List<Player> players;
  final VoidCallback onNextRound;
  final VoidCallback onOpenScoreboard;
  final VoidCallback onBackToHome;

  final Role? winnerRole;

  Role get _winningRole =>
      winnerRole ??
      switch (result.winner) {
        Faction.good => Role.mortal,
        Faction.infiltrator => Role.vampire,
        Faction.solo => Role.jester,
      };

  String get _winnerHeadline => '${_roleLabel(_winningRole)} menang';

  Color _winnerAccent(HayoooColors colors) =>
      HayoooRoleColor.fromSlug(colors, _winningRole.name);

  String _roleSlug(Role role) => role.name;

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
    final accent = _winnerAccent(colors);
    final nameById = <String, String>{
      for (final player in players) player.id: player.name,
    };
    final hasCleanWin = result.scores.any((score) => score.clean > 0);
    final cleanBonus = hasCleanWin
        ? result.scores.firstWhere((score) => score.clean > 0).clean
        : 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          onBackToHome();
        }
      },
      child: HayoooScaffold(
        topBar: HayoooTopBar(
          title: AppStrings.roundResultTitle,
          trailing: IconButton(
            onPressed: onBackToHome,
            tooltip: AppStrings.backToHomeCta,
            icon: HayoooSvg(
              AppAssets.icHome,
              size: 24,
              color: colors.onSurface,
            ),
          ),
        ),
        bottomBar: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            HayoooPrimaryButton(
              label: AppStrings.nextRoundCta,
              iconAsset: AppAssets.icPlay,
              onPressed: onNextRound,
            ),
            const SizedBox(height: HayoooSpacing.xs),
            HayoooOutlinedButton(
              label: AppStrings.homeScoreboard,
              iconAsset: AppAssets.icScore,
              onPressed: onOpenScoreboard,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: HayoooSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: HayoooMotion.resolve(context, HayoooMotion.reveal),
                  curve: HayoooMotion.decelerateCurve,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.scale(
                      scale: 0.86 + 0.14 * t,
                      child: child,
                    ),
                  ),
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        ExcludeSemantics(
                          child: HayoooSvg(
                            AppAssets.ornamentResultSeal,
                            size: 88,
                            color: accent.withValues(alpha: 0.7),
                          ),
                        ),
                        HayoooSvg(
                          AppAssets.roleIcon(_winningRole.name),
                          size: 36,
                          color: accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: HayoooSpacing.sm),
              Text(
                _winnerHeadline,
                textAlign: TextAlign.center,
                style: text.reveal.copyWith(color: accent),
              ),
              if (hasCleanWin) ...<Widget>[
                const SizedBox(height: HayoooSpacing.xs),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HayoooSpacing.sm,
                      vertical: HayoooSpacing.xxs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.successContainer,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(HayoooRadius.full),
                      ),
                    ),
                    child: Text(
                      AppStrings.bonusLabelWithPoints(
                        AppStrings.bonusCleanWin,
                        cleanBonus,
                      ),
                      style: text.label.copyWith(
                        color: colors.onSuccessContainer,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: HayoooSpacing.lg),
              Container(
                padding: const EdgeInsets.all(HayoooSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surfaceRaised,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(HayoooRadius.panel),
                  ),
                  border: Border.all(color: colors.divider),
                ),
                child: Column(
                  children: <Widget>[
                    _ResultDetailRow(
                      label: AppStrings.originalWordLabel,
                      value: result.original,
                      accent: colors.roleMortal,
                    ),
                    Divider(height: 20, color: colors.divider),
                    _ResultDetailRow(
                      label: AppStrings.similarWordLabel,
                      value: result.similar,
                      accent: colors.roleVampire,
                    ),
                    Divider(height: 20, color: colors.divider),
                    _ResultDetailRow(
                      label: AppStrings.categoryWordLabel,
                      value: result.category.name,
                      iconAsset: AppAssets.categoryIcon(result.category.id),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HayoooSpacing.xl),
              Text(AppStrings.roundResultRolesHeader, style: text.title),
              const SizedBox(height: HayoooSpacing.sm),
              for (var i = 0; i < result.scores.length; i++) ...<Widget>[
                _ScoreBreakdownRow(
                  playerName: nameById[result.scores[i].playerId] ?? 'Pemain',
                  roleSlug: _roleSlug(
                    result.roles[result.scores[i].playerId] ?? Role.mortal,
                  ),
                  roleLabel: _roleLabel(
                    result.roles[result.scores[i].playerId] ?? Role.mortal,
                  ),
                  delta: result.scores[i],
                ),
                if (i < result.scores.length - 1)
                  Divider(height: 20, color: colors.divider),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultDetailRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.accent,
    this.iconAsset,
  });

  final String label;
  final String value;
  final Color? accent;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final labelText = Text(
      label,
      style: text.caption.copyWith(color: colors.onSurfaceMuted),
    );
    final labelWidget = iconAsset == null
        ? labelText
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HayoooSvg(iconAsset!, size: 18, color: colors.onSurfaceMuted),
              const SizedBox(width: HayoooSpacing.xs),
              Flexible(child: labelText),
            ],
          );
    final valueStyle = accent == null
        ? text.label
        : text.title.copyWith(color: accent);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 260 ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.3;
        if (compact) {
          return SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelWidget,
                const SizedBox(height: HayoooSpacing.xxs),
                Text(value, style: valueStyle),
              ],
            ),
          );
        }
        return Row(
          children: [
            Expanded(child: labelWidget),
            const SizedBox(width: HayoooSpacing.sm),
            Expanded(
              child: Text(value, textAlign: TextAlign.right, style: valueStyle),
            ),
          ],
        );
      },
    );
  }
}

class _ScoreBreakdownRow extends StatelessWidget {
  const new({
    required this.playerName,
    required this.roleSlug,
    required this.roleLabel,
    required this.delta,
  });

  final String playerName;
  final String roleSlug;
  final String roleLabel;
  final ScoreDelta delta;

  List<String> _breakdownParts() {
    final parts = <String>[];
    if (delta.base > 0) {
      parts.add('Menang (+${delta.base})');
    }
    if (delta.survival > 0) {
      parts.add(
        AppStrings.bonusLabelWithPoints(
          AppStrings.bonusSurvival,
          delta.survival,
        ),
      );
    }
    if (delta.clean > 0) {
      parts.add(
        AppStrings.bonusLabelWithPoints(AppStrings.bonusCleanWin, delta.clean),
      );
    }
    if (delta.pull > 0) {
      final pullLabel = delta.pull == 30
          ? AppStrings.bonusStopJester
          : AppStrings.bonusAccuratePull;
      parts.add(AppStrings.bonusLabelWithPoints(pullLabel, delta.pull));
    }
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final parts = _breakdownParts();

    final score = Text(
      AppStrings.scorePoints(delta.total),
      style: text.label.copyWith(
        color: delta.total > 0 ? colors.amber : colors.onSurfaceMuted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.3;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    playerName,
                    style: text.body.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: HayoooSpacing.xxs),
                  HayoooRoleBadge(
                    roleSlug: roleSlug,
                    label: roleLabel,
                    compact: true,
                  ),
                  if (parts.isNotEmpty) ...[
                    const SizedBox(height: HayoooSpacing.xxs),
                    Text(
                      parts.join(' · '),
                      style: text.caption.copyWith(
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                  ],
                  if (compact) ...[
                    const SizedBox(height: HayoooSpacing.xs),
                    score,
                  ],
                ],
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: HayoooSpacing.sm),
              Flexible(
                child: Align(alignment: Alignment.topRight, child: score),
              ),
            ],
          ],
        );
      },
    );
  }
}
