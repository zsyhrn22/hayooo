import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/data/entitlement_cache.dart';

void main() {
  const storage = FlutterSecureStorage();
  const storageKey = 'entitlement_cache';
  final verified = DateTime.utc(2026, 12, 25);
  final fingerprint = List.filled(32, 'a1').join();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('secure cache serializes only the minimum UTC metadata', () async {
    final store = SecureEntitlementCacheStore(storage: storage);
    await store.save(
      CachedEntitlement(
        status: EntitlementStatus.active,
        lastVerifiedUtc: verified,
        maxSeenWallClockUtc: verified,
        tokenFingerprint: fingerprint,
      ),
    );
    final encoded = (await storage.read(key: storageKey))!;
    expect(jsonDecode(encoded), {
      'status': 'active',
      'lastVerifiedUtc': verified.toIso8601String(),
      'maxSeenWallClockUtc': verified.toIso8601String(),
      'tokenFingerprint': fingerprint,
    });
    expect((await store.load())?.lastVerifiedUtc, verified);
    expect((await store.load())?.tokenFingerprint, fingerprint);

    await store.clear();
    expect(await store.load(), isNull);
  });

  test('valid cache requires an online check after a reboot', () async {
    var bootCount = 7;
    final store = SecureEntitlementCacheStore(
      storage: storage,
      readBootCount: () => bootCount,
    );
    await store.save(
      CachedEntitlement(
        status: EntitlementStatus.active,
        lastVerifiedUtc: verified,
      ),
    );

    expect((await store.load())?.status, EntitlementStatus.active);
    bootCount += 1;
    expect((await store.load())?.status, EntitlementStatus.expired);
  });

  test('offline checkpoints preserve device uptime at verification', () async {
    var elapsedMillis = const Duration(hours: 1).inMilliseconds;
    SecureEntitlementCacheStore openStore() => SecureEntitlementCacheStore(
      storage: storage,
      readBootCount: () => 7,
      readElapsedRealtimeMillis: () => elapsedMillis,
    );

    final first = openStore();
    await first.save(
      CachedEntitlement(
        status: EntitlementStatus.active,
        lastVerifiedUtc: verified,
      ),
    );
    elapsedMillis += const Duration(hours: 23).inMilliseconds;
    final again = openStore();
    expect(
      (await again.load())?.earliestNowUtc,
      verified.add(const Duration(hours: 23)),
    );
    await again.save(
      CachedEntitlement(
        status: EntitlementStatus.active,
        lastVerifiedUtc: verified,
        maxSeenWallClockUtc: verified.add(const Duration(hours: 22)),
      ),
    );
    elapsedMillis += const Duration(hours: 1).inMilliseconds;

    expect(
      (await openStore().load())?.earliestNowUtc,
      verified.add(const Duration(hours: 24)),
    );
  });

  test(
    'corrupt cache and raw token in fingerprint field fail closed',
    () async {
      final store = SecureEntitlementCacheStore(storage: storage);
      await storage.write(key: storageKey, value: 'invalid JSON');
      expect(await store.load(), isNull);
      await expectLater(
        store.save(
          const CachedEntitlement(
            status: EntitlementStatus.active,
            tokenFingerprint: 'raw-secret-token',
          ),
        ),
        throwsStateError,
      );
      expect(await store.load(), isNull);
    },
  );
}
