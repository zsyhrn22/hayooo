import 'dart:async';
import 'dart:convert';

// Already in the lockfile. Keep the cache free of raw purchase tokens.
// ignore: depend_on_referenced_packages
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:hayooo/core/time/clock.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/data/entitlement_cache.dart';

final class EntitlementController extends ChangeNotifier {
  new({
    required this._gateway,
    required this._cache,
    required this._clock,
    this.offlineMaxAge = const Duration(hours: 24),
  }) {
    if (offlineMaxAge <= Duration.zero) {
      throw ArgumentError.value(offlineMaxAge, 'offlineMaxAge');
    }
    final loaded = _enqueue(_loadCache);
    _subscription = _gateway.updates.listen(
      _onPurchases,
      onError: (Object _) =>
          unawaited(_enqueue(() async => _reportError('billing_offline'))),
    );
    ready = loaded.then((_) => refresh());
  }

  static const _rollbackTolerance = Duration(minutes: 5);

  final BillingGateway _gateway;
  final EntitlementCacheStore _cache;
  final Clock _clock;

  /// Maximum trust since a successful online check, independent of any expiry.
  final Duration offlineMaxAge;

  /// Completes after loading the cache and attempting online reconciliation.
  late final Future<void> ready;
  late final StreamSubscription<List<BillingPurchase>> _subscription;
  Future<void> _queue = Future<void>.value();
  Future<void>? _reconciling;
  List<BillingPurchase>? _restoreSnapshot;
  bool _collectingSnapshot = false;
  bool _showRestoreProgress = false;
  bool _disposed = false;

  CachedEntitlement? _cached;
  DateTime? _maxSeenWallClock;
  DateTime? _timeAnchor;
  Duration _elapsedAtAnchor = Duration.zero;
  bool _clockAnomaly = false;
  bool _checkpointPending = false;
  final _knownPurchases = <String>{};
  final _completed = <String>{};

  EntitlementStatus _status = EntitlementStatus.unknown;
  String? _messageCode;
  List<BillingOffer> _offers = const [];
  Future<void>? _offerAction;

  bool get isOfferActionInProgress => _offerAction != null;

  List<BillingOffer> get offers => _offers;

  EntitlementState get state {
    final active = _cacheIsActive(_observeClock());
    final status = switch (_status) {
      EntitlementStatus.restoring => EntitlementStatus.restoring,
      _ when active => EntitlementStatus.active,
      EntitlementStatus.active => EntitlementStatus.expired,
      _ => _status,
    };
    return EntitlementState(
      status: status,
      validUntilUtc: active ? _cached?.validUntilUtc : null,
      lastVerifiedUtc: active ? _cached?.lastVerifiedUtc : null,
      localizedPrice: _offers.firstOrNull?.localizedPrice,
      messageCode: _clockAnomaly ? 'billing_clock_anomaly' : _messageCode,
    );
  }

  /// Read once when drawing and retain the result for the life of the round.
  EntitlementState stateForNextDraw() {
    final current = state;
    unawaited(_enqueue(_checkpointClock));
    return current;
  }

  Future<void> refresh() => _reconcile(showProgress: false);

  Future<void> restore() => _reconcile(showProgress: true);

  Future<void> loadOffers() => _runOfferAction(() async {
    try {
      _offers = List.unmodifiable(
        await _gateway.loadOffers({hayoooPremiumProductId}),
      );
    } on Object {
      _offers = const [];
    }
    _publish(
      _status,
      messageCode: _offers.isEmpty ? 'billing_offers_unavailable' : null,
    );
  });

  Future<void> buy(BillingOffer offer) => _runOfferAction(() async {
    try {
      await _gateway.buy(offer);
    } on Object {
      _publish(_status, messageCode: 'billing_purchase_failed');
    }
  });

  Future<void> _runOfferAction(Future<void> Function() action) {
    final pending = _offerAction;
    if (pending != null) return pending;

    final operation = _enqueue(action).whenComplete(() {
      _offerAction = null;
      if (!_disposed) notifyListeners();
    });
    _offerAction = operation;
    if (!_disposed) notifyListeners();
    return operation;
  }

  Future<void> openManageSubscriptions() => _enqueue(() async {
    try {
      await _gateway.openManageSubscriptions();
    } on Object {
      _publish(_status, messageCode: 'billing_manage_unavailable');
    }
  });

  Future<void> _loadCache() async {
    try {
      _cached = await _cache.load();
      _timeAnchor = _cached?.earliestNowUtc;
      _elapsedAtAnchor = _clock.elapsed();
      if (_cached?.tokenFingerprint case final fingerprint?) {
        _knownPurchases.add(fingerprint);
      }
      _maxSeenWallClock =
          _cached?.maxSeenWallClockUtc ?? _cached?.lastVerifiedUtc;
      _publish(switch (_cached?.status) {
        EntitlementStatus.active => EntitlementStatus.active,
        EntitlementStatus.expired => EntitlementStatus.expired,
        _ => EntitlementStatus.free,
      });
      await _checkpointClock();
    } on Object {
      _reportError('billing_cache_unavailable');
    }
  }

  Future<void> _reconcile({required bool showProgress}) {
    if (showProgress) _showRestoreProgress = true;
    final running = _reconciling;
    if (running != null) {
      if (showProgress && _collectingSnapshot) {
        _publish(EntitlementStatus.restoring);
      }
      return running;
    }
    return _reconciling =
        _enqueue(() async {
          if (_showRestoreProgress) _publish(EntitlementStatus.restoring);
          _collectingSnapshot = true;
          try {
            await _checkpointClock();
            if (!await _gateway.isAvailable()) {
              _reportError(
                'billing_unavailable',
                showOfflineError: _showRestoreProgress,
              );
              return;
            }
            await _gateway.restore();
            final snapshot = _restoreSnapshot;
            if (snapshot == null) throw StateError('billing_snapshot_missing');
            await _processPurchases(snapshot, reconciled: true);
          } on Object {
            _reportError(
              'billing_offline',
              showOfflineError: _showRestoreProgress,
            );
          } finally {
            _collectingSnapshot = false;
            _restoreSnapshot = null;
          }
        }).whenComplete(() {
          _reconciling = null;
          _showRestoreProgress = false;
        });
  }

  void _onPurchases(List<BillingPurchase> purchases) {
    if (purchases.every((purchase) => purchase.isRestored)) {
      if (_collectingSnapshot) _restoreSnapshot = List.of(purchases);
      return;
    }
    unawaited(_enqueue(() => _processPurchases(purchases, reconciled: false)));
  }

  Future<void> _processPurchases(
    List<BillingPurchase> purchases, {
    required bool reconciled,
  }) async {
    final now = reconciled ? _clock.nowUtc() : _observeClock();
    final valid = purchases.where((purchase) {
      final expiry = purchase.validUntilUtc;
      return purchase.productId == hayoooPremiumProductId &&
          !purchase.isPending &&
          !purchase.isError &&
          (reconciled ? purchase.isRestored : purchase.isPurchased) &&
          purchase.verificationToken.trim().isNotEmpty &&
          (expiry == null || now.isBefore(expiry));
    }).toList();

    if (valid.isEmpty) {
      if (reconciled) {
        final previous = _cached;
        final status = _freeStatus;
        if (previous != null && status == EntitlementStatus.expired) {
          final revoked = CachedEntitlement(
            status: status,
            maxSeenWallClockUtc: now,
            tokenFingerprint: previous.tokenFingerprint,
          );
          _cached = revoked;
          _checkpointPending = true;
          await _cache.save(revoked);
          _checkpointPending = false;
        }
        _resetClock(now);
        _publish(status);
      } else if (purchases.any((purchase) => purchase.isError)) {
        _publish(_status, messageCode: 'billing_purchase_failed');
      }
      return;
    }

    // Prefer the most recent transaction when Play returns more than one.
    final oldest = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    valid.sort(
      (a, b) => (b.transactionDateUtc ?? oldest).compareTo(
        a.transactionDateUtc ?? oldest,
      ),
    );
    final purchase = valid.first;
    final fingerprint = _fingerprint(purchase);
    final previous = _cached;
    final duplicate = previous?.tokenFingerprint == fingerprint;
    if (!reconciled &&
        (_clockAnomaly ||
            (duplicate && !_cacheIsActive(now)) ||
            (!duplicate && _knownPurchases.contains(fingerprint)))) {
      return;
    }

    if (reconciled || !duplicate) {
      final verifiedAt = _clock.nowUtc();
      final updated = CachedEntitlement(
        status: EntitlementStatus.active,
        validUntilUtc:
            purchase.validUntilUtc ??
            (duplicate ? previous?.validUntilUtc : null),
        lastVerifiedUtc: verifiedAt,
        maxSeenWallClockUtc: reconciled ? verifiedAt : _maxSeenWallClock,
        tokenFingerprint: fingerprint,
      );
      // Finish the write before granting access or acknowledging with Play.
      await _cache.save(updated);
      _cached = updated;
      _checkpointPending = false;
      if (reconciled) _resetClock(verifiedAt);
    }
    _publish(EntitlementStatus.active);

    final attempted = <String>{};
    for (final verified in valid) {
      final tokenFingerprint = _fingerprint(verified);
      _knownPurchases.add(tokenFingerprint);
      if (!verified.requiresComplete) continue;
      if (_completed.contains(tokenFingerprint) ||
          !attempted.add(tokenFingerprint)) {
        continue;
      }
      try {
        await _gateway.complete(verified);
        _completed.add(tokenFingerprint);
      } on Object {
        _publish(_status, messageCode: 'billing_completion_pending');
      }
    }
  }

  static String _fingerprint(BillingPurchase purchase) =>
      sha256.convert(utf8.encode(purchase.verificationToken)).toString();

  DateTime _observeClock() {
    final wall = _clock.nowUtc();
    final elapsed = _clock.elapsed();
    final maxWall = _maxSeenWallClock;
    if (maxWall != null &&
        wall.isBefore(maxWall.subtract(_rollbackTolerance))) {
      _clockAnomaly = true;
    }
    if (maxWall == null || wall.isAfter(maxWall)) _maxSeenWallClock = wall;

    final projected = _timeAnchor?.add(elapsed - _elapsedAtAnchor);
    final floor = _maxSeenWallClock ?? wall;
    if (projected == null || floor.isAfter(projected)) {
      _timeAnchor = floor;
      _elapsedAtAnchor = elapsed;
      return floor;
    }
    return projected;
  }

  void _resetClock(DateTime now) {
    _clockAnomaly = false;
    _maxSeenWallClock = now;
    _timeAnchor = now;
    _elapsedAtAnchor = _clock.elapsed();
  }

  bool _cacheIsActive(DateTime now) {
    final cached = _cached;
    final verified = cached?.lastVerifiedUtc;
    final expiry = cached?.validUntilUtc;
    return !_clockAnomaly &&
        cached?.status == EntitlementStatus.active &&
        verified != null &&
        !now.isBefore(verified) &&
        now.isBefore(verified.add(offlineMaxAge)) &&
        (expiry == null || now.isBefore(expiry));
  }

  Future<void> _checkpointClock() async {
    final cached = _cached;
    if (cached == null) return;
    if (cached.status != EntitlementStatus.active) {
      if (_checkpointPending) {
        await _cache.save(cached);
        _checkpointPending = false;
      }
      return;
    }
    final active = _cacheIsActive(_observeClock());
    if (active && cached.maxSeenWallClockUtc == _maxSeenWallClock) return;
    final updated = CachedEntitlement(
      status: active ? EntitlementStatus.active : EntitlementStatus.expired,
      validUntilUtc: cached.validUntilUtc,
      lastVerifiedUtc: cached.lastVerifiedUtc,
      maxSeenWallClockUtc: _maxSeenWallClock,
      tokenFingerprint: cached.tokenFingerprint,
    );
    // Publish invalidation immediately, even if the storage write fails.
    if (!active) {
      _cached = updated;
      _checkpointPending = true;
      if (_status == EntitlementStatus.active) {
        _publish(EntitlementStatus.expired);
      }
    }
    await _cache.save(updated);
    _checkpointPending = false;
    _cached = updated;
  }

  EntitlementStatus get _freeStatus => switch (_cached?.status) {
    EntitlementStatus.active ||
    EntitlementStatus.expired => EntitlementStatus.expired,
    _ => EntitlementStatus.free,
  };

  void _reportError(String code, {bool showOfflineError = false}) {
    final status = _cacheIsActive(_observeClock())
        ? EntitlementStatus.active
        : showOfflineError
        ? EntitlementStatus.offlineError
        : _freeStatus;
    _publish(status, messageCode: code);
  }

  void _publish(EntitlementStatus status, {String? messageCode}) {
    _status = status;
    _messageCode = messageCode;
    if (!_disposed) notifyListeners();
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    return _queue = _queue.then((_) async {
      if (_disposed) return;
      try {
        await operation();
      } on Object {
        _reportError('billing_cache_unavailable');
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
