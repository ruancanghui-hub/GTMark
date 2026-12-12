import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:qingbushui/modules/stats/history_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_harness.dart';

void main() {
  testWidgets('Progress can switch to calendar logs view', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    await HydrationStore.of().saveProfile(
      const UserProfile(
        weightKg: 60,
        activityLevel: ActivityLevel.medium,
        dailyGoalMl: 500,
        onboardingDone: true,
      ),
    );
    await HydrationStore.of().addIntake(
      drinkType: DrinkType.water,
      volumeMl: 500,
    );

    await pumpL10nApp(tester, Scaffold(body: HistoryTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('progress-view-toggle')), findsOneWidget);
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('intake-calendar')), findsOneWidget);
    expect(find.byKey(const ValueKey('month-recap-card')), findsOneWidget);
    expect(find.text('Month overview'), findsOneWidget);
    expect(find.textContaining('goal days'), findsOneWidget);
    expect(find.text('Goal met'), findsOneWidget);
  });
}
