import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/features/premium/application/billing_gateway.dart';
import 'package:hayooo/features/premium/data/play_billing_gateway.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
// Fixtures use the purchase models supplied by the Android implementation.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
// Android receipt and offer models are pinned through in_app_purchase.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:mocktail/mocktail.dart';

const _token = 'test-token';
const _signature = 'test-signature';
const _package = 'id.hayooo.app';

void main() {
  late MockInAppPurchase client;
  late StreamController<List<PurchaseDetails>> nativeUpdates;
  late PlayBillingGateway gateway;
  late List<List<BillingPurchase>> updates;

  setUp(() {
    client = MockInAppPurchase();
    nativeUpdates = StreamController<List<PurchaseDetails>>.broadcast();
    when(() => client.purchaseStream).thenAnswer((_) => nativeUpdates.stream);
    gateway = PlayBillingGateway(
      inAppPurchase: client,
      signatureVerifier: (_, signature) => signature == _signature,
      hasInternet: () async => true,
    );
    updates = [];
    final subscription = gateway.updates.listen(updates.add);
    addTearDown(() async {
      await subscription.cancel();
      await nativeUpdates.close();
    });
  });

  test(
    'restore rechecks the underlying Play state for pending purchases',
    () async {
      final details = playDetails(state: PurchaseStateWrapper.pending)
        ..status = PurchaseStatus.restored;
      when(() => client.restorePurchases()).thenAnswer((_) async {
        nativeUpdates.add([details]);
      });

      await gateway.restore();
      final purchase = updates.single.single;
      expect(purchase.isRestored, isTrue);
      expect(purchase.isPending, isTrue);
      expect(purchase.requiresComplete, isFalse);
      expect(purchase.verificationToken, isEmpty);
    },
  );

  test(
    'restore verifies identity and forwards eligible purchase for ack',
    () async {
      final details = playDetails()..status = PurchaseStatus.restored;
      when(() => client.restorePurchases()).thenAnswer((_) async {
        nativeUpdates.add([details]);
      });
      when(() => client.completePurchase(details)).thenAnswer((_) async {});

      await gateway.restore();
      final purchase = updates.single.single;
      expect(purchase.isRestored, isTrue);
      expect(purchase.isError, isFalse);
      expect(purchase.requiresComplete, isTrue);
      expect(purchase.transactionDateUtc, DateTime.utc(2026, 12, 25));

      await gateway.complete(purchase);
      verify(() => client.completePurchase(details)).called(1);
    },
  );

  test('receipt signature and signed identifiers must match', () async {
    final wrongSignature = playDetails(signature: 'wrong');
    final wrongPackage = playDetails(signedPackage: 'another.package');
    final wrongToken = playDetails(signedToken: 'another-token');
    final details = [wrongSignature, wrongPackage, wrongToken];
    for (final detail in details) {
      detail.status = PurchaseStatus.restored;
    }
    when(() => client.restorePurchases()).thenAnswer((_) async {
      nativeUpdates.add(details);
    });

    await gateway.restore();

    expect(updates.single, hasLength(3));
    for (final purchase in updates.single) {
      expect(purchase.isError, isTrue);
      expect(purchase.verificationToken, isEmpty);
      expect(purchase.requiresComplete, isFalse);
    }
  });

  test('restored snapshot is discarded when connection disappears', () async {
    var online = true;
    final offlineGateway = PlayBillingGateway(
      inAppPurchase: client,
      signatureVerifier: (_, _) => true,
      hasInternet: () async => online,
    );
    final batches = <List<BillingPurchase>>[];
    final subscription = offlineGateway.updates.listen(batches.add);
    addTearDown(subscription.cancel);
    when(() => client.restorePurchases()).thenAnswer((_) async {
      nativeUpdates.add([playDetails()..status = PurchaseStatus.restored]);
      online = false;
    });

    await expectLater(offlineGateway.restore(), throwsStateError);

    expect(batches, isEmpty);
  });

  test(
    'an empty successful restore reaches the controller as a snapshot',
    () async {
      when(() => client.restorePurchases()).thenAnswer((_) async {
        nativeUpdates.add([]);
      });

      await gateway.restore();

      expect(updates, [<BillingPurchase>[]]);
      expect(gateway.manageSubscriptionsUri.queryParameters, {
        'sku': hayoooPremiumProductId,
        'package': _package,
      });
    },
  );
}

final class MockInAppPurchase extends Mock implements InAppPurchase;

GooglePlayPurchaseDetails playDetails({
  PurchaseStateWrapper state = PurchaseStateWrapper.purchased,
  String signature = _signature,
  String signedPackage = _package,
  String signedToken = _token,
}) => GooglePlayPurchaseDetails.fromPurchase(
  PurchaseWrapper(
    orderId: 'fixture-order',
    packageName: _package,
    purchaseTime: DateTime.utc(2026, 12, 25).millisecondsSinceEpoch,
    purchaseToken: _token,
    signature: signature,
    products: const [hayoooPremiumProductId],
    isAutoRenewing: true,
    originalJson: jsonEncode({
      'packageName': signedPackage,
      'productId': hayoooPremiumProductId,
      'purchaseToken': signedToken,
    }),
    isAcknowledged: false,
    purchaseState: state,
  ),
).single;
