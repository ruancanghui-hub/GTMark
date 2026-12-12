import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/challenges/challenge_catalog.dart';
import 'package:qingbushui/core/challenges/challenge_progress.dart';
import 'package:qingbushui/core/characters/character_catalog.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const progress = ChallengeProgress();

  test('water-only challenge counts pure water goal days', () {
    final today = DateTime(2026, 12, 12);
    final records = [
      for (var i = 0; i < 3; i++)
        IntakeRecord(
          id: 'w$i',
          recordedAt: today.subtract(Duration(days: i)),
          drinkType: DrinkType.water,
          volumeMl: 2000,
        ),
    ];
    final challenge = ChallengeCatalog.byId('water_only_3')!;
    final status = progress.evaluate(
      challenge: challenge,
      records: records,
      dailyGoalMl: 2000,
      today: today,
    );
    expect(status.completed, isTrue);
    expect(status.current, 3);
  });

  test('morning sip challenge counts drinks before noon', () {
    final today = DateTime(2026, 12, 12, 18);
    final records = [
      for (var i = 0; i < 5; i++)
        IntakeRecord(
          id: 'm$i',
          recordedAt: DateTime(2026, 12, 12 - i, 9),
          drinkType: DrinkType.water,
          volumeMl: 250,
        ),
    ];
    final challenge = ChallengeCatalog.byId('morning_sip_5')!;
    final status = progress.evaluate(
      challenge: challenge,
      records: records,
      dailyGoalMl: 2000,
      today: today,
    );
    expect(status.completed, isTrue);
  });

  test('store unlocks reward characters when challenges complete', () async {
    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    final store = HydrationStore.of();
    await store.saveProfile(
      const UserProfile(
        weightKg: 60,
        activityLevel: ActivityLevel.medium,
        dailyGoalMl: 500,
        onboardingDone: true,
      ),
    );

    final today = DateTime.now();
    for (var i = 0; i < 3; i++) {
      await store.addIntake(
        drinkType: DrinkType.water,
        volumeMl: 500,
        at: DateTime(today.year, today.month, today.day).subtract(Duration(days: i)),
      );
    }

    expect(store.isCharacterUnlocked(CharacterCatalog.hero.id), isTrue);
    expect(store.isCharacterUnlocked('ripple'), isTrue);
  });
}
