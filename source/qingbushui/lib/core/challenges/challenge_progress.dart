import '../hydration/models.dart';
import '../hydration/stats_service.dart';
import 'challenge_catalog.dart';

class ChallengeStatus {
  const ChallengeStatus({
    required this.challengeId,
    required this.current,
    required this.target,
    required this.completed,
  });

  final String challengeId;
  final int current;
  final int target;
  final bool completed;

  double get progress => target <= 0 ? 0 : (current / target).clamp(0.0, 1.0);
}

/// Pure evaluation of challenge progress from intake history.
class ChallengeProgress {
  const ChallengeProgress({this.stats = const StatsService()});

  final StatsService stats;

  List<ChallengeStatus> evaluateAll({
    required List<IntakeRecord> records,
    required int dailyGoalMl,
    DateTime? today,
  }) {
    final now = today ?? DateTime.now();
    return ChallengeCatalog.all
        .map(
          (challenge) => evaluate(
            challenge: challenge,
            records: records,
            dailyGoalMl: dailyGoalMl,
            today: now,
          ),
        )
        .toList(growable: false);
  }

  ChallengeStatus evaluate({
    required ChallengeDef challenge,
    required List<IntakeRecord> records,
    required int dailyGoalMl,
    required DateTime today,
  }) {
    final current = switch (challenge.kind) {
      ChallengeKind.waterOnly => _countWaterOnlyGoalDays(
          records,
          dailyGoalMl,
          today,
          challenge.targetCount,
        ),
      ChallengeKind.morningSip => _countMorningSipDays(
          records,
          today,
          challenge.targetCount,
        ),
      ChallengeKind.streak => stats
          .streakDays(records, dailyGoalMl, today)
          .clamp(0, challenge.targetCount),
      ChallengeKind.goalDays => _countGoalDays(
          records,
          dailyGoalMl,
          today,
          challenge.targetCount,
        ),
    };

    return ChallengeStatus(
      challengeId: challenge.id,
      current: current,
      target: challenge.targetCount,
      completed: current >= challenge.targetCount,
    );
  }

  int _countGoalDays(
    List<IntakeRecord> records,
    int dailyGoalMl,
    DateTime today,
    int lookback,
  ) {
    var count = 0;
    for (var i = 0; i < lookback * 3; i++) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: i));
      if (stats.totalForDay(records, day) >= dailyGoalMl) {
        count += 1;
        if (count >= lookback) return lookback;
      }
    }
    return count.clamp(0, lookback);
  }

  int _countWaterOnlyGoalDays(
    List<IntakeRecord> records,
    int dailyGoalMl,
    DateTime today,
    int lookback,
  ) {
    var count = 0;
    for (var i = 0; i < lookback * 3; i++) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: i));
      final dayRecords = records.where((r) => _sameDay(r.recordedAt, day));
      if (dayRecords.isEmpty) continue;
      final onlyWater = dayRecords.every((r) => r.drinkType == DrinkType.water);
      final total = dayRecords.fold<int>(0, (sum, r) => sum + r.volumeMl);
      if (onlyWater && total >= dailyGoalMl) {
        count += 1;
        if (count >= lookback) return lookback;
      }
    }
    return count.clamp(0, lookback);
  }

  int _countMorningSipDays(
    List<IntakeRecord> records,
    DateTime today,
    int lookback,
  ) {
    var count = 0;
    for (var i = 0; i < lookback * 3; i++) {
      final day = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: i));
      final hasMorning = records.any(
        (r) => _sameDay(r.recordedAt, day) && r.recordedAt.hour < 12,
      );
      if (hasMorning) {
        count += 1;
        if (count >= lookback) return lookback;
      }
    }
    return count.clamp(0, lookback);
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
