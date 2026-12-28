import 'dart:math' as math;

import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Home screen supporting both fresh sessions (`P02`) and active sessions
/// (`P03`).
///
/// Never exposes private round data (roles, words, categories, or scores
/// during an active round).
class HomeScreen extends StatefulWidget {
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

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _heroController;
  late final Animation<double> _heroFade;
  late final CurvedAnimation _glowCurve;
  bool _heroStarted = false;

  bool get _showActiveVariant =>
      widget.hasActiveSession ||
      widget.isRoundInProgress ||
      widget.completedRounds > 0;

  @override
  void initState() {
    super.initState();
    _heroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _glowCurve = CurvedAnimation(
      parent: _heroController,
      curve: HayoooMotion.decelerateCurve,
    );
    _heroFade = Tween<double>(begin: 0.65, end: 1).animate(_glowCurve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_heroStarted) {
      return;
    }
    _heroStarted = true;
    final duration = HayoooMotion.resolve(
      context,
      const Duration(milliseconds: 520),
    );
    if (duration == Duration.zero) {
      _heroController.value = 1;
    } else {
      _heroController.duration = duration;
      _heroController.forward();
    }
  }

  @override
  void dispose() {
    _glowCurve.dispose();
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    final showSecondaryMenus =
        !widget.isRoundInProgress && widget.pendingResultRoundNumber == null;
    final statusBadge = [
      if (widget.sessionTitle.isNotEmpty) widget.sessionTitle,
      if (widget.pendingResultRoundNumber case final finishedRound?)
        AppStrings.finishedRoundBadge(finishedRound)
      else if (widget.isRoundInProgress && widget.activeRoundNumber != null)
        AppStrings.activeRoundBadge(widget.activeRoundNumber!)
      else if (widget.sessionTitle.isEmpty && _showActiveVariant)
        AppStrings.sessionUntitled,
    ].join(' · ');

    final scoreboardBadge =
        !widget.isRoundInProgress && widget.completedRounds > 0
        ? AppStrings.completedRoundsLabel(widget.completedRounds)
        : null;

    final menuItems = <_HomeMenuItem>[
      if (widget.onManageSessions != null)
        _HomeMenuItem(
          iconAsset: AppAssets.icCards,
          label: AppStrings.sessionsTitle,
          subtitle: AppStrings.homeMenuSubtitleSessions,
          onTap: widget.onManageSessions!,
        ),
      _HomeMenuItem(
        iconAsset: AppAssets.icHelp,
        label: AppStrings.homeHowToPlay,
        subtitle: AppStrings.homeMenuSubtitleGuide,
        onTap: widget.onOpenHowToPlay,
      ),
      if (showSecondaryMenus) ...<_HomeMenuItem>[
        _HomeMenuItem(
          iconAsset: AppAssets.icScore,
          label: AppStrings.homeScoreboard,
          subtitle: AppStrings.homeMenuSubtitleScoreboard,
          badgeLabel: scoreboardBadge,
          onTap: widget.onOpenScoreboard,
        ),
        _HomeMenuItem(
          iconAsset: AppAssets.icPremium,
          iconColor: colors.amber,
          accentColor: colors.amber,
          label: AppStrings.homePremium,
          subtitle: AppStrings.homeMenuSubtitlePremium,
          badgeLabel: widget.isPremiumActive
              ? AppStrings.premiumActiveShort
              : null,
          badgeTextColor: widget.isPremiumActive
              ? colors.onSuccessContainer
              : null,
          badgeFillColor: widget.isPremiumActive
              ? colors.successContainer
              : null,
          onTap: widget.onOpenPremium,
        ),
      ],
    ];

    final ctaLabel = widget.pendingResultRoundNumber != null
        ? AppStrings.viewRoundResultCta
        : _showActiveVariant
        ? AppStrings.homeResumeSession
        : AppStrings.homeStartNew;
    final ctaAction =
        _showActiveVariant || widget.pendingResultRoundNumber != null
        ? widget.onResumeSession
        : widget.onStartNew;

    return HayoooScaffold(
      backgroundColor: colors.background,
      topBar: _HomeTopBar(
        soundEnabled: widget.soundEnabled,
        onToggleSound: widget.onToggleSound,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isShort = constraints.maxHeight < 620;
          final heroHeight = isShort ? 160.0 : 208.0;
          const topPadding = HayoooSpacing.xs;
          const bottomPadding = HayoooSpacing.lg;
          final minContentHeight = math.max<double>(
            0,
            constraints.maxHeight - (topPadding + bottomPadding),
          );
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final useTwoColumns =
              constraints.maxWidth >= HayoooSpacing.twoColumnMinWidth &&
              textScale < HayoooSpacing.compactTextScale &&
              menuItems.length >= 2;

          return SingleChildScrollView(
            padding: const EdgeInsets.only(
              top: topPadding,
              bottom: bottomPadding,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minContentHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _HomeHeroStage(
                    height: heroHeight,
                    fade: _heroFade,
                    glow: _glowCurve,
                  ),
                  const SizedBox(height: HayoooSpacing.sm),
                  if (statusBadge.isNotEmpty)
                    Center(child: _SessionStatusPill(label: statusBadge))
                  else
                    Text(
                      AppStrings.homeHeadline,
                      textAlign: TextAlign.center,
                      style: text.headline,
                    ),
                  SizedBox(
                    height: isShort ? HayoooSpacing.md : HayoooSpacing.lg,
                  ),
                  HayoooPrimaryButton(
                    label: ctaLabel,
                    iconAsset: AppAssets.icPlay,
                    onPressed: ctaAction,
                  ),
                  SizedBox(
                    height: isShort ? HayoooSpacing.md : HayoooSpacing.lg,
                  ),
                  const HayoooDiamondDivider(),
                  SizedBox(
                    height: isShort ? HayoooSpacing.sm : HayoooSpacing.md,
                  ),
                  _HomeMenuGrid(items: menuItems, twoColumns: useTwoColumns),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const new({required this.soundEnabled, required this.onToggleSound});

  final bool soundEnabled;
  final VoidCallback? onToggleSound;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.xs),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: HayoooSpacing.minTouchTarget,
        ),
        child: Row(
          children: <Widget>[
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
      ),
    );
  }
}

class _HomeHeroStage extends StatelessWidget {
  const new({required this.height, required this.fade, required this.glow});

  final double height;
  final Animation<double> fade;
  final Animation<double> glow;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;

    final heroVisual = FadeTransition(
      opacity: fade,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: <double>[0, 0.72, 1],
            colors: <Color>[Colors.white, Colors.white, Colors.transparent],
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: HayoooAssetImage(
            AppAssets.illusHomeNightTable,
            height: height,
          ),
        ),
      ),
    );

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: glow,
        builder: (context, child) {
          final t = glow.value;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.72,
                colors: <Color>[
                  colors.primary.withValues(alpha: 0.18 * t),
                  Colors.transparent,
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox(
                  height: height,
                  width: height * 0.92,
                  child: HayoooOrnamentFrame(
                    color: colors.rose,
                    opacity: 0.22 * t,
                  ),
                ),
                ?child,
              ],
            ),
          );
        },
        child: heroVisual,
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
              style: text.label.tabular.copyWith(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeMenuItem {
  const new({
    required this.iconAsset,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.accentColor,
    this.badgeLabel,
    this.badgeTextColor,
    this.badgeFillColor,
  });

  final String iconAsset;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? accentColor;
  final String? badgeLabel;
  final Color? badgeTextColor;
  final Color? badgeFillColor;
}

class _HomeMenuGrid extends StatelessWidget {
  const new({required this.items, required this.twoColumns});

  final List<_HomeMenuItem> items;
  final bool twoColumns;

  @override
  Widget build(BuildContext context) {
    if (!twoColumns) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: HayoooSpacing.sm),
            _HomeMenuTile(item: items[i], compact: true),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (i > 0) {
        rows.add(const SizedBox(height: HayoooSpacing.gridGutter));
      }
      final left = items[i];
      final hasRight = i + 1 < items.length;
      if (!hasRight) {
        rows.add(_HomeMenuTile(item: left, compact: true));
      } else {
        final right = items[i + 1];
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: _HomeMenuTile(item: left, compact: false)),
                const SizedBox(width: HayoooSpacing.gridGutter),
                Expanded(child: _HomeMenuTile(item: right, compact: false)),
              ],
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

class _HomeMenuTile extends StatelessWidget {
  const new({required this.item, required this.compact});

  final _HomeMenuItem item;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final accent = item.accentColor ?? colors.rose;
    final iconColor = item.iconColor ?? colors.onSurface;

    final medallion = HayoooIconMedallion(
      iconAsset: item.iconAsset,
      size: compact ? 36 : 34,
      iconSize: 18,
      accentColor: accent,
      iconColor: iconColor,
    );

    final badge = item.badgeLabel == null
        ? null
        : _MenuTileBadge(
            label: item.badgeLabel!,
            textColor: item.badgeTextColor ?? colors.onSurface,
            fillColor: item.badgeFillColor ?? colors.surfaceRaised,
            borderColor: (item.badgeTextColor ?? accent).withValues(
              alpha: 0.45,
            ),
          );

    final content = compact
        ? Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HayoooSpacing.md,
              vertical: HayoooSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                medallion,
                const SizedBox(width: HayoooSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Wrap(
                        spacing: HayoooSpacing.xs,
                        runSpacing: HayoooSpacing.xxs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(item.label, style: text.bodyStrong),
                          ?badge,
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle,
                        style: text.caption.copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: HayoooSpacing.xs),
                HayoooSvg(
                  AppAssets.icChevronRight,
                  size: 18,
                  color: colors.onSurfaceMuted,
                ),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.all(HayoooSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    medallion,
                    const SizedBox(width: HayoooSpacing.xs),
                    Expanded(
                      child: badge == null
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: Alignment.centerRight,
                              child: badge,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: HayoooSpacing.sm),
                Text(
                  item.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyStrong,
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.caption.copyWith(color: colors.onSurfaceMuted),
                ),
              ],
            ),
          );

    return HayoooSelectableTile(
      onTap: item.onTap,
      borderWidth: 1,
      borderColor: accent.withValues(alpha: 0.42),
      padding: EdgeInsets.zero,
      shapeBuilder: (side, fill) => HayoooCardShape(
        notchRadius: HayoooCardMetrics.notchPlaque,
        side: side,
        doubleLine: true,
        innerLineColor: accent.withValues(alpha: 0.2),
        showDiamonds: !compact,
        diamondColor: accent.withValues(alpha: 0.55),
        diamondBackingColor: fill,
      ),
      child: content,
    );
  }
}

class _MenuTileBadge extends StatelessWidget {
  const new({
    required this.label,
    required this.textColor,
    required this.fillColor,
    required this.borderColor,
  });

  final String label;
  final Color textColor;
  final Color fillColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final text = context.hayoooText;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HayoooSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: const BorderRadius.all(
          Radius.circular(HayoooRadius.full),
        ),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.caption.copyWith(color: textColor),
      ),
    );
  }
}
