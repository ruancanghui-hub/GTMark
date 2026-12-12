import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../hydration/models.dart';

/// Platform boundary for Apple Health / Health Connect water writes.
abstract class AppleHealthGateway {
  Future<bool> requestWriteAccess();

  Future<bool> writeIntake(IntakeRecord record);
}

/// No-op used in tests and unsupported platforms.
class NoopAppleHealthGateway implements AppleHealthGateway {
  const NoopAppleHealthGateway();

  @override
  Future<bool> requestWriteAccess() async => false;

  @override
  Future<bool> writeIntake(IntakeRecord record) async => false;
}

class PluginAppleHealthGateway implements AppleHealthGateway {
  PluginAppleHealthGateway({Health? health}) : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  static const _types = [HealthDataType.WATER];
  static const _permissions = [HealthDataAccess.WRITE];

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  bool get _supported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  @override
  Future<bool> requestWriteAccess() async {
    if (!_supported) return false;
    try {
      await _ensureConfigured();
      return await _health.requestAuthorization(
        _types,
        permissions: _permissions,
      );
    } catch (error, stackTrace) {
      debugPrint('Apple Health auth failed: $error');
      debugPrint('$stackTrace');
      return false;
    }
  }

  @override
  Future<bool> writeIntake(IntakeRecord record) async {
    if (!_supported || record.volumeMl <= 0) return false;
    try {
      await _ensureConfigured();
      final liters = record.volumeMl / 1000.0;
      final at = record.recordedAt;
      return await _health.writeHealthData(
        value: liters,
        type: HealthDataType.WATER,
        startTime: at,
        endTime: at,
        clientRecordId: record.id,
        recordingMethod: RecordingMethod.manual,
      );
    } catch (error, stackTrace) {
      debugPrint('Apple Health write failed: $error');
      debugPrint('$stackTrace');
      return false;
    }
  }
}
