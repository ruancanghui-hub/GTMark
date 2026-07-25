import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app_open_ad_manager.dart';

/// Initializes Google Mobile Ads after UMP consent when applicable.
abstract final class MobileAdsBootstrap {
  static bool _initialized = false;
  static bool canRequestAds = false;

  static bool get isEnabled => !kIsWeb;

  static bool get isReady => _initialized && canRequestAds;

  static Future<void> initialize() async {
    if (!isEnabled || _initialized) return;

    try {
      canRequestAds = await _prepareConsentForAds();
      if (!canRequestAds) {
        _initialized = true;
        debugPrint('MobileAds: ads disabled by consent or platform.');
        return;
      }
      await MobileAds.instance.initialize();
      _initialized = true;
      AppOpenAdManager.instance.loadAd();
    } catch (error, stackTrace) {
      debugPrint('MobileAds initialization skipped: $error');
      debugPrint('$stackTrace');
      _initialized = true;
      canRequestAds = false;
    }
  }

  static Future<bool> _prepareConsentForAds() async {
    try {
      final completer = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {
              if (!completer.isCompleted) completer.complete();
            });
          } catch (error) {
            debugPrint('UMP consent form failed: $error');
            if (!completer.isCompleted) completer.complete();
          }
        },
        (error) {
          debugPrint('UMP consent info update failed: $error');
          if (!completer.isCompleted) completer.complete();
        },
      );

      await completer.future.timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          debugPrint('UMP consent timed out after 8s.');
        },
      );
      return ConsentInformation.instance.canRequestAds();
    } on MissingPluginException catch (error) {
      debugPrint('UMP plugin unavailable: $error');
      return kDebugMode;
    } catch (error) {
      debugPrint('UMP consent error: $error');
      return false;
    }
  }
}
