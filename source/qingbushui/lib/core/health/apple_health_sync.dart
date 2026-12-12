import 'dart:async';

import 'package:flutter/foundation.dart';

import '../hydration/hydration_store.dart';
import '../hydration/models.dart';
import 'apple_health_gateway.dart';

/// Facade that mirrors [ReminderNotifications]: settings + store hooks call here.
class AppleHealthSync {
  AppleHealthSync._();

  static AppleHealthGateway _gateway = PluginAppleHealthGateway();

  @visibleForTesting
  static void debugSetGateway(AppleHealthGateway gateway) {
    _gateway = gateway;
  }

  @visibleForTesting
  static void debugResetGateway() {
    _gateway = PluginAppleHealthGateway();
  }

  static Future<bool> enableAndAuthorize() async {
    final store = HydrationStore.of();
    final ok = await _gateway.requestWriteAccess();
    await store.setAppleHealthEnabled(ok);
    return ok;
  }

  static Future<void> disable() async {
    await HydrationStore.of().setAppleHealthEnabled(false);
  }

  /// Fire-and-forget write when the user has enabled Health sync.
  static void enqueueWrite(IntakeRecord record) {
    unawaited(_writeIfEnabled(record));
  }

  static Future<bool> _writeIfEnabled(IntakeRecord record) async {
    try {
      final store = HydrationStore.of();
      if (!store.appleHealthEnabled) return false;
      return await _gateway.writeIntake(record);
    } catch (error, stackTrace) {
      debugPrint('Apple Health enqueue failed: $error');
      debugPrint('$stackTrace');
      return false;
    }
  }
}
