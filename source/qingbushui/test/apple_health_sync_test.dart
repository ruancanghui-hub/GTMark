import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/core/health/apple_health_gateway.dart';
import 'package:qingbushui/core/health/apple_health_sync.dart';
import 'package:qingbushui/core/hydration/hydration_store.dart';
import 'package:qingbushui/core/hydration/models.dart';
import 'package:qingbushui/modules/health/health_settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n_test_harness.dart';

class _RecordingGateway implements AppleHealthGateway {
  bool authorizeResult = true;
  final writes = <IntakeRecord>[];

  @override
  Future<bool> requestWriteAccess() async => authorizeResult;

  @override
  Future<bool> writeIntake(IntakeRecord record) async {
    writes.add(record);
    return true;
  }
}

void main() {
  tearDown(() {
    AppleHealthSync.debugResetGateway();
  });

  test('addIntake writes to Health when sync is enabled', () async {
    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    final gateway = _RecordingGateway();
    AppleHealthSync.debugSetGateway(gateway);

    await HydrationStore.of().setAppleHealthEnabled(true);
    await HydrationStore.of().addIntake(
      drinkType: DrinkType.water,
      volumeMl: 250,
      at: DateTime(2026, 3, 12, 9),
    );
    await Future<void>.delayed(Duration.zero);

    expect(gateway.writes, hasLength(1));
    expect(gateway.writes.single.volumeMl, 250);
  });

  test('addIntake skips Health when sync is disabled', () async {
    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    final gateway = _RecordingGateway();
    AppleHealthSync.debugSetGateway(gateway);

    await HydrationStore.of().addIntake(
      drinkType: DrinkType.water,
      volumeMl: 250,
    );
    await Future<void>.delayed(Duration.zero);

    expect(gateway.writes, isEmpty);
  });

  testWidgets('settings can enable Apple Health via gateway auth', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await HydrationStore.init();
    final gateway = _RecordingGateway();
    AppleHealthSync.debugSetGateway(gateway);

    await pumpL10nApp(tester, const Scaffold(body: HealthSettingsPage()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('apple-health-card')), findsOneWidget);
    expect(find.text('Sync water logs'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(HydrationStore.of().appleHealthEnabled, isTrue);
    expect(find.textContaining('Health sync enabled'), findsOneWidget);
  });
}
