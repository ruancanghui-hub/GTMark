import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/l10n/app_locale.dart';
import 'package:qingbushui/modules/me/me_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_harness.dart';

void main() {
  test('AppLocale cycles zh → en → ja → zh', () {
    expect(AppLocale.zh.next, AppLocale.en);
    expect(AppLocale.en.next, AppLocale.ja);
    expect(AppLocale.ja.next, AppLocale.zh);
  });

  testWidgets('Settings language tile advances store locale each tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'locale': 'zh'});
    await HydrationStore.init();

    Future<void> pumpWith(AppLocale locale) async {
      await pumpL10nApp(
        tester,
        Scaffold(body: MeTab(onNavTap: (_) {})),
        locale: locale,
      );
      await tester.pumpAndSettle();
    }

    await pumpWith(AppLocale.zh);
    expect(find.text('中文'), findsOneWidget);
    await tester.tap(find.text('语言'));
    await tester.pumpAndSettle();
    expect(HydrationStore.of().locale, AppLocale.en);

    await pumpWith(AppLocale.en);
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(HydrationStore.of().locale, AppLocale.ja);

    await pumpWith(AppLocale.ja);
    expect(find.text('日本語'), findsOneWidget);
    await tester.tap(find.text('言語'));
    await tester.pumpAndSettle();
    expect(HydrationStore.of().locale, AppLocale.zh);
  });
}
