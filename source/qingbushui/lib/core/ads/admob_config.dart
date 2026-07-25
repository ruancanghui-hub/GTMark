import 'package:flutter/foundation.dart';

/// AdMob identifiers for Qing Water.
///
/// Debug builds use Google's official test ad units to comply with AdMob policy
/// during development. Release builds use production units.
abstract final class AdMobConfig {
  static const appId = 'ca-app-pub-1210970407399902~7290090789';

  static const _productionAppOpen = 'ca-app-pub-1210970407399902/2037764108';
  static const _productionBanner = 'ca-app-pub-1210970407399902/9963787361';

  static const _testAppOpen = 'ca-app-pub-3940256099942544/3419835294';
  static const _testBanner = 'ca-app-pub-3940256099942544/6300978111';

  static String get appOpenAdUnitId =>
      kDebugMode ? _testAppOpen : _productionAppOpen;

  static String get bannerAdUnitId =>
      kDebugMode ? _testBanner : _productionBanner;
}
