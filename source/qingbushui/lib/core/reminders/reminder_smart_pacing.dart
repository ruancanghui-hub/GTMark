/// Progress-aware reminder copy helpers (P2).
///
/// Scheduling stays on repeating daily slots; pacing only softens wording when
/// the user is already ahead of the time-of-day expectation.
library;

enum ReminderPaceLevel { behind, onTrack, ahead, goalMet }

abstract final class ReminderSmartPacing {
  static const aheadFactor = 0.85;

  static ReminderPaceLevel levelForSlot({
    required int todayTotalMl,
    required int dailyGoalMl,
    required int slotHour,
    required int slotMinute,
  }) {
    if (dailyGoalMl <= 0) return ReminderPaceLevel.onTrack;
    if (todayTotalMl >= dailyGoalMl) return ReminderPaceLevel.goalMet;

    final slotMinutes = (slotHour * 60 + slotMinute).clamp(0, 24 * 60);
    final expected =
        (dailyGoalMl * slotMinutes / (24 * 60)).round().clamp(0, dailyGoalMl);
    final aheadThreshold = (expected * aheadFactor).round();

    if (todayTotalMl >= aheadThreshold && expected > 0) {
      return ReminderPaceLevel.ahead;
    }
    if (todayTotalMl < (expected * 0.5).round() && expected > 0) {
      return ReminderPaceLevel.behind;
    }
    return ReminderPaceLevel.onTrack;
  }

  static String softBody({
    required ReminderPaceLevel level,
    required String defaultBody,
    required bool isZh,
    bool isJa = false,
  }) {
    String pick(String zh, String en, String ja) {
      if (isZh) return zh;
      if (isJa) return ja;
      return en;
    }

    return switch (level) {
      ReminderPaceLevel.goalMet => pick(
          '今日目标已完成。若口渴，再轻补一小口也很好。',
          'Today’s goal is met. A tiny optional sip is fine if you’re thirsty.',
          '今日の目標は達成済み。渇いたらもう一口で大丈夫。',
        ),
      ReminderPaceLevel.ahead => pick(
          '你今天补水节奏不错。想喝再喝一口就好。',
          'You’re ahead of today’s pacing. Sip only if you feel like it.',
          '今日のペースは順調。飲みたければもう一口でOK。',
        ),
      ReminderPaceLevel.behind => pick(
          '节奏有点落后了。现在补一小杯，很快就能追回来。',
          'A bit behind today’s pacing. A small glass now helps you catch up.',
          'ペースが少し遅れ気味。今の小さな一杯で取り戻せます。',
        ),
      ReminderPaceLevel.onTrack => defaultBody,
    };
  }
}
