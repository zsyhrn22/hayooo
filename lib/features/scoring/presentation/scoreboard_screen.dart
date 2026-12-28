import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:material_ui/material_ui.dart';

/// Session leaderboard screen (`P39`) and empty state (`P40`).
class ScoreboardScreen extends StatelessWidget {
  const new({
    required this.summary,
    required this.playerNames,
    required this.onBack,
    this.sessionTitle = '',
    this.onPlayAgain,
    this.onResetSession,
    super.key,
  });

  final SessionSummary summary;
  final String sessionTitle;

  /// Name lookup by stable player ID (keeps removed players visible until
  /// session reset).
  final Map<String, String> playerNames;
  final VoidCallback onBack;
  final VoidCallback? onPlayAgain;
  final VoidCallback? onResetSession;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final isEmpty = summary.completedRounds == 0 || summary.standings.isEmpty;

    final title = sessionTitle.isEmpty
        ? AppStrings.sessionUntitled
        : sessionTitle;
    return HayoooScaffold(
      topBar: HayoooTopBar(
        title: AppStrings.scoreboardTitle,
        onBack: onBack,
        trailing: isEmpty || onResetSession == null
            ? null
            : PopupMenuButton<bool>(
                tooltip: AppStrings.sessionOptions(title),
                icon: HayoooSvg(
                  AppAssets.icMoreVert,
                  size: 24,
                  color: colors.onSurface,
                ),
                onSelected: (_) => onResetSession?.call(),
                itemBuilder: (_) => const <PopupMenuEntry<bool>>[
                  PopupMenuItem<bool>(
                    value: true,
                    child: HayoooPopupDestructiveText(
                      AppStrings.scoreboardResetSessionCta,
                    ),
                  ),
                ],
              ),
      ),
      bottomBar: onPlayAgain == null
          ? null
          : HayoooPrimaryButton(
              label: isEmpty
                  ? AppStrings.homeStartNew
                  : AppStrings.nextRoundCta,
              iconAsset: AppAssets.icPlay,
              onPressed: onPlayAgain,
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.xs),
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: text.title,
            ),
          ),
          Expanded(child: _buildStandings(context, isEmpty)),
        ],
      ),
    );
  }

  Widget _buildStandings(BuildContext context, bool isEmpty) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    if (isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const HayoooIconMedallion(
                iconAsset: AppAssets.icScore,
                showSeal: true,
              ),
              const SizedBox(height: HayoooSpacing.lg),
              Text(
                AppStrings.scoreboardEmptyTitle,
                textAlign: TextAlign.center,
                style: text.headline,
              ),
              const SizedBox(height: HayoooSpacing.xs),
              Text(
                AppStrings.scoreboardEmptyBody,
                textAlign: TextAlign.center,
                style: text.body.copyWith(color: colors.onSurfaceMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: HayoooSpacing.xs),
      itemCount: summary.standings.length + 1,
      separatorBuilder: (_, index) =>
          SizedBox(height: index == 0 ? HayoooSpacing.lg : HayoooSpacing.xs),
      itemBuilder: (_, index) {
        if (index == 0) {
          return Text(
            AppStrings.sessionSummaryLabel(
              summary.completedRounds,
              summary.standings.length,
            ),
            textAlign: TextAlign.center,
            style: text.caption.copyWith(color: colors.onSurfaceMuted),
          );
        }
        final standing = summary.standings[index - 1];
        return _StandingRow(
          standing: standing,
          playerName:
              playerNames[standing.playerId] ?? AppStrings.playerFallbackName,
        );
      },
    );
  }
}

/// A scoreboard opened from the saved-session list, without switching sessions.
class SavedScoreboardScreen extends StatefulWidget {
  const new({
    required this.store,
    required this.sessionId,
    required this.onBack,
    super.key,
  });

  final SessionStore store;
  final String sessionId;
  final VoidCallback onBack;

  @override
  State<SavedScoreboardScreen> createState() => _SavedScoreboardScreenState();
}

class _SavedScoreboardScreenState extends State<SavedScoreboardScreen> {
  late final Future<SessionScoreboard?> _scoreboard = widget.store
      .loadSessionScoreboard(widget.sessionId);

  @override
  Widget build(BuildContext context) => FutureBuilder<SessionScoreboard?>(
    future: _scoreboard,
    builder: (context, snapshot) {
      final board = snapshot.data;
      if (board != null) {
        return ScoreboardScreen(
          summary: board.summary,
          sessionTitle: board.title,
          playerNames: board.playerNames,
          onBack: widget.onBack,
        );
      }
      return HayoooScaffold(
        topBar: HayoooTopBar(
          title: AppStrings.scoreboardTitle,
          onBack: widget.onBack,
        ),
        body: Center(
          child: snapshot.connectionState == ConnectionState.done
              ? const Text(AppStrings.scoreboardUnavailable)
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}

class _StandingRow extends StatelessWidget {
  const new({required this.standing, required this.playerName});

  final Standing standing;
  final String playerName;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final hasPoints = standing.total > 0;
    final isLeader = standing.rank == 1 && hasPoints;

    return HayoooPrintPanel(
      backgroundColor: isLeader ? colors.surfaceRaised : colors.surface,
      borderColor: isLeader
          ? colors.amber.withValues(alpha: 0.72)
          : colors.divider,
      doubleLine: isLeader,
      innerLineColor: isLeader ? colors.amber.withValues(alpha: 0.25) : null,
      showDiamonds: isLeader,
      diamondColor: colors.amber.withValues(alpha: 0.65),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxWidth < 290 ||
              MediaQuery.textScalerOf(context).scale(1) >=
                  HayoooSpacing.compactTextScale;
          final score = Text(
            AppStrings.totalScorePoints(standing.total),
            textAlign: compact ? TextAlign.left : TextAlign.right,
            style: text.title.tabular.copyWith(
              color: isLeader
                  ? colors.amber
                  : (hasPoints ? colors.onSurface : colors.onSurfaceMuted),
            ),
          );
          return Row(
            crossAxisAlignment: compact
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: const EdgeInsets.all(HayoooSpacing.xxs),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isLeader
                      ? colors.amber
                      : (hasPoints ? colors.surfaceOverlay : colors.surface),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(HayoooRadius.full),
                  ),
                  border: hasPoints ? null : Border.all(color: colors.divider),
                ),
                child: Text(
                  '${standing.rank}',
                  style: text.label.tabular.copyWith(
                    color: isLeader
                        ? colors.onAmber
                        : (hasPoints
                              ? colors.onSurface
                              : colors.onSurfaceMuted),
                  ),
                ),
              ),
              const SizedBox(width: HayoooSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(playerName, style: text.bodyStrong),
                    const SizedBox(height: HayoooSpacing.xxs),
                    Text(
                      AppStrings.tieWinnerNote(standing.wins, standing.bonus),
                      style: text.caption.copyWith(
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                    if (compact) ...[
                      const SizedBox(height: HayoooSpacing.xs),
                      score,
                    ],
                  ],
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: HayoooSpacing.sm),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.45,
                  ),
                  child: score,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
