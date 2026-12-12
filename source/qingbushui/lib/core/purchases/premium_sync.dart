import 'package:flutter/foundation.dart';

import '../hydration/hydration_store.dart';
import 'purchase_gateway.dart';

class PremiumSync {
  PremiumSync._();

  static PurchaseGateway _gateway = kIsWeb
      ? const NoopPurchaseGateway()
      : InAppPurchaseGateway();

  @visibleForTesting
  static void debugSetGateway(PurchaseGateway gateway) {
    _gateway = gateway;
  }

  @visibleForTesting
  static void debugResetGateway() {
    _gateway = kIsWeb ? const NoopPurchaseGateway() : InAppPurchaseGateway();
  }

  static Future<ProductOffer?> loadOffer() => _gateway.queryLifetime();

  static Future<PurchaseOutcome> purchaseLifetime() async {
    final outcome = await _gateway.purchaseLifetime();
    if (outcome == PurchaseOutcome.success) {
      await HydrationStore.of().setPremiumUnlocked(true);
    }
    return outcome;
  }

  static Future<PurchaseOutcome> restoreLifetime() async {
    final outcome = await _gateway.restoreLifetime();
    if (outcome == PurchaseOutcome.success) {
      await HydrationStore.of().setPremiumUnlocked(true);
    }
    return outcome;
  }
}
