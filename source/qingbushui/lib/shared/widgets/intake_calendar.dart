import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../core/hydration/models.dart';
import '../../core/hydration/stats_service.dart';
import '../../l10n/app_localizations.dart';

/// Month calendar highlighting goal completion for intake logs.
class IntakeCalendar extends StatelessWidget {
  const IntakeCalendar({
    super.key,
    required this.month,
    required this.records,
    required this.dailyGoalMl,
    required this.selectedDay,
    required this.onSelectDay,
    required this.onChangeMonth,
  });

  final DateTime month;
  final List<IntakeRecord> records;
  final int dailyGoalMl;
  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<DateTime> onChangeMonth;

  static const _stats = StatsService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday % 7; // Sunday-first grid
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);

    return Container(
      key: const ValueKey('intake-calendar'),
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: QwColors.primaryDeep.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => onChangeMonth(
                  DateTime(month.year, month.month - 1),
                ),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  l10n.calendarMonthTitle(month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: QwColors.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onChangeMonth(
                  DateTime(month.year, month.month + 1),
                ),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final label in l10n.calendarWeekdayLabels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: QwColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leading + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              if (index < leading) return const SizedBox.shrink();
              final day = index - leading + 1;
              final date = DateTime(month.year, month.month, day);
              final total = _stats.totalForDay(records, date);
              final met = dailyGoalMl > 0 && total >= dailyGoalMl;
              final partial = total > 0 && !met;
              final selected = date.year == selectedDay.year &&
                  date.month == selectedDay.month &&
                  date.day == selectedDay.day;
              final isToday = date == todayKey;

              Color bg;
              if (met) {
                bg = QwColors.primary.withValues(alpha: 0.88);
              } else if (partial) {
                bg = QwColors.aqua.withValues(alpha: 0.55);
              } else {
                bg = QwColors.surfaceBlue.withValues(alpha: 0.45);
              }

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onSelectDay(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? QwColors.ink
                            : isToday
                                ? QwColors.primaryDeep
                                : Colors.transparent,
                        width: selected || isToday ? 1.6 : 0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: met ? Colors.white : QwColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _LegendDot(color: QwColors.primary, label: l10n.calendarGoalMet),
              const SizedBox(width: 12),
              _LegendDot(
                color: QwColors.aqua.withValues(alpha: 0.8),
                label: l10n.calendarPartial,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: QwColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
