import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hayooo/app/bootstrap.dart';
import 'package:hayooo/app/lifecycle.dart';
import 'package:hayooo/core/audio/sound_engine.dart';
import 'package:hayooo/core/privacy/android_privacy_shield.dart';
import 'package:hayooo/core/privacy/privacy_shield.dart';
import 'package:hayooo/core/storage/database.dart';
import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/game/application/round_controller.dart';
import 'package:hayooo/features/game/application/session_store.dart';
import 'package:hayooo/features/game/application/word_bank_repository.dart';
import 'package:hayooo/features/game/data/asset_json_word_bank.dart';
import 'package:hayooo/features/game/data/drift_session_store.dart';
import 'package:hayooo/features/game/data/secure_random.dart';
import 'package:hayooo/features/game/domain/random_source.dart';
import 'package:hayooo/features/game/domain/round_engine.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/application/entitlement_controller.dart';
import 'package:hayooo/features/premium/data/entitlement_cache.dart';
import 'package:hayooo/features/premium/data/play_billing_gateway.dart';
import 'package:hayooo/features/setup/application/setup_controller.dart';
import 'package:hayooo/features/setup/application/setup_state.dart';

final databaseProvider = Provider<HayoooDatabase>((ref) {
  final db = HayoooDatabase();
  ref.onDispose(() => unawaited(db.close()));
  return db;
});

final driftSessionStoreProvider = Provider<DriftSessionStore>((ref) {
  return DriftSessionStore(ref.watch(databaseProvider));
});

final sessionStoreProvider = Provider<SessionStore>((ref) {
  return ref.watch(driftSessionStoreProvider);
});

final assetWordBankProvider = Provider<WordBankRepository>((ref) {
  return AssetJsonWordBank();
});

final clockProvider = Provider<Clock>((ref) => SystemClock());

final randomSourceProvider = Provider<RandomSource>((ref) => SecureRandom());

final roundEngineProvider = Provider<RoundEngine>((ref) {
  return RoundEngine(ref.watch(randomSourceProvider));
});

final privacyShieldProvider = Provider<PrivacyShield>((ref) {
  return const AndroidPrivacyShield();
});

final soundEngineProvider = Provider<SoundEngine>((ref) {
  return const AndroidSoundEngine();
});

final soundControllerProvider = Provider<SoundController>((ref) {
  final controller = SoundController(ref.watch(soundEngineProvider));
  ref.onDispose(controller.dispose);
  return controller;
});

final billingGatewayProvider = Provider<BillingGateway>((ref) {
  return PlayBillingGateway();
});

final entitlementCacheProvider = Provider<EntitlementCacheStore>((ref) {
  return SecureEntitlementCacheStore();
});

final entitlementControllerProvider = Provider<EntitlementController>((ref) {
  final controller = EntitlementController(
    gateway: ref.watch(billingGatewayProvider),
    cache: ref.watch(entitlementCacheProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

final roundControllerProvider = Provider<RoundController>((ref) {
  final controller = RoundController(
    engine: ref.watch(roundEngineProvider),
    store: ref.watch(sessionStoreProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

final setupControllerProvider = Provider<SetupController>((ref) {
  final controller = SetupController(
    initialState: SetupState.fromPlayers(const []),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

final appBootstrapProvider = Provider<AppBootstrapController>((ref) {
  final controller = AppBootstrapController(
    sessionStore: ref.watch(sessionStoreProvider),
    wordBankAsset: ref.watch(assetWordBankProvider),
    roundController: ref.watch(roundControllerProvider),
    setupController: ref.watch(setupControllerProvider),
    entitlementController: ref.watch(entitlementControllerProvider),
    savedWordBank: ref.watch(driftSessionStoreProvider),
    syncWordBank: (bundle) =>
        ref.read(driftSessionStoreProvider).syncBank(bundle),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

final routeLocationProvider = Provider<RouteLocationTracker>((ref) {
  return RouteLocationTracker();
});

final lifecycleGuardProvider = Provider<HayoooLifecycleGuard>((ref) {
  final tracker = ref.watch(routeLocationProvider);
  final guard = HayoooLifecycleGuard(
    privacyShield: ref.watch(privacyShieldProvider),
    roundController: ref.watch(roundControllerProvider),
    isPremiumRoute: () => tracker.current.startsWith('/premium'),
    isDealRoute: () => tracker.current == '/round/deal',
    onPauseChanged: (paused) =>
        ref.read(soundControllerProvider).setAppPaused(paused: paused),
  );
  ref.onDispose(guard.dispose);
  return guard;
});

/// Mutable location tracker read by [HayoooLifecycleGuard] without coupling to
/// `BuildContext` or `GoRouter`.
class RouteLocationTracker {
  String current = '/splash';
}
