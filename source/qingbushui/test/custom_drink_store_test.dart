import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('custom drinks persist and can be deleted', () async {
    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    final store = HydrationStore.of();

    final drink = await store.addCustomDrink(
      name: 'Lemon fizz',
      defaultOz: 12,
      fillColor: 0xFFFFA726,
    );
    expect(store.customDrinks, hasLength(1));
    expect(drink.name, 'Lemon fizz');

    await HydrationStore.init();
    expect(HydrationStore.of().customDrinks.single.name, 'Lemon fizz');

    final deleted = await HydrationStore.of().deleteCustomDrink(drink.id);
    expect(deleted, isTrue);
    expect(HydrationStore.of().customDrinks, isEmpty);
  });

  test('intake can store a custom display label', () async {
    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    await HydrationStore.of().addIntake(
      drinkType: DrinkType.custom,
      volumeMl: 300,
      label: 'Lemon fizz',
    );
    expect(HydrationStore.of().records.single.label, 'Lemon fizz');
  });
}
