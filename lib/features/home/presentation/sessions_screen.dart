import 'dart:async';

import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:material_ui/material_ui.dart';

class SessionsScreen extends StatefulWidget {
  const new({
    required this.store,
    required this.changeSession,
    required this.onResume,
    required this.onBack,
    this.onViewScore,
    super.key,
  });

  final SessionStore store;
  final Future<void> Function(Future<void> Function()) changeSession;
  final VoidCallback onResume;
  final VoidCallback onBack;
  final ValueChanged<String>? onViewScore;

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  late Future<List<SessionItem>> _sessions = widget.store.listSessions();
  bool _busy = false;

  void _reload() => setState(() => _sessions = widget.store.listSessions());

  String _title(SessionItem item) =>
      item.title.isEmpty ? AppStrings.sessionUntitled : item.title;

  Future<void> _run(
    Future<void> Function() action, {
    bool resume = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      if (resume) {
        widget.onResume();
      } else {
        _reload();
      }
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.sessionActionError)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([SessionItem? item]) async {
    if (_busy) return;
    final title = await showHayoooSheet<String>(
      context: context,
      builder: (_) => _SessionNameForm(initial: item?.title),
    );
    if (!mounted || title == null) return;
    if (item == null) {
      await _run(
        () => widget.changeSession(() => widget.store.createSession(title)),
        resume: true,
      );
    } else {
      await _run(
        () => widget.changeSession(
          () => widget.store.renameSession(item.id, title),
        ),
      );
    }
  }

  Future<void> _delete(SessionItem item) async {
    final confirmed = await showHayoooConfirmSheet(
      context: context,
      title: AppStrings.sessionDeleteTitle(_title(item)),
      body: AppStrings.sessionDeleteBody,
      confirmLabel: AppStrings.sessionDelete,
      confirmIconAsset: AppAssets.icClose,
    );
    if (!mounted || !confirmed) return;
    await _run(
      () => widget.changeSession(() => widget.store.deleteSession(item.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return HayoooScaffold(
      topBar: HayoooTopBar(
        title: AppStrings.sessionsTitle,
        onBack: widget.onBack,
      ),
      bottomBar: HayoooPrimaryButton(
        label: AppStrings.sessionCreate,
        iconAsset: AppAssets.icAdd,
        onPressed: _busy ? null : () => unawaited(_edit()),
      ),
      body: FutureBuilder<List<SessionItem>>(
        future: _sessions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const HayoooStatusBanner(
                      tone: HayoooStatusTone.error,
                      body: AppStrings.sessionActionError,
                    ),
                    const SizedBox(height: HayoooSpacing.md),
                    HayoooOutlinedButton(
                      label: AppStrings.retry,
                      onPressed: _reload,
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const HayoooIconMedallion(
                      iconAsset: AppAssets.icCards,
                      showSeal: true,
                    ),
                    const SizedBox(height: HayoooSpacing.md),
                    Text(
                      AppStrings.sessionsEmpty,
                      style: text.title,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: HayoooSpacing.xs),
                    Text(
                      AppStrings.sessionsEmptyBody,
                      style: text.body.copyWith(color: colors.onSurfaceMuted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.only(top: HayoooSpacing.xs),
            itemCount: items.length + 1,
            separatorBuilder: (_, _) =>
                const SizedBox(height: HayoooSpacing.sm),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  AppStrings.sessionsCountLabel(items.length),
                  style: text.label.tabular.copyWith(
                    color: colors.onSurfaceMuted,
                  ),
                );
              }
              final item = items[index - 1];
              final title = _title(item);
              final detail = [
                if (item.isCurrent) AppStrings.sessionCurrent,
                if (item.hasRound) AppStrings.sessionRoundPending,
                AppStrings.playerCountLabel(item.playerCount),
                AppStrings.completedRoundsLabel(item.completedRounds),
              ].join(' · ');

              return HayoooPrintPanel(
                padding: EdgeInsets.zero,
                backgroundColor: item.isCurrent
                    ? colors.surfaceRaised
                    : colors.surface,
                borderColor: item.isCurrent
                    ? colors.rose.withValues(alpha: 0.65)
                    : colors.divider,
                doubleLine: item.isCurrent,
                innerLineColor: item.isCurrent
                    ? colors.rose.withValues(alpha: 0.25)
                    : null,
                showDiamonds: item.isCurrent,
                diamondColor: colors.rose.withValues(alpha: 0.6),
                child: Material(
                  color: Colors.transparent,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: InkWell(
                          onTap: _busy
                              ? null
                              : () => unawaited(
                                  _run(
                                    () => widget.changeSession(
                                      () => widget.store.selectSession(item.id),
                                    ),
                                    resume: true,
                                  ),
                                ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              HayoooSpacing.md,
                              HayoooSpacing.md,
                              HayoooSpacing.xs,
                              HayoooSpacing.md,
                            ),
                            child: Row(
                              children: <Widget>[
                                HayoooIconMedallion(
                                  iconAsset: AppAssets.icCards,
                                  size: 36,
                                  iconSize: 18,
                                  accentColor: item.isCurrent
                                      ? colors.rose
                                      : colors.outline,
                                  iconColor: item.isCurrent
                                      ? colors.rose
                                      : colors.onSurfaceMuted,
                                  backgroundColor: item.isCurrent
                                      ? colors.surfaceOverlay
                                      : colors.surfaceRaised,
                                ),
                                const SizedBox(width: HayoooSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        title,
                                        style: text.bodyStrong,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: HayoooSpacing.xxs),
                                      Text(
                                        detail,
                                        style: text.label.tabular.copyWith(
                                          color: colors.onSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<_SessionAction>(
                        tooltip: AppStrings.sessionOptions(title),
                        enabled: !_busy,
                        icon: HayoooSvg(
                          AppAssets.icMoreVert,
                          size: 24,
                          color: colors.onSurface,
                        ),
                        onSelected: (action) {
                          switch (action) {
                            case _SessionAction.viewScore:
                              widget.onViewScore?.call(item.id);
                            case _SessionAction.rename:
                              unawaited(_edit(item));
                            case _SessionAction.delete:
                              unawaited(_delete(item));
                          }
                        },
                        itemBuilder: (_) => <PopupMenuEntry<_SessionAction>>[
                          if (widget.onViewScore != null &&
                              !(item.isCurrent && item.hasRound))
                            const PopupMenuItem<_SessionAction>(
                              value: _SessionAction.viewScore,
                              child: Text(AppStrings.sessionViewScore),
                            ),
                          const PopupMenuItem<_SessionAction>(
                            value: _SessionAction.rename,
                            child: Text(AppStrings.sessionRename),
                          ),
                          const PopupMenuItem<_SessionAction>(
                            value: _SessionAction.delete,
                            child: HayoooPopupDestructiveText(
                              AppStrings.sessionDelete,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: HayoooSpacing.xxs),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

enum _SessionAction { viewScore, rename, delete }

class _SessionNameForm extends StatefulWidget {
  const new({this.initial});
  final String? initial;

  @override
  State<_SessionNameForm> createState() => _SessionNameFormState();
}

class _SessionNameFormState extends State<_SessionNameForm> {
  late final _name = TextEditingController(text: widget.initial);
  String? _error;

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = AppStrings.sessionNameError);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        widget.initial == null
            ? AppStrings.sessionCreate
            : AppStrings.sessionRename,
        style: context.hayoooText.title,
      ),
      const SizedBox(height: HayoooSpacing.md),
      HayoooTextField(
        label: AppStrings.sessionName,
        hintText: AppStrings.sessionNameHint,
        maxLength: 40,
        autofocus: true,
        controller: _name,
        errorText: _error,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _save(),
      ),
      const SizedBox(height: HayoooSpacing.md),
      HayoooPrimaryButton(label: AppStrings.save, onPressed: _save),
      const SizedBox(height: HayoooSpacing.xs),
      HayoooOutlinedButton(
        label: AppStrings.cancel,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  );
}
