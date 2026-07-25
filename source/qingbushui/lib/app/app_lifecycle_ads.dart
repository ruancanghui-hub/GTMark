import 'package:flutter/widgets.dart';

import '../core/ads/app_open_ad_manager.dart';

/// Shows app open ads when returning from background (after cold start).
class AppLifecycleAds extends StatefulWidget {
  const AppLifecycleAds({super.key, required this.child});

  final Widget child;

  @override
  State<AppLifecycleAds> createState() => _AppLifecycleAdsState();
}

class _AppLifecycleAdsState extends State<AppLifecycleAds>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        AppOpenAdManager.instance.coldStartHandled) {
      AppOpenAdManager.instance.showAdIfAvailable();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
