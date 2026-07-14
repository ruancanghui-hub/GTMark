import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:intl/intl.dart';

import '../../app/qing_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../core/hydration/hydration_store.dart';
import '../../core/hydration/models.dart';
import '../../core/hydration/volume_format.dart';
import '../../shared/assets/qw_assets.dart';
import '../../shared/visuals/qw_water_bottle_hero.dart';
import '../../shared/widgets/qw_asset_icon.dart';
import '../../shared/widgets/qw_bottom_nav.dart';
import '../../shared/widgets/qw_glass_chip.dart';
import '../../shared/widgets/qw_screen_shell.dart';
import '../../shared/widgets/water_progress_ring.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onNavTap});

  final ValueChanged<int> onNavTap;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final HydrationStore _store;

  @override
  void initState() {
    super.initState();
    _store = HydrationStore.of();
    _store.addListener(_onChange);
  }

  @override
  void dispose() {
    _store.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  Future<void> _quickAddOz(double oz) async {
    final volumeMl = VolumeFormat.mlFromOz(oz);
    await _store.addIntake(drinkType: DrinkType.water, volumeMl: volumeMl);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).recordLoggedVolume(VolumeFormat.display(volumeMl, _store.unit)),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = _store.profile?.dailyGoalMl ?? VolumeFormat.mlFromOz(60);
    final drank = _store.todayTotal();
    final progress = goal > 0 ? (drank / goal).clamp(0.0, 1.0) : 0.0;
    final pct = (progress * 100).round();
    final drankAmount = VolumeFormat.displayCompact(drank, _store.unit);
    final goalAmount = VolumeFormat.displayCompact(goal, _store.unit);
    final unitLabel = VolumeFormat.unitLabel(_store.unit);

    return QwScreenShell(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
              children: [
                _HomeHeader(),
                const SizedBox(height: 16),
                _GoalPill(goalAmount: goalAmount, unitLabel: unitLabel),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    QwGlassChip(
                      asset: QwAssets.navToday,
                      label: AppLocalizations.of(context).navToday,
                    ),
                    QwGlassChip(
                      asset: QwAssets.settingDailyGoal,
                      label: AppLocalizations.of(context).goal,
                    ),
                    QwGlassChip(
                      asset: QwAssets.settingReminder,
                      label: AppLocalizations.of(context).reminder,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Center(child: QwWaterBottleHero(progress: progress, size: 224)),
                const SizedBox(height: 4),
                _TodayTitleRow(percent: pct),
                const SizedBox(height: 12),
                _HydrationCard(
                  progress: progress,
                  drankAmount: drankAmount,
                  goalAmount: goalAmount,
                  unitLabel: unitLabel,
                  onDrink: () => Modular.to.pushNamed('/drink/select'),
                ),
                const SizedBox(height: 16),
                _QuickAddPanel(
                  onTap: _quickAddOz,
                  unit: _store.unit,
                  lastDrinkVolumeMl: _store.lastDrinkVolumeMl,
                ),
                const SizedBox(height: 18),
                _RecentDrinks(records: _todayRecords(), unit: _store.unit),
              ],
            ),
          ),
          QwBottomNav(
            index: 0,
            onTap: widget.onNavTap,
            onAdd: () => Modular.to.pushNamed('/drink/select'),
          ),
        ],
      ),
    );
  }

  List<IntakeRecord> _todayRecords() {
    final now = DateTime.now();
    return _store.records
        .where((record) {
          return record.recordedAt.year == now.year &&
              record.recordedAt.month == now.month &&
              record.recordedAt.day == now.day;
        })
        .take(4)
        .toList();
  }
}

class _QuickAddPanel extends StatelessWidget {
  const _QuickAddPanel({
    required this.onTap,
    required this.unit,
    required this.lastDrinkVolumeMl,
  });

  final Future<void> Function(double) onTap;
  final VolumeUnit unit;
  final int? lastDrinkVolumeMl;

  static const _amounts = [8.0, 12.0, 16.0, 20.0];

  @override
  Widget build(BuildContext context) {
    final lastOz = lastDrinkVolumeMl == null
        ? null
        : VolumeFormat.ozFromMl(lastDrinkVolumeMl!);
    final amounts = lastOz == null
        ? _amounts
        : [
            lastOz,
            ..._amounts.where((oz) => oz.round() != lastOz.round()).take(3),
          ];
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: QwColors.primaryDeep.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              AppLocalizations.of(context).quickAdd,
              style: TextStyle(
                color: QwColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < amounts.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: i == 0 ? 0 : 4,
                      right: i == amounts.length - 1 ? 0 : 4,
                    ),
                    child: _QuickCupButton(
                      oz: amounts[i],
                      unit: unit,
                      onTap: onTap,
                      isLast: lastOz != null && i == 0,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickCupButton extends StatelessWidget {
  const _QuickCupButton({
    required this.oz,
    required this.unit,
    required this.onTap,
    required this.isLast,
  });

  final double oz;
  final VolumeUnit unit;
  final Future<void> Function(double) onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final volumeMl = VolumeFormat.mlFromOz(oz);
    final amount = VolumeFormat.display(volumeMl, unit);
    return _PressableScale(
      onTap: () => onTap(oz),
      child: Container(
        height: 88,
        decoration: BoxDecoration(
          color: QwColors.surfaceBlue.withValues(alpha: 0.64),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLast)
              const Text(
                'Last',
                style: TextStyle(
                  color: QwColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            if (isLast) const SizedBox(height: 1),
            QwAssetIcon(
              asset: QwAssets.quickCupForOz(oz),
              label: '$amount quick add cup',
              size: 42,
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: const TextStyle(
                color: QwColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text(
              'Q',
              style: TextStyle(
                color: QwColors.primary,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          AppLocalizations.of(context).appTitle,
          style: TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Spacer(),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.28),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: QwAssetIcon(
              asset: QwAssets.settingReminder,
              label: AppLocalizations.of(context).reminder,
              size: 28,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalPill extends StatelessWidget {
  const _GoalPill({required this.goalAmount, required this.unitLabel});

  final String goalAmount;
  final String unitLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: QwColors.primaryDeep.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          QwAssetIcon(
            asset: QwAssets.settingDailyGoal,
            label: l10n.dailyGoal,
            size: 28,
          ),
          const SizedBox(width: 10),
          Text(
            AppLocalizations.of(context).dailyGoal,
            style: TextStyle(
              color: Color(0xFFB2BECC),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            '$goalAmount $unitLabel',
            style: const TextStyle(
              color: QwColors.primary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayTitleRow extends StatelessWidget {
  const _TodayTitleRow({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          AppLocalizations.of(context).navToday,
          style: TextStyle(
            color: QwColors.ink,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(
              AppLocalizations.of(context).hydrationDashboard,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: QwColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Text(
          '$percent%',
          style: const TextStyle(
            color: QwColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _HydrationCard extends StatelessWidget {
  const _HydrationCard({
    required this.progress,
    required this.drankAmount,
    required this.goalAmount,
    required this.unitLabel,
    required this.onDrink,
  });

  final double progress;
  final String drankAmount;
  final String goalAmount;
  final String unitLabel;
  final VoidCallback onDrink;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: QwGradients.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: QwColors.primaryDeep.withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).appTagline,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$drankAmount / $goalAmount $unitLabel',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 116,
                  height: 36,
                  child: FilledButton(
                    onPressed: onDrink,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD66B),
                      foregroundColor: QwColors.ink,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context).drinkButton,
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 104,
            height: 104,
            child: WaterProgressRing(
              progress: progress,
              centerLabel: '${(progress * 100).round()}%',
              subtitle: '',
              compact: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _PressableScale extends StatefulWidget {
  const _PressableScale({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<_PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.97 : 1,
        child: widget.child,
      ),
    );
  }
}

class _RecentDrinks extends StatelessWidget {
  const _RecentDrinks({required this.records, required this.unit});

  final List<IntakeRecord> records;
  final VolumeUnit unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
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
              Expanded(
                child: Text(
                  AppLocalizations.of(context).todaysDrinks,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: QwColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                records.isEmpty
                    ? AppLocalizations.of(context).noRecords
                    : AppLocalizations.of(context).recentCount(records.length),
                style: const TextStyle(
                  color: QwColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (records.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                AppLocalizations.of(context).emptyTodayHint,
                style: TextStyle(
                  color: QwColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            ...records.map(
              (record) => _DrinkRecordRow(record: record, unit: unit),
            ),
        ],
      ),
    );
  }
}

class _DrinkRecordRow extends StatelessWidget {
  const _DrinkRecordRow({required this.record, required this.unit});

  final IntakeRecord record;
  final VolumeUnit unit;

  @override
  Widget build(BuildContext context) {
    final recordAsset = QwAssets.drinkIconFor(record.drinkType);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: QwColors.surfaceBlue,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: QwAssetIcon(
              asset: recordAsset ?? QwAssets.drinkWaterGlass,
              label: '${_drinkLabel(context, record.drinkType)} record icon',
              size: 38,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _drinkLabel(context, record.drinkType),
                  style: const TextStyle(
                    color: QwColors.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('HH:mm').format(record.recordedAt),
                  style: const TextStyle(
                    color: QwColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            VolumeFormat.display(record.volumeMl, unit),
            style: const TextStyle(
              color: QwColors.primary,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  static String _drinkLabel(BuildContext context, DrinkType type) {
    return AppLocalizations.of(context).drinkLabel(type);
  }
}
