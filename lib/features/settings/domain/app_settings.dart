import 'package:flutter/material.dart';

import 'package:screen_activa/core/constants/app_constants.dart';

@immutable
final class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.batteryGuardEnabled = true,
    this.batteryThreshold = AppConstants.defaultBatteryThreshold,
    this.pauseOnUnplug = false,
    this.launchAtStartup = false,
    this.globalHotkeyEnabled = true,
  });

  final ThemeMode themeMode;
  final bool batteryGuardEnabled;
  final int batteryThreshold;
  final bool pauseOnUnplug;
  final bool launchAtStartup;
  final bool globalHotkeyEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? batteryGuardEnabled,
    int? batteryThreshold,
    bool? pauseOnUnplug,
    bool? launchAtStartup,
    bool? globalHotkeyEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      batteryGuardEnabled: batteryGuardEnabled ?? this.batteryGuardEnabled,
      batteryThreshold: batteryThreshold ?? this.batteryThreshold,
      pauseOnUnplug: pauseOnUnplug ?? this.pauseOnUnplug,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
      globalHotkeyEnabled: globalHotkeyEnabled ?? this.globalHotkeyEnabled,
    );
  }
}
