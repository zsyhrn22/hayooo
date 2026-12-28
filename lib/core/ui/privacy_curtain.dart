import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen privacy overlay (`P06`) shown when the app moves to background
/// during sensitive deal phases.
///
/// Renders zero secret words, roles, or categories.
class PrivacyCurtain extends StatelessWidget {
  const new({
    required this.onContinue,
    super.key,
    this.playerName,
    this.ctaLabel = defaultCtaLabel,
  });

  static const String defaultCtaLabel = 'Lanjutkan buka kartu';

  /// Active player's display name, if known. Never pass secret words or roles.
  final String? playerName;

  /// Invoked when the player explicitly dismisses the curtain to resume.
  final VoidCallback onContinue;

  /// Primary button label.
  final String ctaLabel;

  String get _resolvedTitle {
    final trimmed = playerName?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AppStrings.privacyCurtainTitle;
    }
    return 'Kartu $trimmed ditutup';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final text = context.hayoooText;

    return PopScope(
      canPop: false,
      child: Semantics(
        liveRegion: true,
        namesRoute: true,
        label: _resolvedTitle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onContinue,
          child: HayoooScaffold(
            backgroundColor: colors.background,
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.xl),
                child: HayoooOrnamentFrame(
                  opacity: 0.75,
                  padding: const EdgeInsets.symmetric(
                    horizontal: HayoooSpacing.xl,
                    vertical: HayoooSpacing.xxl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      ExcludeSemantics(
                        child: Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.surfaceRaised,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.rose),
                          ),
                          child: HayoooSvg(
                            AppAssets.icEyeOff,
                            size: 32,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: HayoooSpacing.xl),
                      Text(
                        _resolvedTitle,
                        textAlign: TextAlign.center,
                        style: text.headline,
                      ),
                      const SizedBox(height: HayoooSpacing.sm),
                      Text(
                        AppStrings.privacyCurtainBody,
                        textAlign: TextAlign.center,
                        style: text.body.copyWith(color: colors.onSurfaceMuted),
                      ),
                      const SizedBox(height: HayoooSpacing.xxl),
                      HayoooPrimaryButton(
                        label: ctaLabel,
                        onPressed: onContinue,
                      ),
                    ],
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
