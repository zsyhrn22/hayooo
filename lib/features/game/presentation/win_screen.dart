import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Victory moment splash variants (`P35` Jester, `W01`-`W04` team wins).
enum WinMoment { jester, mortal, vampire, phantom, reaper }

/// Winner announcement splash (`P35`, `W01`-`W04`).
///
/// Strictly omits hardcoded scores and active-player identities until the
/// player proceeds to `roundResult`.
class WinScreen extends StatelessWidget {
  const new({required this.moment, required this.onViewResult, super.key});

  final WinMoment moment;
  final VoidCallback onViewResult;

  (String roleSlug, String illustration, String headline, String body)
  get _content => switch (moment) {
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
          onPressed: onViewResult,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.lg),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: HayoooMotion.resolve(
                context,
                const Duration(milliseconds: 360),
              ),
              curve: HayoooMotion.decelerateCurve,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 16 * (1 - t)),
                  child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
                ),
              ),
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
                    ExcludeSemantics(
                      child: SizedBox(
                        height: 248,
                        child: Image.asset(illustration),
                      ),
                    ),
                    const SizedBox(height: HayoooSpacing.lg),
                    HayoooSvg(
                      AppAssets.roleIcon(roleSlug),
                      size: 32,
                      color: accent,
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
                      style: text.body.copyWith(color: colors.onSurfaceMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
