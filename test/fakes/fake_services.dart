import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:screen_activa/core/services/hotkey_service.dart';
import 'package:screen_activa/core/services/power_service.dart';
import 'package:screen_activa/core/services/startup_service.dart';
import 'package:screen_activa/core/services/storage_service.dart';
import 'package:screen_activa/core/services/tray_service.dart';
import 'package:screen_activa/core/services/wake_lock_service.dart';

final class FakeWakeLockService implements WakeLockService {
  bool enabled = false;
  int enableCalls = 0;
  int disableCalls = 0;

  @override
  Future<void> enable() async {
    enabled = true;
    enableCalls++;
  }

  @override
  Future<void> disable() async {
    enabled = false;
    disableCalls++;
  }

  @override
  Future<bool> isEnabled() async => enabled;
}

final class FakeTrayService implements TrayService {
  bool lastActive = false;
  String lastSummary = 'Inactive';
  int updateCalls = 0;

  @override
  Future<void> initialize({
    required VoidCallback onToggle,
    required ValueChanged<Duration> onStartPreset,
    required VoidCallback onShowWindow,
    required VoidCallback onQuit,
  }) async {}

  @override
  Future<void> updateStatus({
    required bool isActive,
    required String statusSummary,
  }) async {
    lastActive = isActive;
    lastSummary = statusSummary;
    updateCalls++;
  }

  @override
  Future<void> dispose() async {}
}

final class InMemoryStorageService implements StorageService {
  final Map<String, Object> _store = {};

  @override
  Future<String?> getString(String key) async => _store[key] as String?;

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<bool?> getBool(String key) async => _store[key] as bool?;

  @override
  Future<void> setBool(String key, bool value) async {
    _store[key] = value;
  }

  @override
  Future<int?> getInt(String key) async => _store[key] as int?;

  @override
  Future<void> setInt(String key, int value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}

final class FakePowerService implements PowerService {
  FakePowerService({
    this.snapshot = const PowerSnapshot(
      batteryLevel: 100,
      source: PowerSource.pluggedIn,
    ),
  });

  PowerSnapshot snapshot;
  // ignore: close_sinks
  final StreamController<PowerSource> controller =
      StreamController<PowerSource>.broadcast();

  Future<void> dispose() => controller.close();

  @override
  Future<PowerSnapshot> getSnapshot() async => snapshot;

  @override
  Stream<PowerSource> watchPowerSource() => controller.stream;
}

final class FakeStartupService implements StartupService {
  bool enabled = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> setEnabled(bool enabled) async {
    this.enabled = enabled;
  }
}

final class FakeHotkeyService implements HotkeyService {
  bool registered = false;

  @override
  Future<void> registerToggleShortcut(VoidCallback onPressed) async {
    registered = true;
  }

  @override
  Future<void> unregisterAll() async {
    registered = false;
  }
}
