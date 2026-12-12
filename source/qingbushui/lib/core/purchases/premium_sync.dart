import 'package:flutter/foundation.dart';

import '../hydration/hydration_store.dart';
import 'purchase_gateway.dart';

class PremiumSync {
  PremiumSync._();

  static PurchaseGateway? _debugGateway;

  static PurchaseGateway get _gateway =>
      _debugGateway ?? InAppPurchaseGateway();

  @visibleForTesting
  static void debugSetGateway(PurchaseGateway gateway) {
    _debugGateway = gateway;
  }

  @visibleForTesting
  static void debugResetGateway() {
    _debugGateway = null;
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
