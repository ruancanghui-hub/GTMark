import 'models.dart';

class TopDrinkStat {
  const TopDrinkStat({
    required this.drinkType,
    required this.volumeMl,
    this.label,
  });

  final DrinkType drinkType;
  final int volumeMl;
  final String? label;
}

class MonthHydrationSummary {
  const MonthHydrationSummary({
    required this.totalMl,
    required this.goalDays,
    required this.loggedDays,
    required this.daysCounted,
  });

  final int totalMl;
  final int goalDays;
  final int loggedDays;
  final int daysCounted;

  int get averageMl =>
      daysCounted == 0 ? 0 : (totalMl / daysCounted).round();
}

class StatsService {
  const StatsService();

  int totalForDay(List<IntakeRecord> records, DateTime day) {
    return records
        .where((r) => _isSameDay(r.recordedAt, day))
        .fold<int>(0, (sum, r) => sum + r.volumeMl);
  }

  List<int> totalsForDays(List<IntakeRecord> records, List<DateTime> days) {
    return days.map((d) => totalForDay(records, d)).toList();
  }

  int streakDays(List<IntakeRecord> records, int dailyGoalMl, DateTime today) {
    var streak = 0;
    var cursor = DateTime(today.year, today.month, today.day);
    while (true) {
      final total = totalForDay(records, cursor);
      if (total < (dailyGoalMl * 0.8).round()) break;
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Aggregates today's drinks by type (+ custom label) and returns the top volume.
  TopDrinkStat? topDrinkForDay(List<IntakeRecord> records, DateTime day) {
    final totals = <String, TopDrinkStat>{};
    for (final record in records) {
      if (!_isSameDay(record.recordedAt, day)) continue;
      final key = '${record.drinkType.index}|${record.label ?? ''}';
      final existing = totals[key];
      totals[key] = TopDrinkStat(
        drinkType: record.drinkType,
        label: record.label,
        volumeMl: (existing?.volumeMl ?? 0) + record.volumeMl,
      );
    }
    if (totals.isEmpty) return null;
    return totals.values.reduce((a, b) => a.volumeMl >= b.volumeMl ? a : b);
  }

  MonthHydrationSummary monthSummary({
    required List<IntakeRecord> records,
    required DateTime month,
    required int dailyGoalMl,
    DateTime? asOf,
  }) {
    final asOfDay = asOf ?? DateTime.now();
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0).day;
    final endDay =
        (asOfDay.year == month.year && asOfDay.month == month.month)
            ? asOfDay.day.clamp(1, lastDayOfMonth)
            : lastDayOfMonth;

    var total = 0;
    var goalDays = 0;
    var loggedDays = 0;
    for (var d = 1; d <= endDay; d++) {
      final day = DateTime(month.year, month.month, d);
      final dayTotal = totalForDay(records, day);
      total += dayTotal;
      if (dayTotal > 0) loggedDays += 1;
      if (dayTotal >= dailyGoalMl) goalDays += 1;
    }

    return MonthHydrationSummary(
      totalMl: total,
      goalDays: goalDays,
      loggedDays: loggedDays,
      daysCounted: endDay,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
