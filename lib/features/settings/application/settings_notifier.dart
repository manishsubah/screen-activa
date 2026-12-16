import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/services/hotkey_service.dart';
import 'package:screen_activa/core/services/power_service.dart';
import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/core/services/startup_service.dart';
import 'package:screen_activa/core/services/storage_service.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/settings/domain/app_settings.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const String _themeModeKey = 'settings_theme_mode';
  static const String _batteryGuardKey = 'settings_battery_guard';
  static const String _batteryThresholdKey = 'settings_battery_threshold';
  static const String _pauseOnUnplugKey = 'settings_pause_on_unplug';
  static const String _launchAtStartupKey = 'settings_launch_at_startup';
  static const String _globalHotkeyKey = 'settings_global_hotkey';

  StreamSubscription<PowerSource>? _powerSubscription;
  Timer? _batteryPollTimer;

  StorageService get _storage => ref.read(storageServiceProvider);
  PowerService get _powerService => ref.read(powerServiceProvider);
  StartupService get _startupService => ref.read(startupServiceProvider);
  HotkeyService get _hotkeyService => ref.read(hotkeyServiceProvider);

  @override
  AppSettings build() {
    ref.onDispose(() {
      unawaited(_powerSubscription?.cancel());
      _batteryPollTimer?.cancel();
    });
    // Deferred because it needs the state returned below.
    unawaited(Future<void>.microtask(_initialize));
    return _readSaved();
  }

  /// Read synchronously so the first frame already uses the saved theme.
  AppSettings _readSaved() {
    try {
      final themeName = _storage.getString(_themeModeKey);
      final batteryGuard = _storage.getBool(_batteryGuardKey);
      final threshold = _storage.getInt(_batteryThresholdKey);
      final pauseOnUnplug = _storage.getBool(_pauseOnUnplugKey);
      final launchAtStartup = _storage.getBool(_launchAtStartupKey);
      final globalHotkey = _storage.getBool(_globalHotkeyKey);

      return AppSettings(
        themeMode: _parseThemeMode(themeName),
        batteryGuardEnabled: batteryGuard ?? true,
        batteryThreshold: threshold ?? AppConstants.defaultBatteryThreshold,
        pauseOnUnplug: pauseOnUnplug ?? false,
        launchAtStartup: launchAtStartup ?? false,
        globalHotkeyEnabled: globalHotkey ?? true,
      );
    } catch (_) {
      // Keep defaults when a stored value has an unexpected type.
      return const AppSettings();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _storage.setString(_themeModeKey, mode.name);
  }

  Future<void> setBatteryGuardEnabled(bool enabled) async {
    state = state.copyWith(batteryGuardEnabled: enabled);
    await _storage.setBool(_batteryGuardKey, enabled);
    await checkPowerGuard();
  }

  Future<void> setBatteryThreshold(int threshold) async {
    final clamped = threshold.clamp(
      AppConstants.minBatteryThreshold,
      AppConstants.maxBatteryThreshold,
    );
    state = state.copyWith(batteryThreshold: clamped);
    await _storage.setInt(_batteryThresholdKey, clamped);
    await checkPowerGuard();
  }

  Future<void> setPauseOnUnplug(bool enabled) async {
    state = state.copyWith(pauseOnUnplug: enabled);
    await _storage.setBool(_pauseOnUnplugKey, enabled);
    await checkPowerGuard();
  }

  /// Returns whether the system accepted the change. The setting always ends
  /// up showing what the system reports.
  Future<bool> setLaunchAtStartup(bool enabled) async {
    try {
      await _startupService.setEnabled(enabled);
    } catch (_) {
      // Reported through the return value below.
    }
    await _syncLaunchAtStartup();
    return state.launchAtStartup == enabled;
  }

  Future<void> setGlobalHotkeyEnabled(bool enabled) async {
    state = state.copyWith(globalHotkeyEnabled: enabled);
    await _storage.setBool(_globalHotkeyKey, enabled);
    await _syncHotkey();
  }

  /// Pauses the active session when a power rule is violated, and resumes a
  /// paused one once no rule is violated any more.
  Future<void> checkPowerGuard() async {
    final session = ref.read(awakeSessionProvider);
    if (!session.isActive && !session.pausedByBatteryGuard) {
      return;
    }
    final notifier = ref.read(awakeSessionProvider.notifier);
    if (!state.batteryGuardEnabled && !state.pauseOnUnplug) {
      await notifier.resumeFromBatteryGuard();
      return;
    }

    final snapshot = await _powerService.getSnapshot();
    final unpluggedViolation =
        state.pauseOnUnplug && snapshot.source == PowerSource.battery;
    final lowBatteryViolation = state.batteryGuardEnabled &&
        snapshot.source == PowerSource.battery &&
        snapshot.batteryLevel <= state.batteryThreshold;

    if (unpluggedViolation || lowBatteryViolation) {
      await notifier.pauseForBatteryGuard();
    } else if (snapshot.source != PowerSource.unknown) {
      // An unknown source is a failed reading, not a recovery.
      await notifier.resumeFromBatteryGuard();
    }
  }

  Future<void> _initialize() async {
    await _syncHotkey();
    _powerSubscription = _powerService.watchPowerSource().listen((_) {
      unawaited(checkPowerGuard());
    });
    _batteryPollTimer = Timer.periodic(AppConstants.batteryCheckInterval, (_) {
      unawaited(checkPowerGuard());
    });
    await _syncLaunchAtStartup();
  }

  Future<void> _syncLaunchAtStartup() async {
    var enabled = false;
    try {
      enabled = await _startupService.isEnabled();
    } catch (_) {
      // Unsupported platforms cannot launch at startup.
    }
    state = state.copyWith(launchAtStartup: enabled);
    await _storage.setBool(_launchAtStartupKey, enabled);
  }

  Future<void> _syncHotkey() async {
    try {
      if (state.globalHotkeyEnabled) {
        await _hotkeyService.registerToggleShortcut(() {
          unawaited(ref.read(awakeSessionProvider.notifier).toggleIndefinite());
        });
      } else {
        await _hotkeyService.unregisterAll();
      }
    } catch (_) {
      // Non-fatal on unsupported platforms.
    }
  }

  ThemeMode _parseThemeMode(String? name) {
    return switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}
