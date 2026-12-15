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

  static const int defaultBatteryThreshold = 20;
}
