import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/application/entitlement_controller.dart';
import 'package:hayooo/features/premium/data/entitlement_cache.dart';

void main() {
  final verified = DateTime.utc(2026, 12, 25, 9);
  const token = 'fixture-token-must-never-appear';

  late FakeBillingGateway gateway;
  late FakeClock clock;
  late InMemoryEntitlementCacheStore cache;
  late EntitlementController controller;

  Future<void> start({
    Duration offlineMaxAge = const Duration(hours: 24),
  }) async {
    controller = EntitlementController(
      gateway: gateway,
      cache: cache,
      clock: clock,
      offlineMaxAge: offlineMaxAge,
    );
    addTearDown(controller.dispose);
    await controller.ready;
  }

  Future<void> seed({DateTime? expires, DateTime? maxSeen}) => cache.save(
    CachedEntitlement(
      status: EntitlementStatus.active,
      lastVerifiedUtc: verified,
      validUntilUtc: expires,
      maxSeenWallClockUtc: maxSeen ?? verified,
    ),
  );

  const purchase = BillingPurchase(
    productId: hayoooPremiumProductId,
    verificationToken: token,
    isPurchased: true,
    requiresComplete: true,
  );
  const restored = BillingPurchase(
    productId: hayoooPremiumProductId,
    verificationToken: token,
    isRestored: true,
  );

  setUp(() {
    gateway = FakeBillingGateway();
    addTearDown(gateway.close);
    clock = FakeClock(verified);
    cache = InMemoryEntitlementCacheStore();
  });

  test('a second price check shares the current loading request', () async {
    await start();
    final offers = Completer<List<BillingOffer>>();
    gateway.pendingOffers = offers;
    final first = controller.loadOffers();
    final second = controller.loadOffers();
    expect(controller.isOfferActionInProgress, isTrue);
    expect(second, same(first));
    offers.complete([]);
    await first;
    expect(controller.isOfferActionInProgress, isFalse);
    expect(gateway.offerRequests, 1);
    expect(controller.state.messageCode, 'billing_offers_unavailable');
  });

  test(
    'purchase saves a fingerprint before completing and deduplicates',
    () async {
      await start();
      gateway
        ..onComplete = (_) async {
          expect((await cache.load())?.status, EntitlementStatus.active);
        }
        ..emit([purchase, purchase]);
      await controller.loadOffers();
      expect(controller.state.unlockedAccessTiers, {'free', 'premium'});
      expect(gateway.completed, [purchase]);
      final saved = (await cache.load())!;
      expect(saved.tokenFingerprint, matches(r'^[a-f0-9]{64}$'));
      expect(saved.tokenFingerprint, isNot(token));

      clock.advance(const Duration(hours: 1));
      gateway.emit([purchase]);
      await controller.loadOffers();

      expect(gateway.completed, [purchase]);
      expect((await cache.load())?.lastVerifiedUtc, verified);
      expect(identical(await cache.load(), saved), isTrue);
    },
  );

  test(
    'failed completion can retry without extending the verification',
    () async {
      await start();
      gateway
        ..onComplete = (_) async {
          throw StateError(token);
        }
        ..emit([purchase]);
      await controller.loadOffers();
      expect(controller.state.isPremiumActive, isTrue);
      expect(gateway.completed, [purchase]);

      clock.advance(const Duration(minutes: 10));
      gateway
        ..onComplete = null
        ..emit([purchase, purchase]);
      await controller.loadOffers();

      expect(gateway.completed, [purchase, purchase]);
      expect((await cache.load())?.lastVerifiedUtc, verified);
    },
  );

  test('pending, unrelated, and empty-token purchases do not unlock', () async {
    await start();
    gateway.emit([
      const BillingPurchase(
        productId: hayoooPremiumProductId,
        verificationToken: token,
        isPending: true,
        isPurchased: true,
        requiresComplete: true,
      ),
      const BillingPurchase(
        productId: 'other',
        verificationToken: token,
        isPurchased: true,
        requiresComplete: true,
      ),
      const BillingPurchase(
        productId: hayoooPremiumProductId,
        verificationToken: '',
        isPurchased: true,
        requiresComplete: true,
      ),
    ]);
    await controller.loadOffers();

    expect(controller.state.unlockedAccessTiers, {'free'});
    expect(gateway.completed, isEmpty);
    expect(await cache.load(), isNull);
  });

  test('offline startup inside the 24h cap stays active', () async {
    await seed(expires: verified.add(const Duration(days: 10)));
    clock.advance(const Duration(hours: 23, minutes: 59));
    gateway.online = false;
    await start();

    expect(controller.state.status, EntitlementStatus.active);
    expect((await cache.load())?.lastVerifiedUtc, verified);
    expect((await cache.load())?.maxSeenWallClockUtc, clock.nowUtc());
  });

  test('the offline cap is exclusive and configurable', () async {
    await seed(expires: verified.add(const Duration(days: 10)));
    clock.advance(const Duration(hours: 3));
    gateway.online = false;
    await start(offlineMaxAge: const Duration(hours: 3));

    expect(controller.state.status, EntitlementStatus.expired);
    expect(controller.state.unlockedAccessTiers, {'free'});
  });

  test(
    'offline startup after 24h and before subscription expiry is free',
    () async {
      await seed(expires: verified.add(const Duration(days: 10)));
      clock.advance(const Duration(hours: 25));
      gateway.online = false;
      await start();

      expect(controller.state.status, EntitlementStatus.expired);
      expect(controller.state.unlockedAccessTiers, {'free'});
    },
  );

  test(
    'clock rollback beyond five minutes invalidates until an online check',
    () async {
      await seed(maxSeen: verified.add(const Duration(minutes: 6)));
      gateway.online = false;
      await start();
      expect(controller.state.unlockedAccessTiers, {'free'});
      expect(controller.state.messageCode, 'billing_clock_anomaly');
      expect((await cache.load())?.status, EntitlementStatus.expired);

      clock.advance(const Duration(minutes: 8));
      expect(controller.state.isPremiumActive, isFalse);

      gateway
        ..online = true
        ..snapshot = [restored];
      await controller.restore();
      expect(controller.state.status, EntitlementStatus.active);
      expect(controller.state.messageCode, isNull);
    },
  );

  test(
    'five minutes of wall drift stays inside the rollback tolerance',
    () async {
      await seed(maxSeen: verified.add(const Duration(minutes: 5)));
      gateway.online = false;
      await start();
      expect(controller.state.isPremiumActive, isTrue);
    },
  );

  test(
    'offline restore emits restoring then offlineError without a cache',
    () async {
      await start();
      final statuses = <EntitlementStatus>[];
      controller.addListener(() => statuses.add(controller.state.status));
      gateway.restoreError = StateError(token);

      await controller.restore();

      expect(statuses, [
        EntitlementStatus.restoring,
        EntitlementStatus.offlineError,
      ]);
      expect(controller.state.messageCode, 'billing_offline');
      expect(await cache.load(), isNull);
    },
  );

  test(
    'failed verification preserves cache without refreshing its age',
    () async {
      await seed();
      gateway.online = false;
      await start();
      clock.advance(const Duration(hours: 1));
      gateway
        ..online = true
        ..snapshot = [restored]
        ..restoreError = StateError(token)
        ..emitBeforeError = true;

      await controller.restore();

      expect(controller.state.status, EntitlementStatus.active);
      expect(controller.state.messageCode, 'billing_offline');
      expect((await cache.load())?.lastVerifiedUtc, verified);
    },
  );

  test(
    'authoritative empty restore revokes a valid local entitlement',
    () async {
      await seed();
      gateway.online = false;
      await start();
      expect(controller.state.isPremiumActive, isTrue);
      gateway.online = true;
      await controller.refresh();
      expect(controller.state.status, EntitlementStatus.expired);
      expect((await cache.load())?.status, EntitlementStatus.expired);
    },
  );

  test(
    'subscription expiry affects the next draw and preserves its snapshot',
    () async {
      await seed(expires: verified.add(const Duration(minutes: 2)));
      gateway.online = false;
      await start();

      final inProgress = controller.stateForNextDraw().unlockedAccessTiers;
      clock.advance(const Duration(minutes: 2));

      expect(controller.stateForNextDraw().unlockedAccessTiers, {'free'});
      expect(inProgress, {'free', 'premium'});
    },
  );

  test(
    'elapsed time enforces expiry through tolerated wall-clock drift',
    () async {
      await seed(expires: verified.add(const Duration(minutes: 2)));
      gateway.online = false;
      await start();
      clock.elapsedTime += const Duration(minutes: 2);
      expect(controller.stateForNextDraw().isPremiumActive, isFalse);
    },
  );

  test('an older callback cannot replace a newer verified purchase', () async {
    await start();
    gateway.emit([purchase]);
    await controller.loadOffers();
    clock.advance(const Duration(hours: 1));

    const replacement = BillingPurchase(
      productId: hayoooPremiumProductId,
      verificationToken: 'replacement-token',
      isPurchased: true,
    );
    gateway.emit([replacement]);
    await controller.loadOffers();
    final latest = await cache.load();

    clock.advance(const Duration(hours: 1));
    gateway.emit([purchase]);
    await controller.loadOffers();

    expect(await cache.load(), same(latest));
    expect(gateway.completed, [purchase]);
  });

  test('purchase toString never reveals the purchase token', () {
    expect(purchase.toString(), isNot(contains(token)));
  });
}

final class FakeClock implements Clock {
  new(this.wall);

  DateTime wall;
  Duration elapsedTime = Duration.zero;

  void advance(Duration duration) {
    wall = wall.add(duration);
    elapsedTime += duration;
  }

  @override
  Duration elapsed() => elapsedTime;

  @override
  DateTime nowUtc() => wall;
}

final class FakeBillingGateway implements BillingGateway {
  final _purchases = StreamController<List<BillingPurchase>>.broadcast(
    sync: true,
  );
  final completed = <BillingPurchase>[];
  List<BillingPurchase> snapshot = const [];
  bool online = true;
  Error? restoreError;
  bool emitBeforeError = false;
  Future<void> Function(BillingPurchase)? onComplete;
  Completer<List<BillingOffer>>? pendingOffers;
  int offerRequests = 0;

  void emit(List<BillingPurchase> purchases) => _purchases.add(purchases);
  Future<void> close() => _purchases.close();

  @override
  Stream<List<BillingPurchase>> get updates => _purchases.stream;

  @override
  Future<bool> isAvailable() async => online;

  @override
  Future<List<BillingOffer>> loadOffers(Set<String> productIds) async {
    offerRequests++;
    return await pendingOffers?.future ?? [];
  }

  @override
  Future<void> buy(BillingOffer offer) async {}

  @override
  Future<void> restore() async {
    final error = restoreError;
    if (error == null || emitBeforeError) emit(snapshot);
    if (error != null) throw error;
  }

  @override
  Future<void> complete(BillingPurchase purchase) async {
    completed.add(purchase);
    await onComplete?.call(purchase);
  }

  @override
  Future<void> openManageSubscriptions() async {}
}
