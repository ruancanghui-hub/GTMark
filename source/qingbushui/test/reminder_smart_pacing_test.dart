import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/reminders/reminder_smart_pacing.dart';

void main() {
  test('marks goalMet when intake reaches daily goal', () {
    expect(
      ReminderSmartPacing.levelForSlot(
        todayTotalMl: 2000,
        dailyGoalMl: 2000,
        slotHour: 21,
        slotMinute: 30,
      ),
      ReminderPaceLevel.goalMet,
    );
  });

  test('marks ahead when intake beats expected fraction of the day', () {
    // 12:00 expects ~50% of goal; 1000ml of 2000 is on the line of 85%*1000.
    expect(
      ReminderSmartPacing.levelForSlot(
        todayTotalMl: 900,
        dailyGoalMl: 2000,
        slotHour: 12,
        slotMinute: 0,
      ),
      ReminderPaceLevel.ahead,
    );
  });

  test('marks behind when intake is under half of expected', () {
    expect(
      ReminderSmartPacing.levelForSlot(
        todayTotalMl: 100,
        dailyGoalMl: 2000,
        slotHour: 18,
        slotMinute: 0,
      ),
      ReminderPaceLevel.behind,
    );
  });

  test('softBody keeps default when on track', () {
    expect(
      ReminderSmartPacing.softBody(
        level: ReminderPaceLevel.onTrack,
        defaultBody: 'Default',
        isZh: false,
      ),
      'Default',
    );
  });

  test('softBody rewrites ahead and goalMet copy', () {
    expect(
      ReminderSmartPacing.softBody(
        level: ReminderPaceLevel.ahead,
        defaultBody: 'Default',
        isZh: false,
      ),
      contains('ahead'),
    );
    expect(
      ReminderSmartPacing.softBody(
        level: ReminderPaceLevel.goalMet,
        defaultBody: 'Default',
        isZh: false,
      ),
      contains('goal is met'),
    );
  });
}
