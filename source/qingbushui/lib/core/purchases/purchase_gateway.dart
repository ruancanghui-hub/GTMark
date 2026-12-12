import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'premium_products.dart';

enum PurchaseOutcome { success, canceled, unavailable, error }

class ProductOffer {
  const ProductOffer({
    required this.id,
    required this.title,
    required this.priceLabel,
  });

  final String id;
  final String title;
  final String priceLabel;
}

abstract class PurchaseGateway {
  Future<bool> isAvailable();

  Future<ProductOffer?> queryLifetime();

  Future<PurchaseOutcome> purchaseLifetime();

  Future<PurchaseOutcome> restoreLifetime();
}

class NoopPurchaseGateway implements PurchaseGateway {
  const NoopPurchaseGateway({
    this.available = false,
    this.purchaseResult = PurchaseOutcome.unavailable,
    this.restoreResult = PurchaseOutcome.unavailable,
  });

  final bool available;
  final PurchaseOutcome purchaseResult;
  final PurchaseOutcome restoreResult;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductOffer?> queryLifetime() async {
    if (!available) return null;
    return const ProductOffer(
      id: PremiumProducts.lifetimeId,
      title: 'Qing Water Premium',
      priceLabel: '—',
    );
  }

  @override
  Future<PurchaseOutcome> purchaseLifetime() async => purchaseResult;

  @override
  Future<PurchaseOutcome> restoreLifetime() async => restoreResult;
}

class InAppPurchaseGateway implements PurchaseGateway {
  InAppPurchaseGateway({InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;

  @override
  Future<bool> isAvailable() => _iap.isAvailable();

  @override
  Future<ProductOffer?> queryLifetime() async {
    if (!await _iap.isAvailable()) return null;
    final response = await _iap.queryProductDetails({PremiumProducts.lifetimeId});
    if (response.productDetails.isEmpty) return null;
    final product = response.productDetails.first;
    return ProductOffer(
      id: product.id,
      title: product.title,
      priceLabel: product.price,
    );
  }

  @override
  Future<PurchaseOutcome> purchaseLifetime() async {
    return _runPurchaseFlow(buy: true);
  }

  @override
  Future<PurchaseOutcome> restoreLifetime() async {
    return _runPurchaseFlow(buy: false);
  }

  Future<PurchaseOutcome> _runPurchaseFlow({required bool buy}) async {
    if (!await _iap.isAvailable()) return PurchaseOutcome.unavailable;

    final response = await _iap.queryProductDetails({PremiumProducts.lifetimeId});
    if (response.productDetails.isEmpty) return PurchaseOutcome.unavailable;
    final product = response.productDetails.first;

    PurchaseOutcome? outcome;
    final sub = _iap.purchaseStream.listen((purchases) async {
      for (final purchase in purchases) {
        if (purchase.productID != PremiumProducts.lifetimeId) continue;
        switch (purchase.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            outcome = PurchaseOutcome.success;
            if (purchase.pendingCompletePurchase) {
              await _iap.completePurchase(purchase);
            }
          case PurchaseStatus.canceled:
            outcome ??= PurchaseOutcome.canceled;
          case PurchaseStatus.error:
            outcome = PurchaseOutcome.error;
            debugPrint('IAP error: ${purchase.error}');
          case PurchaseStatus.pending:
            break;
        }
      }
    });

    try {
      if (buy) {
        final started = await _iap.buyNonConsumable(
          purchaseParam: PurchaseParam(productDetails: product),
        );
        if (!started) return PurchaseOutcome.error;
      } else {
        await _iap.restorePurchases();
      }

      // Wait briefly for the store to deliver updates.
      for (var i = 0; i < 40 && outcome == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      return outcome ??
          (buy ? PurchaseOutcome.error : PurchaseOutcome.unavailable);
    } catch (error, stackTrace) {
      debugPrint('IAP flow failed: $error');
      debugPrint('$stackTrace');
      return PurchaseOutcome.error;
    } finally {
      await sub.cancel();
    }
  }
}
