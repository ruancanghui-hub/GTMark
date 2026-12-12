import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../core/hydration/hydration_store.dart';
import '../../core/hydration/stats_service.dart';
import '../../core/hydration/volume_format.dart';
import '../../l10n/app_localizations.dart';

Future<void> showDayRecapDialog(
  BuildContext context, {
  required int percent,
  required int drankMl,
  required int streakDays,
  required TopDrinkStat? topDrink,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => DayRecapDialog(
      percent: percent,
      drankMl: drankMl,
      streakDays: streakDays,
      topDrink: topDrink,
    ),
  );
}

class DayRecapDialog extends StatelessWidget {
  const DayRecapDialog({
    super.key,
    required this.percent,
    required this.drankMl,
    required this.streakDays,
    required this.topDrink,
  });

  final int percent;
  final int drankMl;
  final int streakDays;
  final TopDrinkStat? topDrink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = HydrationStore.of();
    final volume = VolumeFormat.display(drankMl, store.unit);
    final drinkName = topDrink == null
        ? null
        : (topDrink!.label?.trim().isNotEmpty == true
            ? topDrink!.label!.trim()
            : l10n.drinkLabel(topDrink!.drinkType));

    return AlertDialog(
      key: const ValueKey('day-recap-dialog'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(l10n.dayRecapTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.dayRecapBody(percent.clamp(0, 999))),
          const SizedBox(height: 14),
          _RecapStat(
            icon: Icons.water_drop_rounded,
            label: l10n.dayRecapVolume(volume),
          ),
          _RecapStat(
            icon: Icons.local_fire_department_rounded,
            label: l10n.dayRecapStreak(streakDays),
          ),
          if (drinkName != null)
            _RecapStat(
              icon: Icons.emoji_food_beverage_rounded,
              label: l10n.dayRecapTopDrink(drinkName),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.gotIt),
        ),
      ],
    );
  }
}

class _RecapStat extends StatelessWidget {
  const _RecapStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: QwColors.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: QwColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
