import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../hydration/hydration_store.dart';
import '../hydration/volume_format.dart';

/// Pushes today's hydration snapshot to the Apple Watch companion via WCSession.
abstract final class WatchSync {
  static const channelName = 'com.nightelf.qingbushui/watch';
  static const MethodChannel _channel = MethodChannel(channelName);

  /// Builds the application-context payload shared with watchOS.
  static Map<String, Object> buildPayload([HydrationStore? store]) {
    final hydration = store ?? HydrationStore.of();
    final goal = hydration.profile?.dailyGoalMl ?? VolumeFormat.mlFromOz(60);
    final drank = hydration.todayTotal();
    final percent =
        goal <= 0 ? 0 : ((drank / goal) * 100).round().clamp(0, 999);
    final unit = hydration.unit;
    final l10n = AppLocalizations(hydration.locale);
    return {
      'percent': percent,
      'drank_ml': drank,
      'goal_ml': goal,
      'drank_text': VolumeFormat.displayCompact(drank, unit),
      'goal_text': VolumeFormat.displayCompact(goal, unit),
      'unit_label': VolumeFormat.unitLabel(unit),
      'title': l10n.appTitle,
      'subtitle': l10n.tr('今日进度', "Today's progress", '今日の進捗'),
    };
  }

  static Future<void> sync([HydrationStore? store]) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    final payload = buildPayload(store);
    try {
      await _channel.invokeMethod<bool>('syncHydration', payload);
    } on MissingPluginException {
      // Host without WatchConnectivity bridge (tests / Android-only builds).
    } catch (error, stackTrace) {
      debugPrint('Watch sync skipped: $error');
      debugPrint('$stackTrace');
    }
  }
}
