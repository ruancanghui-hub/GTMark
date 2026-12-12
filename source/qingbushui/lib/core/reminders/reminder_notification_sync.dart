import '../../l10n/app_locale.dart';
import '../hydration/hydration_store.dart';
import '../hydration/models.dart';
import 'reminder_schedule_planner.dart';
import 'reminder_smart_pacing.dart';

abstract class ReminderNotificationGateway {
  Future<void> cancelAll();

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  });
}

class ReminderNotificationSync {
  const ReminderNotificationSync(this.gateway);

  final ReminderNotificationGateway gateway;

  Future<void> sync(
    ReminderPrefs prefs, {
    int? todayTotalMl,
    int? dailyGoalMl,
  }) async {
    await gateway.cancelAll();
    final locale = HydrationStore.currentLocale();
    final total = todayTotalMl;
    final goal = dailyGoalMl;

    for (final slot in ReminderSchedulePlanner.dailySlots(
      prefs,
      locale: locale,
    )) {
      var body = slot.body;
      if (total != null && goal != null) {
        final level = ReminderSmartPacing.levelForSlot(
          todayTotalMl: total,
          dailyGoalMl: goal,
          slotHour: slot.hour,
          slotMinute: slot.minute,
        );
        body = ReminderSmartPacing.softBody(
          level: level,
          defaultBody: slot.body,
          isZh: locale == AppLocale.zh,
          isJa: locale == AppLocale.ja,
        );
      }
      await gateway.scheduleDaily(
        id: slot.id,
        title: slot.title,
        body: body,
        hour: slot.hour,
        minute: slot.minute,
      );
    }
  }
}
