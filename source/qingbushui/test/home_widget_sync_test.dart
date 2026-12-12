import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:qingbushui/core/widgets/home_widget_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('HomeWidgetSync.sync is safe without a native host', () async {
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
      volumeMl: 250,
    );

    await expectLater(HomeWidgetSync.sync(), completes);
    expect(HomeWidgetSync.iOSWidgetName, 'QingWaterWidget');
    expect(HomeWidgetSync.appGroupId, 'group.com.nightelf.qingbushui');
  });
}
