import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'qw_banner_ad.dart';
import 'qw_bottom_nav.dart';

/// Main tab shell: content + banner ad + bottom navigation.
class QwMainTabLayout extends StatelessWidget {
  const QwMainTabLayout({
    super.key,
    required this.navIndex,
    required this.onNavTap,
    required this.child,
  });

  final int navIndex;
  final ValueChanged<int> onNavTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        const QwBannerAd(),
        QwBottomNav(
          index: navIndex,
          onTap: onNavTap,
          onAdd: () => Modular.to.pushNamed('/drink/select'),
        ),
      ],
    );
  }
}
