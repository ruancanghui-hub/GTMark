import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app/qing_theme.dart';
import '../../core/ads/app_open_ad_manager.dart';
import '../../core/hydration/hydration_store.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/visuals/qw_water_bottle_hero.dart';
import '../../shared/widgets/qw_screen_shell.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.redirectOnReady = true});

  final bool redirectOnReady;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    if (!widget.redirectOnReady) return;
    unawaited(_boot());
  }

  Future<void> _boot() async {
    AppOpenAdManager.instance.loadAd();

    final minSplash = Future<void>.delayed(const Duration(milliseconds: 800));
    final deadline = DateTime.now().add(const Duration(milliseconds: 1500));

    while (!AppOpenAdManager.instance.isAdAvailable &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }

    await minSplash;

    if (!mounted) return;
    await AppOpenAdManager.instance.showColdStartAdIfAvailable();
    if (!mounted) return;
    _goNext();
  }

  void _goNext() {
    final store = HydrationStore.of();
    if (store.profile?.onboardingDone == true) {
      Modular.to.navigate('/main/');
    } else {
      Modular.to.navigate('/onboarding/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: QwScreenShell(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const QwWaterBottleHero(progress: 0.62, size: 190),
              const SizedBox(height: 22),
              Text(
                l10n.appTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.appTagline,
                style: const TextStyle(
                  color: QwColors.surface,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 30),
              const SizedBox(
                width: 38,
                height: 38,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
