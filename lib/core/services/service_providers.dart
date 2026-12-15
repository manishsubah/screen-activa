import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/core/services/hotkey_service.dart';
import 'package:screen_activa/core/services/power_service.dart';
import 'package:screen_activa/core/services/startup_service.dart';
import 'package:screen_activa/core/services/storage_service.dart';
import 'package:screen_activa/core/services/tray_service.dart';
import 'package:screen_activa/core/services/wake_lock_service.dart';

/// Current time source, overridable in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final wakeLockServiceProvider = Provider<WakeLockService>(
  (ref) => const WakeLockServiceImpl(),
);

final storageServiceProvider = Provider<StorageService>(
  (ref) => throw UnimplementedError(
    'storageServiceProvider must be overridden in ProviderScope.',
  ),
);

final trayServiceProvider = Provider<TrayService>((ref) {
  final service = DesktopTrayService();
  ref.onDispose(service.dispose);
  return service;
});

final powerServiceProvider = Provider<PowerService>(
  (ref) => BatteryPlusPowerService(),
);

final startupServiceProvider = Provider<StartupService>(
  (ref) => DesktopStartupService(),
);

final hotkeyServiceProvider = Provider<HotkeyService>((ref) {
  final service = DesktopHotkeyService();
  ref.onDispose(service.unregisterAll);
  return service;
});
