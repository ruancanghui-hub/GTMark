import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:qingbushui/core/reminders/reminder_notification_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    await HydrationStore.init();
  });

  test(
    'sync cancels old notifications before scheduling enabled slots',
    () async {
      final gateway = _FakeReminderGateway();

      await ReminderNotificationSync(gateway).sync(const ReminderPrefs());

      expect(gateway.calls.first, 'cancelAll');
      expect(gateway.scheduledIds, [101, 102, 103, 104]);
    },
  );

  test('sync only cancels when reminders are disabled', () async {
    final gateway = _FakeReminderGateway();

    await ReminderNotificationSync(
      gateway,
    ).sync(const ReminderPrefs(enabled: false));

    expect(gateway.calls, ['cancelAll']);
    expect(gateway.scheduledIds, isEmpty);
  });

  test('sync softens bodies when intake is ahead of pacing', () async {
    final gateway = _FakeReminderGateway();

    await ReminderNotificationSync(gateway).sync(
      const ReminderPrefs(),
      todayTotalMl: 2000,
      dailyGoalMl: 2000,
    );

    expect(gateway.scheduledIds, [101, 102, 103, 104]);
    expect(
      gateway.bodies.every((body) => body.contains('goal is met')),
      isTrue,
    );
  });
}

class _FakeReminderGateway implements ReminderNotificationGateway {
  final calls = <String>[];
  final scheduledIds = <int>[];
  final bodies = <String>[];

  @override
  Future<void> cancelAll() async {
    calls.add('cancelAll');
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    calls.add('schedule:$id');
    scheduledIds.add(id);
    bodies.add(body);
  }
}
