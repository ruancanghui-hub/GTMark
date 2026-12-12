# Apple Watch companion — Qing Water

## What it shows

A watchOS companion that mirrors today’s hydration percent and drank/goal text from the iPhone app.

## Why WatchConnectivity (not App Group)

App Groups are shared only within one device. Phone ↔ Watch must use `WCSession` (`updateApplicationContext`).

Keys match the Home Widget contract:

| Key | Type | Meaning |
| --- | --- | --- |
| `percent` | int | 0–999 |
| `drank_text` / `goal_text` | string | Compact volume |
| `title` / `subtitle` | string | Localized labels |

## Architecture

1. Flutter `WatchSync` builds the payload and calls MethodChannel `com.nightelf.qingbushui/watch` → `syncHydration`.
2. iOS `WatchConnectivityBridge` (Runner) pushes `WCSession.updateApplicationContext`.
3. Watch app `WatchSessionModel` applies `receivedApplicationContext` and drives SwiftUI `ContentView`.

Triggered on bootstrap and whenever `HydrationStore` notifies (same cadence as Home Widget).

## Bundle IDs

- iPhone: `com.nightelf.qingbushui`
- Watch: `com.nightelf.qingbushui.watch`
- Team: `JH8478GAY6`

In Apple Developer, create the Watch App ID and enable it under the same team. Companion App Bundle ID in Watch `Info.plist` is `com.nightelf.qingbushui`.

## Re-add Xcode target

```bash
cd ios
ruby scripts/add_qing_water_watch.rb
```

Then open `ios/Runner.xcworkspace`, select an Apple Watch simulator paired with an iPhone simulator, and run the `Runner` scheme (Watch content embeds automatically).

## Out of scope (this slice)

- Quick-add intake from the Watch
- Complications
- Independent watchOS (runs without iPhone) — `WKRunsIndependentlyOfCompanionApp` is `false`
