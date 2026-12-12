import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/modules/drink/custom_drink_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_harness.dart';

void main() {
  testWidgets('custom drink page validates name and saves drink', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();

    await pumpL10nApp(tester, const CustomDrinkPage());
    await tester.pumpAndSettle();

    expect(find.text('Create custom drink'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('custom-drink-save')));
    await tester.pump();
    expect(find.text('Please enter a drink name'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('custom-drink-name')),
      'Mint tea',
    );
    await tester.tap(find.byKey(const ValueKey('custom-drink-save')));
    await tester.pumpAndSettle();

    expect(HydrationStore.of().customDrinks.single.name, 'Mint tea');
  });
}
