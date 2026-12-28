import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_components.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Victory moment splash variants (`P35` Jester, `W01`-`W04` team wins).
enum WinMoment { jester, mortal, vampire, phantom, reaper }

/// Winner announcement splash (`P35`, `W01`-`W04`).
///
/// Strictly omits hardcoded scores and active-player identities until the
/// player proceeds to `roundResult`.
class WinScreen extends StatefulWidget {
  const new({required this.moment, required this.onViewResult, super.key});

  final WinMoment moment;
  final VoidCallback onViewResult;

  @override
  State<WinScreen> createState() => _WinScreenState();
}

class _WinScreenState extends State<WinScreen>
    with SingleTickerProviderStateMixin {
  static const _entranceDuration = Duration(milliseconds: 360);

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _entranceDuration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: HayoooMotion.decelerateCurve,
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: 0.94, end: 1).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final duration = HayoooMotion.resolve(context, _entranceDuration);
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller
        ..duration = duration
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  (String roleSlug, String illustration, String headline, String body)
  get _content => switch (widget.moment) {
    WinMoment.jester => (
      'jester',
      AppAssets.illusJesterWin,
      AppStrings.jesterWinTitle,
      AppStrings.jesterWinBody,
    ),
    WinMoment.mortal => (
      'mortal',
      AppAssets.illusMortalWin,
      AppStrings.winMortalHeadline,
      AppStrings.winMortalBody,
    ),
    WinMoment.vampire => (
      'vampire',
      AppAssets.illusVampireWin,
      AppStrings.winVampireHeadline,
      AppStrings.winVampireBody,
    ),
    WinMoment.phantom => (
      'phantom',
      AppAssets.illusPhantomWin,
      AppStrings.winPhantomHeadline,
      AppStrings.winPhantomBody,
    ),
    WinMoment.reaper => (
      'reaper',
      AppAssets.illusReaperWin,
      AppStrings.winReaperHeadline,
      AppStrings.winReaperBody,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;
    final (roleSlug, illustration, headline, body) = _content;
    final accent = HayoooRoleColor.fromSlug(colors, roleSlug);

    return PopScope(
      canPop: false,
      child: HayoooScaffold(
        bottomBar: HayoooPrimaryButton(
          label: AppStrings.viewRoundResultCta,
          onPressed: widget.onViewResult,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.lg),
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: ScaleTransition(
                  scale: _scale,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        radius: 0.68,
                        colors: [
                          accent.withValues(alpha: 0.16),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        HayoooAssetImage(illustration, height: 248),
                        const SizedBox(height: HayoooSpacing.lg),
                        HayoooIconMedallion(
                          iconAsset: AppAssets.roleIcon(roleSlug),
                          size: 52,
                          iconSize: 26,
                          accentColor: accent,
                          showSeal: true,
                        ),
                        const SizedBox(height: HayoooSpacing.sm),
                        Text(
                          headline,
                          textAlign: TextAlign.center,
                          style: text.reveal.copyWith(color: accent),
                        ),
                        const SizedBox(height: HayoooSpacing.sm),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: text.body.copyWith(
                            color: colors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
