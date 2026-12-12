import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/purchases/premium_sync.dart';
import 'package:qingbushui/core/purchases/purchase_gateway.dart';
import 'package:qingbushui/modules/me/me_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_harness.dart';

void main() {
  tearDown(() {
    PremiumSync.debugResetGateway();
  });

  testWidgets('settings can unlock Premium via mock lifetime purchase', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    PremiumSync.debugSetGateway(
      const NoopPurchaseGateway(
        available: true,
        purchaseResult: PurchaseOutcome.success,
      ),
    );

    await pumpL10nApp(tester, Scaffold(body: MeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    expect(find.text('Qing Water Premium'), findsOneWidget);
    expect(HydrationStore.of().isPremium, isFalse);

    await tester.tap(find.text('Qing Water Premium'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('premium-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('premium-purchase-button')));
    await tester.pumpAndSettle();

    expect(HydrationStore.of().premiumUnlocked, isTrue);
    expect(HydrationStore.of().isPremium, isTrue);
    expect(find.textContaining('Premium unlocked'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('premiumUnlocked'), isTrue);
  });

  testWidgets('debug preview toggle still unlocks isPremium', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    PremiumSync.debugSetGateway(const NoopPurchaseGateway(available: true));

    await pumpL10nApp(tester, Scaffold(body: MeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Qing Water Premium'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('premium-preview-toggle')));
    await tester.pumpAndSettle();

    expect(HydrationStore.of().premiumPreview, isTrue);
    expect(HydrationStore.of().isPremium, isTrue);
  });
}
