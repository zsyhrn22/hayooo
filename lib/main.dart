import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hayooo/app/providers.dart';
import 'package:hayooo/app/router.dart';
import 'package:hayooo/app/theme.dart';
import 'package:hayooo/core/copy/app_strings.dart';
import 'package:hayooo/core/ui/privacy_curtain.dart';
import 'package:hayooo/core/ui/tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('Uncaught platform error: $error\n$stack');
    }
    return true;
  };
  ErrorWidget.builder = (_) => const _HayoooFallbackError();
  unawaited(
    SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]),
  );
  runApp(const ProviderScope(child: HayoooApp()));
}

class _HayoooFallbackError extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    const colors = HayoooColors.dark;
    return ColoredBox(
      color: colors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(HayoooSpacing.xl),
          child: Text(
            AppStrings.sessionActionError,
            textAlign: TextAlign.center,
            style: HayoooTypography.body.copyWith(color: colors.onSurfaceMuted),
          ),
        ),
      ),
    );
  }
}

class HayoooApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HayoooApp> createState() => _HayoooAppState();
}

class _HayoooAppState extends ConsumerState<HayoooApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(appBootstrapProvider).initialize());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final lifecycle = ref.watch(lifecycleGuardProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: buildHayoooTheme(),
      routerConfig: router,
      builder: (context, child) => ListenableBuilder(
        listenable: lifecycle,
        builder: (context, _) => Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (child != null)
              ExcludeSemantics(
                excluding: lifecycle.showCurtain,
                child: IgnorePointer(
                  ignoring: lifecycle.showCurtain,
                  child: child,
                ),
              ),
            if (lifecycle.showCurtain)
              PrivacyCurtain(
                playerName: lifecycle.curtainPlayerName,
                onContinue: lifecycle.dismissCurtain,
              ),
          ],
        ),
      ),
    );
  }
}
