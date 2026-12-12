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
4. Watch quick-add (`+250` / `+500`) uses `sendMessage` when reachable, else `transferUserInfo`. Phone bridge forwards `onWatchAddIntake` to Flutter → `HydrationStore.addIntake`, then pushes a fresh context (and replies with `context` when using `sendMessage`).

Triggered on bootstrap and whenever `HydrationStore` notifies (same cadence as Home Widget).

## Bundle IDs / App Group

- iPhone: `com.nightelf.qingbushui`
- Watch: `com.nightelf.qingbushui.watch`
- Watch Widgets: `com.nightelf.qingbushui.watch.widgets`
- Watch App Group (complications): `group.com.nightelf.qingbushui.watch`
- Team: `JH8478GAY6`

In Apple Developer, create the Watch App ID + Widget Extension ID, attach App Group `group.com.nightelf.qingbushui.watch` to both Watch targets. Companion App Bundle ID in Watch `Info.plist` is `com.nightelf.qingbushui`.

## Complications

WidgetKit accessory families (circular / corner / inline / rectangular) read the same snapshot keys from the Watch App Group. `WatchSessionModel` persists on each WCSession update and calls `WidgetCenter.reloadAllTimelines()`.

## Re-add Xcode target

```bash
cd ios
ruby scripts/add_qing_water_watch.rb
```

Then open `ios/Runner.xcworkspace`, select an Apple Watch simulator paired with an iPhone simulator, and run the `Runner` scheme (Watch content embeds automatically).

## Out of scope (this slice)

- Live Activities / Smart Stack deep links
- Independent watchOS (runs without iPhone) — `WKRunsIndependentlyOfCompanionApp` is `false`
- Custom volume picker on Watch (fixed +250 / +500 ml)
