import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/hayooo_widgets.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Minimal boot splash (`P01`) showing only the sculpted Hayooo lockup on the
/// dark `#0A0A0A` surface without tagline clutter.
class SplashScreen extends StatefulWidget {
  const new({super.key, this.errorMessage, this.onRetry});

  /// Shown only when first-install word bank initialization fails.
  final String? errorMessage;

  /// Invoked when the user retries a failed bootstrap.
  final VoidCallback? onRetry;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: HayoooMotion.reveal,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: HayoooMotion.decelerateCurve,
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(curved);
    _scale = Tween<double>(begin: 0.94, end: 1).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final duration = HayoooMotion.resolve(context, HayoooMotion.reveal);
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.duration = duration;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.hayoooColors;
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.trim().isNotEmpty;

    return HayoooScaffold(
      backgroundColor: colors.background,
      body: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: HayoooOrnamentFrame.standardWidth,
                ),
                child: const AspectRatio(
                  aspectRatio: HayoooOrnamentFrame.standardAspectRatio,
                  child: HayoooOrnamentFrame(opacity: 0.22),
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: HayoooSpacing.xxl),
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const HayoooSvg(
                        AppAssets.brandLockup,
                        width: 220,
                        semanticsLabel: AppStrings.appName,
                      ),
                      if (hasError) ...<Widget>[
                        const SizedBox(height: HayoooSpacing.xxl),
                        HayoooStatusBanner(
                          tone: HayoooStatusTone.error,
                          body: widget.errorMessage!,
                        ),
                        if (widget.onRetry != null) ...<Widget>[
                          const SizedBox(height: HayoooSpacing.md),
                          HayoooPrimaryButton(
                            label: AppStrings.retry,
                            onPressed: widget.onRetry,
                          ),
                        ],
                      ] else ...<Widget>[
                        const SizedBox(height: HayoooSpacing.xxl),
                        Semantics(
                          label: AppStrings.loading,
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.rose,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
