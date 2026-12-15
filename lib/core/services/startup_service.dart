import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract interface class StartupService {
  Future<void> initialize();
  Future<bool> isEnabled();
  Future<void> setEnabled(bool enabled);
}

final class DesktopStartupService implements StartupService {
  bool _initialized = false;

  bool get _isDesktop =>
      !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

  @override
  Future<void> initialize() async {
    if (!_isDesktop || _initialized) {
      return;
    }
    final packageInfo = await PackageInfo.fromPlatform();
    launchAtStartup.setup(
      appName: packageInfo.appName,
      appPath: Platform.resolvedExecutable,
    );
    _initialized = true;
  }

  @override
  Future<bool> isEnabled() async {
    if (!_isDesktop) {
      return false;
    }
    await initialize();
    return launchAtStartup.isEnabled();
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    if (!_isDesktop) {
      return;
    }
    await initialize();
    if (enabled) {
      await launchAtStartup.enable();
    } else {
      await launchAtStartup.disable();
    }
  }
}
