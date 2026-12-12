import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'l10n_test_harness.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:qingbushui/core/hydration/volume_format.dart';
import 'package:qingbushui/modules/home/home_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Today dashboard uses Option 2 home language', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();

    await pumpL10nApp(tester, Scaffold(body: HomeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    expect(find.text('Qing Water'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-title-nav')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-character-fill')),
      findsOneWidget,
    );
    expect(find.text('Daily Goal'), findsNothing);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Quick add'), findsOneWidget);
    expect(find.text('8 oz'), findsOneWidget);
    expect(find.text('20 oz'), findsOneWidget);
    expect(find.text('+ Drink'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('Today hero uses water fill progress instead of goal controls', (
    tester,
  ) async {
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
        dailyGoalMl: 1000,
        onboardingDone: true,
      ),
    );
    await HydrationStore.of().addIntake(
      drinkType: DrinkType.water,
      volumeMl: 500,
      at: DateTime.now(),
    );

    await pumpL10nApp(tester, Scaffold(body: HomeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-title-nav')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-character-fill')),
      findsOneWidget,
    );
    expect(find.text('50%'), findsWidgets);
    expect(find.text('Goal'), findsNothing);
    expect(find.byKey(const ValueKey('home-settings-button')), findsOneWidget);
  });

  testWidgets('Today dashboard shows recent intake records', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    await HydrationStore.of().addIntake(
      drinkType: DrinkType.water,
      volumeMl: VolumeFormat.mlFromOz(8),
      at: DateTime.now(),
    );

    await pumpL10nApp(tester, Scaffold(body: HomeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -360));
    await tester.pumpAndSettle();

    expect(find.text("Today's drinks"), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.textContaining('8'), findsWidgets);
  });

  testWidgets('Today dashboard follows global ml unit', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    await HydrationStore.of().setUnit(VolumeUnit.ml);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomeTab(onNavTap: (_) {})),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('237 ml'), findsOneWidget);
    expect(find.text('591 ml'), findsOneWidget);
    expect(find.textContaining('oz'), findsNothing);
  });

  testWidgets('Today shows day recap after crossing goal during session', (
    tester,
  ) async {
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

    await pumpL10nApp(tester, Scaffold(body: HomeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('day-recap-dialog')), findsNothing);

    await HydrationStore.of().addIntake(
      drinkType: DrinkType.water,
      volumeMl: 500,
      at: DateTime.now(),
    );
    // Sip/celebrate wave tickers may still be running — avoid pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const ValueKey('day-recap-dialog')), findsOneWidget);
  });

  testWidgets('Today shows richer day recap when goal is met', (tester) async {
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
      drinkType: DrinkType.tea,
      volumeMl: 500,
      at: DateTime.now(),
    );

    await pumpL10nApp(tester, Scaffold(body: HomeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('day-recap-dialog')), findsOneWidget);
    expect(find.text('Day recap'), findsOneWidget);
    expect(find.textContaining('Today’s intake'), findsOneWidget);
    expect(find.textContaining('Top drink:'), findsOneWidget);
    expect(find.textContaining('Tea'), findsOneWidget);
  });

  testWidgets('Today dashboard surfaces the last saved drink amount', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'lastDrinkVolumeMl': 414});
    await HydrationStore.init();

    await pumpL10nApp(tester, Scaffold(body: HomeTab(onNavTap: (_) {})));
    await tester.pumpAndSettle();

    expect(find.text('Last'), findsOneWidget);
    expect(find.text('14 oz'), findsOneWidget);
  });
}
