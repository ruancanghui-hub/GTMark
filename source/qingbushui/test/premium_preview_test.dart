import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/modules/me/me_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_harness.dart';

void main() {
  testWidgets('settings can toggle local Premium preview without IAP', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();

    await pumpL10nApp(tester, Scaffold(body: MeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    expect(find.text('Qing Water Premium'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(HydrationStore.of().premiumPreview, isFalse);

    await tester.tap(find.text('Qing Water Premium'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('premium-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('premium-preview-toggle')));
    await tester.pumpAndSettle();

    expect(HydrationStore.of().premiumPreview, isTrue);
    expect(find.text('Preview on'), findsWidgets);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('premiumPreview'), isTrue);
  });
}
