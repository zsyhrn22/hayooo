import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/data/android_billing_support.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
// The Android implementation is pinned through in_app_purchase.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
// Play-specific product and receipt details come from the Android plugin.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
// Needed to preserve the Android acknowledgement result.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart'
    show InAppPurchasePlatform;

final class PlayBillingGateway implements BillingGateway {
  new({
    InAppPurchase? inAppPurchase,
    this.packageName = 'id.hayooo.app',
    String licensingPublicKey = const String.fromEnvironment(
      'HAYOOO_PLAY_LICENSING_KEY',
    ),
    bool Function(String payload, String signature)? signatureVerifier,
    Future<bool> Function()? hasInternet,
    this._manageChannel = const MethodChannel('id.hayooo.app/billing'),
  }) : _client = inAppPurchase ?? InAppPurchase.instance,
       _useAndroidCompletionResult = inAppPurchase == null,
       _verifySignature = signatureVerifier ?? _verifier(licensingPublicKey),
       _hasInternet = hasInternet ?? _checkInternet {
    _updates = StreamController.broadcast(
      sync: true,
      onListen: _startListening,
      onCancel: _stopListening,
    );
  }

  final String packageName;
  final InAppPurchase _client;
  final bool _useAndroidCompletionResult;
  final bool Function(String, String)? _verifySignature;
  final Future<bool> Function() _hasInternet;
  final MethodChannel _manageChannel;
  final _products = <BillingOffer, ProductDetails>{};
  final _completionDetails = Expando<GooglePlayPurchaseDetails>();

  late final StreamController<List<BillingPurchase>> _updates;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Completer<List<PurchaseDetails>>? _restoreReceipt;

  Uri get manageSubscriptionsUri => Uri.https(
    'play.google.com',
    '/store/account/subscriptions',
    {'sku': hayoooPremiumProductId, 'package': packageName},
  );

  @override
  Stream<List<BillingPurchase>> get updates => _updates.stream;

  void _startListening() {
    _subscription = _client.purchaseStream.listen(
      _onPurchases,
      onError: (Object _) => _updates.addError(
        StateError('play_purchase_stream_failed'),
        StackTrace.empty,
      ),
    );
  }

  void _stopListening() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  void _onPurchases(List<PurchaseDetails> details) {
    if (details.every(
      (purchase) => purchase.status == PurchaseStatus.restored,
    )) {
      final restoreReceipt = _restoreReceipt;
      if (restoreReceipt != null && !restoreReceipt.isCompleted) {
        restoreReceipt.complete(details);
      }
      return;
    }
    unawaited(_emitLivePurchases(details));
  }

  Future<void> _emitLivePurchases(List<PurchaseDetails> details) async {
    try {
      final purchases = details
          .where((purchase) => purchase.status != PurchaseStatus.canceled)
          .map((purchase) => _mapPurchase(purchase, restored: false))
          .toList(growable: false);
      if (purchases.isEmpty || !_updates.hasListener) return;
      if (purchases.any((purchase) => purchase.isPurchased) &&
          !await _hasInternet()) {
        throw StateError('play_connection_unavailable');
      }
      _updates.add(purchases);
    } on Object {
      _updates.addError(
        StateError('play_purchase_check_failed'),
        StackTrace.empty,
      );
    }
  }

  @override
  Future<bool> isAvailable() async {
    try {
      return _verifySignature != null && await _client.isAvailable();
    } on Object {
      return false;
    }
  }

  @override
  Future<List<BillingOffer>> loadOffers(Set<String> productIds) async {
    _products.clear();
    if (_verifySignature == null ||
        !productIds.contains(hayoooPremiumProductId)) {
      return const [];
    }
    try {
      final response = await _client.queryProductDetails({
        hayoooPremiumProductId,
      });
      if (response.error != null) throw StateError('play_offer_query_failed');
      for (final details
          in response.productDetails.whereType<GooglePlayProductDetails>()) {
        if (details.id != hayoooPremiumProductId ||
            details.productDetails.productType != ProductType.subs) {
          continue;
        }
        _products[BillingOffer(
              id: details.id,
              localizedPrice: details.price,
              title: details.title,
              description: details.description,
            )] =
            details;
      }
      return List.unmodifiable(_products.keys);
    } on Object {
      throw StateError('play_offer_query_failed');
    }
  }

  @override
  Future<void> buy(BillingOffer offer) async {
    final details = _products[offer];
    if (details == null) throw StateError('play_offer_unavailable');
    try {
      if (!await _client.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: details),
      )) {
        throw StateError('play_purchase_launch_failed');
      }
    } on Object {
      throw StateError('play_purchase_launch_failed');
    }
  }

  @override
  Future<void> restore() async {
    if (_restoreReceipt != null ||
        !_updates.hasListener ||
        _verifySignature == null) {
      throw StateError('play_restore_unavailable');
    }
    final receipt = _restoreReceipt = Completer<List<PurchaseDetails>>();
    try {
      if (!await _hasInternet()) {
        throw StateError('play_connection_unavailable');
      }
      await _client.restorePurchases();
      final details = await receipt.future.timeout(const Duration(seconds: 10));
      if (!await _hasInternet()) {
        throw StateError('play_connection_unavailable');
      }
      _updates.add(
        details
            .map((purchase) => _mapPurchase(purchase, restored: true))
            .toList(),
      );
    } on Object {
      throw StateError('play_restore_failed');
    } finally {
      _restoreReceipt = null;
    }
  }

  @override
  Future<void> complete(BillingPurchase purchase) async {
    if (!purchase.requiresComplete) return;
    final details = _completionDetails[purchase];
    if (details == null) throw StateError('play_completion_unavailable');

    try {
      final platform = _useAndroidCompletionResult
          ? InAppPurchasePlatform.instance
          : null;
      if (platform is InAppPurchaseAndroidPlatform) {
        // The generic facade returns void and discards non-OK Billing results.
        final result = await platform.completePurchase(details);
        if (result.responseCode != BillingResponse.ok) {
          throw StateError('play_completion_failed');
        }
      } else {
        await _client.completePurchase(details);
      }
      _completionDetails[purchase] = null;
    } on Object {
      throw StateError('play_completion_failed');
    }
  }

  @override
  Future<void> openManageSubscriptions() async {
    try {
      await _manageChannel.invokeMethod<void>(
        'openManageSubscriptions',
        manageSubscriptionsUri.toString(),
      );
    } on MissingPluginException {
      // The caller may use manageSubscriptionsUri with its launcher.
    } on Object {
      throw StateError('play_manage_subscriptions_failed');
    }
  }

  BillingPurchase _mapPurchase(
    PurchaseDetails details, {
    required bool restored,
  }) {
    final raw = details is GooglePlayPurchaseDetails
        ? details.billingClientPurchase
        : null;
    final pending =
        details.status == PurchaseStatus.pending ||
        raw?.purchaseState == PurchaseStateWrapper.pending;
    final purchased =
        !pending &&
        details.error == null &&
        (restored || details.status == PurchaseStatus.purchased) &&
        raw != null &&
        raw.purchaseState == PurchaseStateWrapper.purchased;
    final verified =
        purchased &&
        details.productID == hayoooPremiumProductId &&
        _validReceipt(raw);
    final purchase = BillingPurchase(
      productId: details.productID,
      verificationToken: verified ? raw.purchaseToken : '',
      isPending: pending,
      isPurchased: verified && !restored,
      isRestored: restored,
      isError:
          details.error != null ||
          details.status == PurchaseStatus.error ||
          (!pending &&
              !verified &&
              details.productID == hayoooPremiumProductId),
      requiresComplete: verified && details.pendingCompletePurchase,
      transactionDateUtc: verified
          ? DateTime.fromMillisecondsSinceEpoch(raw.purchaseTime, isUtc: true)
          : null,
    );
    if (purchase.requiresComplete && details is GooglePlayPurchaseDetails) {
      _completionDetails[purchase] = details;
    }
    return purchase;
  }

  bool _validReceipt(PurchaseWrapper raw) {
    if (raw.packageName != packageName ||
        !raw.products.contains(hayoooPremiumProductId) ||
        raw.purchaseToken.trim().isEmpty ||
        raw.signature.isEmpty) {
      return false;
    }
    final Object? signed;
    try {
      signed = jsonDecode(raw.originalJson);
    } on FormatException {
      return false;
    }
    if (signed is! Map<String, dynamic>) return false;

    final products = signed['productIds'] ?? signed['products'];
    return signed['packageName'] == packageName &&
        signed['purchaseToken'] == raw.purchaseToken &&
        (signed['productId'] == hayoooPremiumProductId ||
            (products is List && products.contains(hayoooPremiumProductId))) &&
        (_verifySignature?.call(raw.originalJson, raw.signature) ?? false);
  }

  static bool Function(String, String)? _verifier(String publicKey) {
    if (publicKey.trim().isEmpty) return null;
    final List<int> key;
    try {
      key = base64Decode(publicKey);
    } on FormatException {
      return null;
    }
    return (payload, signature) {
      final List<int> signatureBytes;
      try {
        signatureBytes = base64Decode(signature);
      } on FormatException {
        return false;
      }
      return verifyPlayPurchaseSignature(
        key,
        utf8.encode(payload),
        signatureBytes,
      );
    };
  }

  // Play can return cached purchases even when the device is offline.
  // This probe sends no purchase data and accepts only HTTPS without redirects.
  static Future<bool> _checkInternet() async {
    const timeout = Duration(seconds: 4);
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client
          .headUrl(Uri.https('connectivitycheck.gstatic.com', '/generate_204'))
          .timeout(timeout);
      request
        ..followRedirects = false
        ..headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      final response = await request.close().timeout(timeout);
      return response.statusCode == HttpStatus.noContent;
    } on Object {
      return false;
    } finally {
      client.close(force: true);
    }
  }
}
