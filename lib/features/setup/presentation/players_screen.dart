import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:material_ui/material_ui.dart';

/// Player roster setup screen (`P07` and `P08`).
///
/// Allows editing down to zero players and shows a quiet helper below when
/// fewer than 3 players remain.
class PlayersScreen extends StatefulWidget {
  const new({
    required this.players,
    required this.onAddPlayer,
    required this.onRenamePlayer,
    required this.onRemovePlayer,
    required this.onReorderPlayer,
    required this.onBack,
    required this.onNext,
    super.key,
  });

  final List<Player> players;
  final String? Function(String name) onAddPlayer;
  final String? Function(String id, String name) onRenamePlayer;
  final ValueChanged<String> onRemovePlayer;
  final void Function(int oldIndex, int newIndex) onReorderPlayer;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  String? _inputError;

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _handleAdd() {
    final error = widget.onAddPlayer(_nameController.text);
    if (error != null) {
      setState(() => _inputError = error);
      return;
    }
    _nameController.clear();
    setState(() => _inputError = null);
    _nameFocusNode.requestFocus();
  }

  Future<void> _openEditSheet(Player player) async {
    final updated = await showHayoooSheet<bool>(
      context: context,
      builder: (sheetContext) => _EditPlayerSheet(
        initialName: player.name,
        onSave: (name) => widget.onRenamePlayer(player.id, name),
      ),
    );
    if (updated == true && mounted) {
      setState(() => _inputError = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final canAdd = _nameController.text.trim().isNotEmpty;
    final canProceed = widget.players.length >= 3;

    return HayoooScaffold(
      topBar: HayoooTopBar(
        title: AppStrings.setupPlayersTitle,
        stepLabel: '1 / 3',
        onBack: widget.onBack,
      ),
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (!canProceed) ...<Widget>[
            Text(
              AppStrings.setupPlayersMinHelper,
              textAlign: TextAlign.center,
              style: text.caption.copyWith(color: colors.onSurfaceMuted),
            ),
            const SizedBox(height: HayoooSpacing.xs),
          ],
          HayoooPrimaryButton(
            label: AppStrings.next,
            onPressed: canProceed ? widget.onNext : null,
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  AppStrings.setupPlayersSubtitle,
                  style: text.body.copyWith(color: colors.onSurfaceMuted),
                ),
                const SizedBox(height: HayoooSpacing.md),
                Text(
                  AppStrings.playerNameLabel,
                  style: text.label.copyWith(color: colors.onSurface),
                ),
                const SizedBox(height: HayoooSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: HayoooTextField(
                        controller: _nameController,
                        focusNode: _nameFocusNode,
                        hintText: AppStrings.playerNameHint,
                        errorText: _inputError,
                        maxLength: 24,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) {
                          setState(() {
                            if (_inputError != null) {
                              _inputError = null;
                            }
                          });
                        },
                        onSubmitted: (_) {
                          if (canAdd) {
                            _handleAdd();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: HayoooSpacing.xs),
                    HayoooSelectableTile(
                      onTap: canAdd ? _handleAdd : null,
                      enabled: canAdd,
                      borderRadius: HayoooRadius.control,
                      padding: EdgeInsets.zero,
                      color: colors.primary,
                      borderColor: colors.primary,
                      minWidth: HayoooSpacing.inputMinHeight,
                      minHeight: HayoooSpacing.inputMinHeight,
                      alignment: Alignment.center,
                      semanticsLabel: AppStrings.addPlayerSemantics,
                      excludeChildSemantics: true,
                      child: HayoooSvg(
                        AppAssets.icAdd,
                        size: 24,
                        color: canAdd
                            ? colors.onPrimary
                            : colors.onSurfaceMuted.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HayoooSpacing.lg),
                Row(
                  children: <Widget>[
                    HayoooSvg(
                      AppAssets.icPlayers,
                      size: 18,
                      color: colors.onSurfaceMuted,
                    ),
                    const SizedBox(width: HayoooSpacing.xs),
                    Expanded(
                      child: Text(
                        AppStrings.playerCountLabel(widget.players.length),
                        style: text.label.copyWith(color: colors.onSurface),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HayoooSpacing.xs),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: HayoooSpacing.xs),
            sliver: SliverReorderableList(
              itemCount: widget.players.length,
              onReorderItem: widget.onReorderPlayer,
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.surfaceRaised,
                    shape: HayoooCardShape(
                      notchRadius: HayoooCardMetrics.notchRow,
                      side: BorderSide(
                        color: colors.rose.withValues(alpha: 0.75),
                      ),
                    ),
                    shadows: <BoxShadow>[
                      BoxShadow(
                        color: colors.scrim,
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: child,
                ),
              ),
              itemBuilder: (context, index) {
                final player = widget.players[index];
                return Padding(
                  key: ValueKey<String>(player.id),
                  padding: const EdgeInsets.only(bottom: HayoooSpacing.xs),
                  child: _PlayerRosterRow(
                    index: index,
                    player: player,
                    onEdit: () => _openEditSheet(player),
                    onRemove: () => widget.onRemovePlayer(player.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerRosterRow extends StatelessWidget {
  const new({
    required this.index,
    required this.player,
    required this.onEdit,
    required this.onRemove,
  });

  final int index;
  final Player player;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: HayoooSpacing.inputMinHeight,
      ),
      child: HayoooPrintPanel(
        padding: EdgeInsets.zero,
        notchRadius: HayoooCardMetrics.notchRow,
        child: Row(
          children: <Widget>[
            ReorderableDragStartListener(
              index: index,
              child: Semantics(
                label: '${AppStrings.reorderPlayerSemantics} ${player.name}',
                child: SizedBox(
                  width: HayoooSpacing.minTouchTarget,
                  height: HayoooSpacing.minTouchTarget,
                  child: Center(
                    child: HayoooSvg(
                      AppAssets.icReorder,
                      size: 20,
                      color: colors.onSurfaceMuted,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceRaised,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${index + 1}',
                style: text.caption.tabular.copyWith(
                  color: colors.onSurfaceMuted,
                ),
              ),
            ),
            const SizedBox(width: HayoooSpacing.xs),
            Expanded(
              child: Text(
                player.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyStrong.copyWith(color: colors.onSurface),
              ),
            ),
            IconButton(
              onPressed: onEdit,
              tooltip: '${AppStrings.editPlayerTitle} ${player.name}',
              constraints: const BoxConstraints(
                minWidth: HayoooSpacing.minTouchTarget,
                minHeight: HayoooSpacing.minTouchTarget,
              ),
              icon: HayoooSvg(
                AppAssets.icEdit,
                size: 20,
                color: colors.onSurfaceMuted,
              ),
            ),
            const SizedBox(width: HayoooSpacing.xxs),
            IconButton(
              onPressed: onRemove,
              tooltip: '${AppStrings.removePlayerSemantics} ${player.name}',
              constraints: const BoxConstraints(
                minWidth: HayoooSpacing.minTouchTarget,
                minHeight: HayoooSpacing.minTouchTarget,
              ),
              style: ButtonStyle(
                iconColor: WidgetStateProperty.resolveWith<Color>((states) {
                  if (states.contains(WidgetState.pressed) ||
                      states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.focused)) {
                    return colors.onErrorContainer;
                  }
                  return colors.onSurfaceMuted;
                }),
              ),
              icon: Builder(
                builder: (iconContext) => HayoooSvg(
                  AppAssets.icClose,
                  size: 20,
                  color:
                      IconTheme.of(iconContext).color ?? colors.onSurfaceMuted,
                ),
              ),
            ),
            const SizedBox(width: HayoooSpacing.xxs),
          ],
        ),
      ),
    );
  }
}

class _EditPlayerSheet extends StatefulWidget {
  const new({required this.initialName, required this.onSave});

  final String initialName;
  final String? Function(String name) onSave;

  @override
  State<_EditPlayerSheet> createState() => _EditPlayerSheetState();
}

class _EditPlayerSheetState extends State<_EditPlayerSheet> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final error = widget.onSave(_controller.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final text = context.hayoooText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(AppStrings.editPlayerTitle, style: text.title),
        const SizedBox(height: HayoooSpacing.md),
        HayoooTextField(
          controller: _controller,
          label: AppStrings.playerNameLabel,
          errorText: _error,
          maxLength: 24,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_error != null) {
              setState(() => _error = null);
            }
          },
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: HayoooSpacing.lg),
        HayoooPrimaryButton(label: AppStrings.save, onPressed: _save),
        const SizedBox(height: HayoooSpacing.xs),
        HayoooOutlinedButton(
          label: AppStrings.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
