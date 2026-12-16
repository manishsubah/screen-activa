import 'package:flutter/material.dart';

abstract final class AppConstants {
  static const String appName = 'Screen Activa';
  static const String appVersion = '1.0.0';
  static const Size defaultWindowSize = Size(420, 640);
  static const Size minWindowSize = Size(380, 560);

  static const List<Duration> defaultTimerPresets = [
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(hours: 1),
    Duration(hours: 2),
    Duration(hours: 4),
  ];

  // Custom timer dialog.
  static const int customTimerDefaultMinutes = 45;
  static const int customTimerMaxHours = 12;
  static const int customTimerMaxMinutes = 55;
  static const int customTimerMinuteStep = 5;

  // Battery guard, in percent.
  static const int defaultBatteryThreshold = 20;
  static const int minBatteryThreshold = 5;
  static const int maxBatteryThreshold = 50;
  static const int batteryThresholdStep = 5;

  // How often background checks run.
  static const Duration sessionTickInterval = Duration(seconds: 1);
  static const Duration trayRefreshInterval = Duration(seconds: 30);
  static const Duration scheduleCheckInterval = Duration(seconds: 30);
  static const Duration batteryCheckInterval = Duration(minutes: 1);
}
