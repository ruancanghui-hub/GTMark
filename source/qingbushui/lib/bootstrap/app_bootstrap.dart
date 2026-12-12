import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../app/app_module.dart';
import '../app/app_widget.dart';
import '../core/hydration/hydration_store.dart';
import '../core/reminders/reminder_notifications.dart';
import '../core/watch/watch_sync.dart';
import '../core/widgets/home_widget_sync.dart';

Future<void> appBootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HydrationStore.init();
  await HomeWidgetSync.configure();
  await WatchSync.configure();
  HydrationStore.of().addListener(_onHydrationChanged);
  unawaited(HomeWidgetSync.sync());
  unawaited(WatchSync.sync());
  runApp(ModularApp(module: AppModule(), child: const AppWidget()));
  unawaited(_initializeRemindersSafely());
}

void _onHydrationChanged() {
  unawaited(HomeWidgetSync.sync());
  unawaited(WatchSync.sync());
  unawaited(_resyncRemindersSafely());
}

Future<void> _resyncRemindersSafely() async {
  try {
    await ReminderNotifications.sync(
      HydrationStore.of().reminders,
      requestPermissions: false,
    );
  } catch (error, stackTrace) {
    debugPrint('Reminder resync skipped: $error');
    debugPrint('$stackTrace');
  }
}

Future<void> _initializeRemindersSafely() async {
  try {
    await ReminderNotifications.initialize();
    await ReminderNotifications.sync(HydrationStore.of().reminders);
  } catch (error, stackTrace) {
    debugPrint('Reminder initialization skipped: $error');
    debugPrint('$stackTrace');
  }
}
