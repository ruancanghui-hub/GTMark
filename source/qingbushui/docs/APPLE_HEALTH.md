# Apple Health / Health Connect — Qing Water

## Scope (P2)

- **Write-only** dietary water when the user enables sync in Settings → Apple Health.
- Each `addIntake` writes `volumeMl / 1000` liters with `clientRecordId = record.id`.
- Apple Watch can also surface hydration via the Health app; the dedicated companion is documented in `docs/APPLE_WATCH.md`.

## iOS

- Entitlement: `com.apple.developer.healthkit` on Runner
- Usage strings: `NSHealthShareUsageDescription`, `NSHealthUpdateUsageDescription`

## Android

- Permissions: `WRITE_HYDRATION` / `READ_HYDRATION`
- `MainActivity` extends `FlutterFragmentActivity`
- Health Connect permission rationale intent filters

## Code

- `lib/core/health/apple_health_gateway.dart` — plugin vs noop
- `lib/core/health/apple_health_sync.dart` — facade
- Settings: `/health/` (`HealthSettingsPage`)
