import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/data/android_billing_support.dart';

final class CachedEntitlement {
  const new({
    required this.status,
    this.validUntilUtc,
    this.lastVerifiedUtc,
    this.maxSeenWallClockUtc,
    this.tokenFingerprint,
    this.earliestNowUtc,
  });

  final EntitlementStatus status;
  final DateTime? validUntilUtc;
  final DateTime? lastVerifiedUtc;
  final DateTime? maxSeenWallClockUtc;

  /// SHA-256 of the token, used to recognize duplicate callbacks.
  final String? tokenFingerprint;

  /// A lower bound on the current time projected from Android's elapsed clock.
  final DateTime? earliestNowUtc;
}

abstract interface class EntitlementCacheStore {
  Future<CachedEntitlement?> load();
  Future<void> save(CachedEntitlement entitlement);
  Future<void> clear();
}

final class SecureEntitlementCacheStore implements EntitlementCacheStore {
  new({
    FlutterSecureStorage? storage,
    int? Function()? readBootCount,
    int? Function()? readElapsedRealtimeMillis,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _readBootCount =
           readBootCount ?? (Platform.isAndroid ? readAndroidBootCount : null),
       _readElapsedRealtimeMillis =
           readElapsedRealtimeMillis ??
           (Platform.isAndroid ? readAndroidElapsedRealtimeMillis : null);

  static const _key = 'entitlement_cache';
  static final _sha256 = RegExp(r'^[a-f0-9]{64}$');

  final FlutterSecureStorage _storage;
  final int? Function()? _readBootCount;
  final int? Function()? _readElapsedRealtimeMillis;
  (DateTime, int?)? _elapsedAnchor;

  @override
  Future<CachedEntitlement?> load() async {
    _elapsedAnchor = null;
    final json = await _storage.read(key: _key);
    if (json == null) return null;

    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      final persistedStatus = EntitlementStatus.values.byName(
        data['status'] as String,
      );
      final bootCount = _readBootCount?.call();
      final sameBoot =
          _readBootCount == null ||
          (bootCount != null && bootCount == data['bootCount']);
      final uptime = _readElapsedRealtimeMillis?.call();
      final verifiedUptime = data['verifiedUptimeMillis'] as int?;
      final elapsed =
          uptime != null &&
              verifiedUptime != null &&
              verifiedUptime >= 0 &&
              uptime >= verifiedUptime
          ? Duration(milliseconds: uptime - verifiedUptime)
          : null;
      final usableClock =
          sameBoot && (_readElapsedRealtimeMillis == null || elapsed != null);
      final status = persistedStatus == EntitlementStatus.active && !usableClock
          ? EntitlementStatus.expired
          : persistedStatus;
      final validUntil = _readDate(data['validUntilUtc']);
      final lastVerified = _readDate(data['lastVerifiedUtc']);
      final maxSeen = _readDate(data['maxSeenWallClockUtc']);
      final fingerprint = data['tokenFingerprint'] as String?;
      if ((status == EntitlementStatus.active && lastVerified == null) ||
          (fingerprint != null && !_sha256.hasMatch(fingerprint))) {
        return null;
      }
      if (status == EntitlementStatus.active && lastVerified != null) {
        _elapsedAnchor = (lastVerified, verifiedUptime);
      }
      return CachedEntitlement(
        status: status,
        validUntilUtc: validUntil,
        lastVerifiedUtc: lastVerified,
        maxSeenWallClockUtc: maxSeen,
        tokenFingerprint: fingerprint,
        earliestNowUtc: usableClock && elapsed != null
            ? lastVerified?.add(elapsed)
            : null,
      );
    } on Object {
      // Corrupt entries carry no entitlement. Never surface their contents.
      return null;
    }
  }

  @override
  Future<void> save(CachedEntitlement entitlement) async {
    final fingerprint = entitlement.tokenFingerprint;
    if (fingerprint != null && !_sha256.hasMatch(fingerprint)) {
      throw StateError('invalid_entitlement_fingerprint');
    }
    final bootCount = _readBootCount?.call();
    final verified = entitlement.lastVerifiedUtc;
    final anchor = _elapsedAnchor;
    // A wall-clock checkpoint must keep the original reconciliation's uptime.
    final verifiedUptime = verified == null
        ? null
        : anchor?.$1 == verified
        ? anchor?.$2
        : _readElapsedRealtimeMillis?.call();
    await _storage.write(
      key: _key,
      value: jsonEncode({
        'status': entitlement.status.name,
        if (entitlement.validUntilUtc case final date?)
          'validUntilUtc': date.toUtc().toIso8601String(),
        if (entitlement.lastVerifiedUtc case final date?)
          'lastVerifiedUtc': date.toUtc().toIso8601String(),
        if (entitlement.maxSeenWallClockUtc case final date?)
          'maxSeenWallClockUtc': date.toUtc().toIso8601String(),
        'tokenFingerprint': ?fingerprint,
        'bootCount': ?bootCount,
        'verifiedUptimeMillis': ?verifiedUptime,
      }),
    );
    _elapsedAnchor = verified == null ? null : (verified, verifiedUptime);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _key);
    _elapsedAnchor = null;
  }

  static DateTime? _readDate(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toUtc();
}

final class InMemoryEntitlementCacheStore implements EntitlementCacheStore {
  new([this._entitlement]);

  CachedEntitlement? _entitlement;

  @override
  Future<CachedEntitlement?> load() async => _entitlement;

  @override
  Future<void> save(CachedEntitlement entitlement) async {
    _entitlement = entitlement;
  }

  @override
  Future<void> clear() async {
    _entitlement = null;
  }
}
