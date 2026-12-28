// Placeholder SKU. Match the Play Console subscription configured in T-034.
const hayoooPremiumProductId = 'hayooo_premium_monthly';

enum EntitlementStatus {
  unknown,
  free,
  active,
  expired,
  restoring,
  offlineError,
}

final class EntitlementState {
  const new({
    required this.status,
    this.validUntilUtc,
    this.lastVerifiedUtc,
    this.localizedPrice,
    this.messageCode,
  });

  final EntitlementStatus status;
  final DateTime? validUntilUtc;
  final DateTime? lastVerifiedUtc;
  final String? localizedPrice;
  final String? messageCode;

  bool get isPremiumActive =>
      status == EntitlementStatus.active ||
      (status == EntitlementStatus.restoring && lastVerifiedUtc != null);

  Set<String> get unlockedAccessTiers =>
      isPremiumActive ? const {'free', 'premium'} : const {'free'};
}

final class BillingOffer {
  const new({
    required this.id,
    required this.localizedPrice,
    required this.title,
    required this.description,
  });

  final String id;
  final String localizedPrice;
  final String title;
  final String description;
}

final class BillingPurchase {
  const new({
    required this.productId,
    required this.verificationToken,
    this.isPending = false,
    this.isPurchased = false,
    this.isRestored = false,
    this.isError = false,
    this.requiresComplete = false,
    this.transactionDateUtc,
    this.validUntilUtc,
  });

  final String productId;
  final String verificationToken;
  final bool isPending;
  final bool isPurchased;
  final bool isRestored;
  final bool isError;
  final bool requiresComplete;
  final DateTime? transactionDateUtc;

  /// An authoritative subscription expiry, when supplied by the store.
  final DateTime? validUntilUtc;

  @override
  String toString() => 'BillingPurchase';
}

abstract interface class BillingGateway {
  /// Purchased/restored evidence has been verified by the store adapter.
  /// Empty batches represent successful reconciliation with no purchases.
  Stream<List<BillingPurchase>> get updates;

  Future<bool> isAvailable();
  Future<List<BillingOffer>> loadOffers(Set<String> productIds);
  Future<void> buy(BillingOffer offer);

  /// Emits one online reconciliation snapshot (all entries marked isRestored)
  /// before completing successfully. A failed check must throw.
  Future<void> restore();

  Future<void> complete(BillingPurchase purchase);
  Future<void> openManageSubscriptions();
}
