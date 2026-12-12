# iOS Home Widget — Qing Water

## What it shows

Small/medium Home Screen widget with today’s hydration percent and drank/goal text.

## App Group

`group.com.nightelf.qingbushui`

Must be enabled for both:

- Runner (`ios/Runner/Runner.entitlements`)
- QingWaterWidget (`ios/QingWaterWidget/QingWaterWidget.entitlements`)

In Apple Developer portal, create the same App Group and attach it to both App IDs if signing fails locally.

## Flutter sync

`HomeWidgetSync` writes keys via `home_widget` and refreshes widget kind `QingWaterWidget`.

Triggered on bootstrap and whenever `HydrationStore` notifies.

## Re-add Xcode target

If the target is missing:

```bash
cd ios
ruby scripts/add_qing_water_widget.rb
```

Then open `ios/Runner.xcworkspace`, select a simulator, and run the `QingWaterWidget` scheme once, or install the app and add the widget from the Home Screen gallery.
