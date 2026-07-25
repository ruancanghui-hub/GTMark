import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'admob_config.dart';
import 'mobile_ads_bootstrap.dart';

/// Loads and shows app open (splash) ads per AdMob app-open guidance.
class AppOpenAdManager {
  AppOpenAdManager._();

  static final instance = AppOpenAdManager._();

  static const _maxCacheDuration = Duration(hours: 4);
  static const _minShowInterval = Duration(hours: 4);

  AppOpenAd? _appOpenAd;
  bool _isShowingAd = false;
  DateTime? _loadTime;
  DateTime? _lastShownAt;
  bool coldStartHandled = false;

  bool get isAdAvailable {
    return _appOpenAd != null && !_isAdExpired;
  }

  bool get _isAdExpired {
    final loadedAt = _loadTime;
    if (loadedAt == null) return true;
    return DateTime.now().difference(loadedAt) > _maxCacheDuration;
  }

  bool get _shownTooRecently {
    final lastShown = _lastShownAt;
    return lastShown != null &&
        DateTime.now().difference(lastShown) < _minShowInterval;
  }

  void loadAd() {
    if (!MobileAdsBootstrap.canRequestAds) return;
    if (isAdAvailable) return;

    AppOpenAd.load(
      adUnitId: AdMobConfig.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd?.dispose();
          _loadTime = DateTime.now();
          _appOpenAd = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('AppOpenAd failed to load: $error');
          _appOpenAd = null;
          _loadTime = null;
        },
      ),
    );
  }

  Future<void> showAdIfAvailable({bool ignoreInterval = false}) async {
    if (!MobileAdsBootstrap.canRequestAds) return;

    if (!ignoreInterval && _shownTooRecently) {
      debugPrint('AppOpenAd skipped: shown within min interval.');
      return;
    }

    if (!isAdAvailable) {
      loadAd();
      return;
    }

    if (_isShowingAd) return;

    final ad = _appOpenAd!;
    _appOpenAd = null;
    _loadTime = null;
    _isShowingAd = true;
    _lastShownAt = DateTime.now();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) {},
      onAdDismissedFullScreenContent: (dismissedAd) {
        _isShowingAd = false;
        dismissedAd.dispose();
        loadAd();
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('AppOpenAd failed to show: $error');
        _isShowingAd = false;
        failedAd.dispose();
        loadAd();
      },
    );

    await ad.show();
  }

  Future<void> showColdStartAdIfAvailable() async {
    if (coldStartHandled) return;
    coldStartHandled = true;
    await showAdIfAvailable(ignoreInterval: true);
  }
}
