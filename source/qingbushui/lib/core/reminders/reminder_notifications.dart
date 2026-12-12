import '../hydration/hydration_store.dart';
import '../hydration/models.dart';
import '../hydration/volume_format.dart';
import 'local_reminder_notification_gateway.dart';
import 'reminder_notification_sync.dart';

class ReminderNotifications {
  ReminderNotifications._();

  static final _gateway = LocalReminderNotificationGateway.instance;
  static final _sync = ReminderNotificationSync(_gateway);

  static Future<void> initialize() => _gateway.initialize();

  static Future<bool> sync(
    ReminderPrefs prefs, {
    bool requestPermissions = false,
  }) async {
    var permitted = true;
    if (requestPermissions && prefs.enabled) {
      permitted = await _gateway.requestPermissions();
    }
    final store = _tryStore();
    final goal = store?.profile?.dailyGoalMl ?? VolumeFormat.mlFromOz(60);
    final total = store?.todayTotal() ?? 0;
    await _sync.sync(
      permitted ? prefs : prefs.copyWith(enabled: false),
      todayTotalMl: total,
      dailyGoalMl: goal,
    );
    return permitted;
  }

  static HydrationStore? _tryStore() {
    try {
      return HydrationStore.of();
    } catch (_) {
      return null;
    }
  }
}
