import 'dart:math' as math;

import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/presentation/secret_card.dart';
import 'package:material_ui/material_ui.dart';

/// Pass-and-play deal. Once a card has been revealed for the current player,
/// the handoff action stays enabled even after the cover slides back shut.
class DealScreen extends StatefulWidget {
  const new({
    required this.playerName,
    required this.seatNumber,
    required this.totalPlayers,
    required this.isLastPlayer,
    required this.isOpen,
    required this.onRevealCommitted,
    required this.onAdvance,
    required this.onBackToHome,
    super.key,
    this.nextPlayerName,
    this.onCancelRound,
    this.cardWasDealt = false,
    this.revealedContent,
    this.peekContent,
    this.onPeekStart,
    this.onPeekEnd,
    this.errorMessage,
    this.soundEnabled = true,
    this.onToggleSound,
  });

  final String playerName;
  final int seatNumber;
  final int totalPlayers;
  final bool isLastPlayer;
  final String? nextPlayerName;
  final bool isOpen;
  final bool cardWasDealt;
  final SecretCardContent? revealedContent;
  final SecretCardContent? peekContent;
  final VoidCallback? onPeekStart;
  final VoidCallback? onPeekEnd;
  final String? errorMessage;

  final VoidCallback onRevealCommitted;
  final Future<void> Function() onAdvance;
  final VoidCallback onBackToHome;
  final VoidCallback? onCancelRound;
  final bool soundEnabled;
  final VoidCallback? onToggleSound;

  @override
  State<DealScreen> createState() => _DealScreenState();
}

class _DealScreenState extends State<DealScreen> {
  var _deckKey = GlobalKey<SecretCardDeckState>();
  bool _passing = false;

  @override
  void didUpdateWidget(covariant DealScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seatNumber != widget.seatNumber) {
      _deckKey = GlobalKey<SecretCardDeckState>();
      _passing = false;
    }
  }

  void _back() {
    final deck = _deckKey.currentState;
    if (deck != null && deck.isLifted) {
      deck.close();
    } else {
      widget.onBackToHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final canAdvance = widget.isOpen || widget.cardWasDealt;

    final advanceLabel = widget.isLastPlayer
        ? AppStrings.cardCloseAndStart
        : AppStrings.passToNext(widget.nextPlayerName ?? 'pemain berikut');

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: HayoooScaffold(
        topBar: HayoooTopBar(
          title: AppStrings.cardsProgress(
            widget.seatNumber,
            widget.totalPlayers,
          ),
          onBack: _back,
          trailing: widget.onCancelRound == null && widget.onToggleSound == null
              ? null
              : PopupMenuButton<_DealMenuAction>(
                  tooltip: AppStrings.roundOptions,
                  enabled: !_passing,
                  icon: HayoooSvg(
                    AppAssets.icMoreVert,
                    size: 24,
                    color: colors.onSurface,
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case _DealMenuAction.toggleSound:
                        widget.onToggleSound?.call();
                      case _DealMenuAction.cancelRound:
                        _deckKey.currentState?.close();
                        widget.onCancelRound?.call();
                    }
                  },
                  itemBuilder: (_) => [
                    if (widget.onToggleSound != null)
                      PopupMenuItem(
                        value: _DealMenuAction.toggleSound,
                        child: Row(
                          children: [
                            HayoooSvg(
                              widget.soundEnabled
                                  ? AppAssets.icVolumeOff
                                  : AppAssets.icVolumeOn,
                              size: 18,
                              color: colors.onSurface,
                            ),
                            const SizedBox(width: HayoooSpacing.xs),
                            Flexible(
                              child: Text(
                                widget.soundEnabled
                                    ? AppStrings.soundMute
                                    : AppStrings.soundUnmute,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (widget.onCancelRound != null)
                      const PopupMenuItem(
                        value: _DealMenuAction.cancelRound,
                        child: HayoooPopupDestructiveText(
                          AppStrings.tableCancelRoundAction,
                        ),
                      ),
                  ],
                ),
        ),
        bottomBar: HayoooPrimaryButton(
          label: advanceLabel,
          isLoading: _passing,
          loadingLabel: AppStrings.cardPassingLabel,
          iconAsset: widget.isLastPlayer
              ? AppAssets.icPlay
              : AppAssets.icPassDevice,
          onPressed: canAdvance && !_passing
              ? () async {
                  setState(() => _passing = true);
                  _deckKey.currentState?.close();
                  try {
                    await widget.onAdvance();
                  } finally {
                    if (mounted) setState(() => _passing = false);
                  }
                }
              : null,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: HayoooSpacing.xs),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (widget.errorMessage != null &&
                        widget.errorMessage!.isNotEmpty) ...<Widget>[
                      HayoooStatusBanner(
                        tone: HayoooStatusTone.error,
                        body: widget.errorMessage!,
                      ),
                      const SizedBox(height: HayoooSpacing.md),
                    ],
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.min(
                            HayoooCardMetrics.width,
                            math.max(
                              HayoooCardMetrics.minDisplayWidth,
                              (constraints.maxHeight - HayoooSpacing.xs) *
                                  HayoooCardMetrics.aspectRatio,
                            ),
                          ),
                        ),
                        child: SecretCardDeck(
                          key: _deckKey,
                          peekContent: widget.peekContent,
                          onPeekStart: widget.onPeekStart,
                          onPeekEnd: widget.onPeekEnd,
                          playerName: widget.playerName,
                          isOpen: widget.isOpen,
                          revealedContent: widget.revealedContent,
                          onRevealCommitted: widget.onRevealCommitted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

enum _DealMenuAction { toggleSound, cancelRound }
