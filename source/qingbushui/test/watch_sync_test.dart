import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:qingbushui/core/watch/watch_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(WatchSync.debugResetHandler);

  test('WatchSync.buildPayload mirrors today’s intake', () async {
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

    final payload = WatchSync.buildPayload();
    expect(payload['percent'], 25);
    expect(payload['drank_ml'], 250);
    expect(payload['goal_ml'], 1000);
    expect(payload['drank_text'], isA<String>());
    expect(payload['goal_text'], isA<String>());
    expect(payload['title'], isA<String>());
    expect(payload['subtitle'], isA<String>());
  });

  test('WatchSync.parseAddVolumeMl validates bounds', () {
    expect(WatchSync.parseAddVolumeMl({'volume_ml': 250}), 250);
    expect(WatchSync.parseAddVolumeMl({'volumeMl': 500}), 500);
    expect(WatchSync.parseAddVolumeMl({'volume_ml': 0}), isNull);
    expect(WatchSync.parseAddVolumeMl({'volume_ml': 9000}), isNull);
    expect(WatchSync.parseAddVolumeMl('bad'), isNull);
  });

  test('WatchSync.sync is safe without a native host', () async {
    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();

    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel(WatchSync.channelName),
      (call) async {
        calls.add(call);
        return true;
      },
    );

    await expectLater(WatchSync.sync(), completes);
    expect(calls, isEmpty); // non-iOS test host skips channel
  });
}
