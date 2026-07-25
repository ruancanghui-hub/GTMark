import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/ads/admob_config.dart';
import '../../core/ads/mobile_ads_bootstrap.dart';

/// Anchored adaptive banner shown above the main bottom navigation.
class QwBannerAd extends StatefulWidget {
  const QwBannerAd({super.key});

  @override
  State<QwBannerAd> createState() => _QwBannerAdState();
}

class _QwBannerAdState extends State<QwBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  double? _lastWidth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (_lastWidth != width) {
      _lastWidth = width.toDouble();
      _loadBanner(width);
    }
  }

  Future<void> _loadBanner(int width) async {
    if (!MobileAdsBootstrap.canRequestAds) return;

    _bannerAd?.dispose();
    _bannerAd = null;
    _isLoaded = false;

    final size =
        await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;

    final banner = BannerAd(
      adUnitId: AdMobConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _bannerAd = null;
            _isLoaded = false;
          });
        },
      ),
    );

    _bannerAd = banner;
    await banner.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (!_isLoaded || ad == null) {
      return const SizedBox.shrink();
    }

    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ),
    );
  }
}
