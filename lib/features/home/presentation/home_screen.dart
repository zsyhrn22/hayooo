import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Home screen supporting both fresh sessions (`P02`) and active sessions
/// (`P03`).
///
/// Never exposes private round data (roles, words, categories, or scores
/// during an active round).
class HomeScreen extends StatelessWidget {
  const new({
    required this.onStartNew,
    required this.onResumeSession,
    required this.onOpenHowToPlay,
    required this.onOpenScoreboard,
    required this.onOpenPremium,
    super.key,
    this.onManageSessions,
    this.hasActiveSession = false,
    this.sessionTitle = '',
    this.isRoundInProgress = false,
    this.activeRoundNumber,
    this.pendingResultRoundNumber,
    this.completedRounds = 0,
    this.isPremiumActive = false,
    this.soundEnabled = true,
    this.onToggleSound,
  });

  final VoidCallback onStartNew;
  final VoidCallback onResumeSession;
  final VoidCallback onOpenHowToPlay;
  final VoidCallback onOpenScoreboard;
  final VoidCallback onOpenPremium;
  final VoidCallback? onManageSessions;

  /// True when a session exists with either completed rounds or an active
  /// round (`P03`).
  final bool hasActiveSession;
  final String sessionTitle;

  /// True while a round is currently in progress. Blocks secondary navigation
  /// to scoreboard, guide, and premium per privacy architecture rules.
  final bool isRoundInProgress;

  /// 1-based number of the active round when [isRoundInProgress] is true.
  final int? activeRoundNumber;
  final int? pendingResultRoundNumber;

  /// Number of completed rounds in the current session.
  final int completedRounds;

  /// Displays a subtle active indicator on the Premium menu entry.
  final bool isPremiumActive;
  final bool soundEnabled;
  final VoidCallback? onToggleSound;

  bool get _showActiveVariant =>
      hasActiveSession || isRoundInProgress || completedRounds > 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    final showSecondaryMenus =
        !isRoundInProgress && pendingResultRoundNumber == null;
    final statusBadge = [
      if (sessionTitle.isNotEmpty) sessionTitle,
      if (pendingResultRoundNumber case final finishedRound?)
        AppStrings.finishedRoundBadge(finishedRound)
      else if (isRoundInProgress && activeRoundNumber != null)
        AppStrings.activeRoundBadge(activeRoundNumber!)
      else if (sessionTitle.isEmpty && hasActiveSession)
        AppStrings.homeActiveSessionLabel,
    ].join(' · ');

    final scoreboardBadge = !isRoundInProgress && completedRounds > 0
        ? AppStrings.completedRoundsLabel(completedRounds)
        : null;

    return HayoooScaffold(
      backgroundColor: colors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isShort = constraints.maxHeight < 680;
          final heroHeight = isShort ? 180.0 : 256.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.only(
              top: HayoooSpacing.lg,
              bottom: HayoooSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - HayoooSpacing.xxl,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      Row(
                        children: [
                          const SizedBox(width: HayoooSpacing.minTouchTarget),
                          const Expanded(
                            child: Center(
                              child: HayoooSvg(
                                AppAssets.brandWordmark,
                                height: 36,
                                semanticsLabel: AppStrings.appName,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: HayoooSpacing.minTouchTarget,
                            child: onToggleSound == null
                                ? null
                                : IconButton(
                                    onPressed: onToggleSound,
                                    tooltip: soundEnabled
                                        ? AppStrings.soundMute
                                        : AppStrings.soundUnmute,
                                    constraints: const BoxConstraints(
                                      minWidth: HayoooSpacing.minTouchTarget,
                                      minHeight: HayoooSpacing.minTouchTarget,
                                    ),
                                    icon: HayoooSvg(
                                      soundEnabled
                                          ? AppAssets.icVolumeOn
                                          : AppAssets.icVolumeOff,
                                      size: 22,
                                      color: soundEnabled
                                          ? colors.onSurfaceMuted
                                          : colors.rose,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: isShort ? HayoooSpacing.md : HayoooSpacing.xl,
                      ),
                      ExcludeSemantics(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: HayoooMotion.resolve(
                            context,
                            const Duration(milliseconds: 520),
                          ),
                          curve: HayoooMotion.decelerateCurve,
                          builder: (context, t, child) => DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                radius: 0.72,
                                colors: [
                                  colors.primary.withValues(alpha: 0.14 * t),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                            child: Opacity(
                              opacity: 0.6 + 0.4 * t,
                              child: child,
                            ),
                          ),
                          child: SizedBox(
                            height: heroHeight,
                            width: double.infinity,
                            child: ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: <double>[0, 0.72, 1],
                                colors: <Color>[
                                  Colors.white,
                                  Colors.white,
                                  Colors.transparent,
                                ],
                              ).createShader(bounds),
                              blendMode: BlendMode.dstIn,
                              child: Image.asset(AppAssets.illusHomeNightTable),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: isShort ? HayoooSpacing.sm : HayoooSpacing.md,
                      ),
                      if (statusBadge.isNotEmpty) ...<Widget>[
                        _SessionStatusPill(label: statusBadge),
                        const SizedBox(height: HayoooSpacing.sm),
                      ],
                      if (statusBadge.isEmpty)
                        Text(
                          AppStrings.homeHeadline,
                          textAlign: TextAlign.center,
                          style: text.reveal.copyWith(
                            fontSize: 28,
                            height: 1.2,
                          ),
                        ),
                      const SizedBox(height: HayoooSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        child: HayoooPrimaryButton(
                          label: pendingResultRoundNumber != null
                              ? AppStrings.viewRoundResultCta
                              : _showActiveVariant
                              ? AppStrings.homeResumeSession
                              : AppStrings.homeStartNew,
                          iconAsset: AppAssets.icPlay,
                          onPressed:
                              _showActiveVariant ||
                                  pendingResultRoundNumber != null
                              ? onResumeSession
                              : onStartNew,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: HayoooSpacing.xxl),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: colors.divider),
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            if (onManageSessions != null) ...[
                              _HomeMenuRow(
                                iconAsset: AppAssets.icCards,
                                label: AppStrings.sessionsTitle,
                                onTap: onManageSessions,
                              ),
                              Divider(height: 1, color: colors.divider),
                            ],
                            _HomeMenuRow(
                              iconAsset: AppAssets.icHelp,
                              label: AppStrings.homeHowToPlay,
                              onTap: onOpenHowToPlay,
                            ),
                            Divider(height: 1, color: colors.divider),
                            if (showSecondaryMenus) ...[
                              _HomeMenuRow(
                                iconAsset: AppAssets.icScore,
                                label: AppStrings.homeScoreboard,
                                trailingLabel: scoreboardBadge,
                                onTap: onOpenScoreboard,
                              ),
                              Divider(height: 1, color: colors.divider),
                              _HomeMenuRow(
                                iconAsset: AppAssets.icPremium,
                                iconColor: colors.amber,
                                label: AppStrings.homePremium,
                                trailingLabel: isPremiumActive
                                    ? AppStrings.premiumActiveShort
                                    : null,
                                trailingColor: isPremiumActive
                                    ? colors.onSuccessContainer
                                    : null,
                                onTap: onOpenPremium,
                              ),
                              Divider(height: 1, color: colors.divider),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SessionStatusPill extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HayoooSpacing.sm,
        vertical: HayoooSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.panel),
        ),
        border: Border.all(color: colors.rose.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: colors.rose,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: HayoooSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: text.label.copyWith(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeMenuRow extends StatelessWidget {
  const new({
    required this.iconAsset,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.trailingLabel,
    this.trailingColor,
  });

  final String iconAsset;
  final String label;
  final VoidCallback? onTap;
  final Color? iconColor;
  final String? trailingLabel;
  final Color? trailingColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final isDisabled = onTap == null;
    final resolvedForeground = isDisabled
        ? colors.onSurfaceMuted.withValues(alpha: 0.55)
        : colors.onSurface;
    final resolvedIconColor = isDisabled
        ? colors.onSurfaceMuted.withValues(alpha: 0.45)
        : (iconColor ?? colors.onSurfaceMuted);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HayoooSpacing.primaryButtonHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HayoooSpacing.xs,
              vertical: HayoooSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                HayoooSvg(iconAsset, size: 22, color: resolvedIconColor),
                const SizedBox(width: HayoooSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    style: text.body.copyWith(
                      color: resolvedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (trailingLabel != null) ...<Widget>[
                  const SizedBox(width: HayoooSpacing.xs),
                  Text(
                    trailingLabel!,
                    style: text.caption.copyWith(
                      color: isDisabled
                          ? colors.onSurfaceMuted.withValues(alpha: 0.5)
                          : (trailingColor ?? colors.onSurfaceMuted),
                    ),
                  ),
                ],
                const SizedBox(width: HayoooSpacing.xs),
                HayoooSvg(
                  AppAssets.icChevronRight,
                  size: 20,
                  color: isDisabled ? colors.divider : colors.onSurfaceMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
