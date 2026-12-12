import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../hydration/hydration_store.dart';
import '../hydration/models.dart';
import '../hydration/volume_format.dart';

/// Pushes today's hydration snapshot to the Apple Watch companion via WCSession,
/// and handles Watch → phone quick-add messages.
abstract final class WatchSync {
  static const channelName = 'com.nightelf.qingbushui/watch';
  static const MethodChannel _channel = MethodChannel(channelName);

  static bool _handlerAttached = false;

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

  /// Parses a Watch quick-add message into milliliters (null if invalid).
  static int? parseAddVolumeMl(Object? arguments) {
    if (arguments is! Map) return null;
    final raw = arguments['volume_ml'] ?? arguments['volumeMl'];
    final volume = switch (raw) {
      int value => value,
      num value => value.round(),
      String value => int.tryParse(value),
      _ => null,
    };
    if (volume == null || volume <= 0 || volume > 5000) return null;
    return volume;
  }

  static Future<void> configure() async {
    if (_handlerAttached) return;
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    _channel.setMethodCallHandler(_onMethodCall);
    _handlerAttached = true;
  }

  static Future<Object?> _onMethodCall(MethodCall call) async {
    if (call.method != 'onWatchAddIntake') {
      throw PlatformException(code: 'unimplemented', message: call.method);
    }
    final volumeMl = parseAddVolumeMl(call.arguments);
    if (volumeMl == null) {
      return {'ok': false, 'error': 'invalid_volume'};
    }
    final store = HydrationStore.of();
    await store.addIntake(
      drinkType: DrinkType.water,
      volumeMl: volumeMl,
      note: 'watch',
    );
    final context = buildPayload(store);
    // Push refreshed snapshot back to the Watch.
    await sync(store);
    return {'ok': true, 'context': context};
  }

  static Future<void> sync([HydrationStore? store]) async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    await configure();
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

  /// Test-only: clear handler latch.
  @visibleForTesting
  static void debugResetHandler() {
    _handlerAttached = false;
    _channel.setMethodCallHandler(null);
  }
}
