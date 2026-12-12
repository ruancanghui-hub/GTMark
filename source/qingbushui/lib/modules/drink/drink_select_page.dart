import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app/qing_theme.dart';
import '../../core/hydration/drink_catalog.dart';
import '../../core/hydration/hydration_store.dart';
import '../../core/hydration/models.dart';
import '../../core/hydration/volume_format.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/assets/qw_assets.dart';
import '../../shared/widgets/qw_asset_icon.dart';
import '../../shared/widgets/qw_glass_chip.dart';
import '../../shared/widgets/qw_screen_shell.dart';

class DrinkSelectPage extends StatelessWidget {
  const DrinkSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HydrationStore.of();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final unit = store.unit;
        final lastDrinkOz = store.lastDrinkVolumeMl == null
            ? null
            : VolumeFormat.ozFromMl(store.lastDrinkVolumeMl!);
        final presets = DrinkCatalog.all();
        final water = presets.where((p) => p.section == 'WATER').toList();
        final other = presets.where((p) => p.section == 'OTHER').toList();
        final customs = store.customDrinks;

        return Scaffold(
          body: QwScreenShell(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: _Header(
                    onBack: () => Modular.to.pop(),
                    title: l10n.chooseYourSip,
                    onAddCustom: () => Modular.to.pushNamed('/drink/custom'),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                    children: [
                      _HeroCard(title: l10n.buildYourCup),
                      const SizedBox(height: 22),
                      _section(
                        context,
                        l10n.sectionWater,
                        water,
                        unit: unit,
                        lastDrinkOz: lastDrinkOz,
                        isWater: true,
                      ),
                      const SizedBox(height: 26),
                      _section(
                        context,
                        l10n.sectionOther,
                        other,
                        unit: unit,
                        lastDrinkOz: lastDrinkOz,
                        isWater: false,
                      ),
                      const SizedBox(height: 26),
                      _customSection(
                        context,
                        customs,
                        unit: unit,
                        lastDrinkOz: lastDrinkOz,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _customSection(
    BuildContext context,
    List<CustomDrink> customs, {
    required VolumeUnit unit,
    required double? lastDrinkOz,
  }) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.sectionCustom,
                style: const TextStyle(
                  color: QwColors.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                ),
              ),
            ),
            QwGlassChip(
              asset: QwAssets.drinkWaterBottle,
              label: l10n.choicesCount(customs.length),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (customs.isEmpty)
          _AddCustomCard(
            onTap: () => Modular.to.pushNamed('/drink/custom'),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.76,
            ),
            itemCount: customs.length + 1,
            itemBuilder: (_, i) {
              if (i == customs.length) {
                return _AddCustomCard(
                  onTap: () => Modular.to.pushNamed('/drink/custom'),
                );
              }
              final drink = customs[i];
              final displayOz = lastDrinkOz ?? drink.defaultOz;
              return _CustomDrinkItem(
                drink: drink,
                amount: VolumeFormat.display(
                  VolumeFormat.mlFromOz(displayOz),
                  unit,
                ),
                onTap: () => Modular.to.pushNamed(
                  '/drink/slide',
                  arguments: {
                    'type': DrinkType.custom.index,
                    'oz': displayOz,
                    'label': drink.id,
                    'displayName': drink.name,
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<DrinkPreset> items, {
    required VolumeUnit unit,
    required double? lastDrinkOz,
    required bool isWater,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: QwColors.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                ),
              ),
            ),
            const SizedBox(width: 10),
            QwGlassChip(
              asset: isWater ? QwAssets.drinkWaterGlass : QwAssets.drinkCoffee,
              label: AppLocalizations.of(context).choicesCount(items.length),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.76,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) =>
              _drinkItem(context, items[i], unit, lastDrinkOz),
        ),
      ],
    );
  }

  Widget _drinkItem(
    BuildContext context,
    DrinkPreset preset,
    VolumeUnit unit,
    double? lastDrinkOz,
  ) {
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final label = l10n.drinkPresetLabel(preset.labelKey);
        final color = Color(preset.fillColor);
        final asset = QwAssets.drinkIconFor(preset.type, label: label);
        final displayOz = lastDrinkOz ?? preset.defaultOz;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Modular.to.pushNamed(
              '/drink/slide',
              arguments: {
                'type': preset.type.index,
                'oz': displayOz,
                'label': preset.labelKey,
              },
            ),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(24),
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
                children: [
                  SizedBox(
                    height: 64,
                    width: 64,
                    child: asset == null
                        ? Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  color.withValues(alpha: 0.16),
                                  color.withValues(alpha: 0.34),
                                ],
                              ),
                            ),
                            child: Icon(
                              IconData(
                                preset.icon,
                                fontFamily: 'MaterialIcons',
                              ),
                              color: color,
                              size: 29,
                            ),
                          )
                        : QwAssetIcon(
                            asset: asset,
                            label: '$label crystal drink icon',
                            size: 64,
                          ),
                  ),
                  const SizedBox(height: 9),
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: QwColors.ink,
                          fontSize: 12,
                          height: 1.08,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    VolumeFormat.display(
                      VolumeFormat.mlFromOz(displayOz),
                      unit,
                    ),
                    style: const TextStyle(
                      color: QwColors.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CustomDrinkItem extends StatelessWidget {
  const _CustomDrinkItem({
    required this.drink,
    required this.amount,
    required this.onTap,
  });

  final CustomDrink drink;
  final String amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(drink.fillColor);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white),
          ),
          child: Column(
            children: [
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.22),
                ),
                child: Icon(Icons.local_drink_rounded, color: color, size: 30),
              ),
              const SizedBox(height: 9),
              Expanded(
                child: Center(
                  child: Text(
                    drink.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: QwColors.ink,
                      fontSize: 12,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Text(
                amount,
                style: const TextStyle(
                  color: QwColors.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddCustomCard extends StatefulWidget {
  const _AddCustomCard({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AddCustomCard> createState() => _AddCustomCardState();
}

class _AddCustomCardState extends State<_AddCustomCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      key: const ValueKey('add-custom-drink'),
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.96 : 1,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: QwColors.primary.withValues(alpha: 0.35),
              width: 1.4,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: QwColors.primary, size: 34),
              const SizedBox(height: 8),
              Text(
                l10n.addCustomDrink,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  color: QwColors.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.title,
    required this.onAddCustom,
  });

  final VoidCallback onBack;
  final String title;
  final VoidCallback onAddCustom;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.white.withValues(alpha: 0.36),
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Material(
          color: Colors.white.withValues(alpha: 0.28),
          shape: const CircleBorder(),
          child: IconButton(
            key: const ValueKey('header-add-custom-drink'),
            tooltip: AppLocalizations.of(context).createCustomDrink,
            onPressed: onAddCustom,
            icon: const Icon(Icons.add_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 156,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: QwGradients.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: QwColors.primaryDeep.withValues(alpha: 0.18),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.pickDrinkHint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 8 * (1 - value)),
                child: Opacity(opacity: value.clamp(0, 1), child: child),
              );
            },
            child: QwAssetIcon(
              asset: QwAssets.drinkSelectHero,
              label: AppLocalizations.of(context).buildYourCup,
              size: 132,
            ),
          ),
        ],
      ),
    );
  }
}
