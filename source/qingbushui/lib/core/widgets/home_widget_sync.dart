import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../../l10n/app_localizations.dart';
import '../hydration/hydration_store.dart';
import '../hydration/volume_format.dart';

/// Syncs today's hydration summary to the iOS/Android home screen widget.
abstract final class HomeWidgetSync {
  static const appGroupId = 'group.com.nightelf.qingbushui';
  static const iOSWidgetName = 'QingWaterWidget';
  static const androidWidgetName = 'QingWaterWidget';

  static bool _configured = false;

  static Future<void> configure() async {
    if (_configured) return;
    if (kIsWeb) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      _configured = true;
    } catch (error, stackTrace) {
      debugPrint('HomeWidget configure skipped: $error');
      debugPrint('$stackTrace');
    }
  }

  static Future<void> sync([HydrationStore? store]) async {
    if (kIsWeb) return;
    await configure();
    if (!_configured && defaultTargetPlatform == TargetPlatform.iOS) {
      // Still try saving on Android without app group.
    }
    final hydration = store ?? HydrationStore.of();
    final goal = hydration.profile?.dailyGoalMl ?? VolumeFormat.mlFromOz(60);
    final drank = hydration.todayTotal();
    final percent = goal <= 0 ? 0 : ((drank / goal) * 100).round().clamp(0, 999);
    final unit = hydration.unit;
    final drankText = VolumeFormat.displayCompact(drank, unit);
    final goalText = VolumeFormat.displayCompact(goal, unit);
    final unitLabel = VolumeFormat.unitLabel(unit);

    try {
      await HomeWidget.saveWidgetData<int>('drank_ml', drank);
      await HomeWidget.saveWidgetData<int>('goal_ml', goal);
      await HomeWidget.saveWidgetData<int>('percent', percent);
      await HomeWidget.saveWidgetData<String>('drank_text', drankText);
      await HomeWidget.saveWidgetData<String>('goal_text', goalText);
      await HomeWidget.saveWidgetData<String>('unit_label', unitLabel);
      final l10n = AppLocalizations(hydration.locale);
      await HomeWidget.saveWidgetData<String>('title', l10n.appTitle);
      await HomeWidget.saveWidgetData<String>(
        'subtitle',
        l10n.tr('今日进度', "Today's progress", '今日の進捗'),
      );
      await HomeWidget.updateWidget(
        name: androidWidgetName,
        iOSName: iOSWidgetName,
      );
    } catch (error, stackTrace) {
      debugPrint('HomeWidget sync skipped: $error');
      debugPrint('$stackTrace');
    }
  }
}
