# Qing Water Premium IAP

## Product

| Field | Value |
|-------|--------|
| Type | Non-consumable (lifetime) |
| Product ID | `com.nightelf.qingbushui.premium.lifetime` |
| Bundle | `com.nightelf.qingbushui` |

Create the same product ID in App Store Connect and Google Play Console before release testing.

## App wiring

- `lib/core/purchases/purchase_gateway.dart` — StoreKit / Play via `in_app_purchase`
- `lib/core/purchases/premium_sync.dart` — buy / restore → `HydrationStore.setPremiumUnlocked`
- Entitlement: `premiumUnlocked` prefs; UI uses `isPremium` (`unlocked || preview`)
- Debug builds keep a local preview toggle on the Premium sheet

## QA

1. Configure StoreKit Testing / Play license testers with the lifetime product.
2. Me → Qing Water Premium → Buy / Restore.
3. Confirm `premiumUnlocked` persists across relaunch.
