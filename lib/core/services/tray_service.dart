// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/utils/duration_formatter.dart';
import 'package:tray_manager/legacy.dart';
import 'package:window_manager/legacy.dart';

abstract interface class TrayService {
  /// Creates the tray icon. Status updates sent before this completes are
  /// dropped, so callers must send the current status afterwards.
  Future<void> initialize({
    required VoidCallback onToggle,
    required ValueChanged<Duration> onStartPreset,
    required VoidCallback onShowWindow,
    required VoidCallback onQuit,
  });

  Future<void> updateStatus({
    required bool isActive,
    required String statusSummary,
  });

  Future<void> dispose();
}

final class DesktopTrayService with TrayListener implements TrayService {
  VoidCallback? _onToggle;
  ValueChanged<Duration>? _onStartPreset;
  VoidCallback? _onShowWindow;
  VoidCallback? _onQuit;
  bool _initialized = false;

  bool get _isDesktop =>
      !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

  @override
  Future<void> initialize({
    required VoidCallback onToggle,
    required ValueChanged<Duration> onStartPreset,
    required VoidCallback onShowWindow,
    required VoidCallback onQuit,
  }) async {
    if (!_isDesktop || _initialized) {
      return;
    }

    _onToggle = onToggle;
    _onStartPreset = onStartPreset;
    _onShowWindow = onShowWindow;
    _onQuit = onQuit;

    trayManager.addListener(this);
    await trayManager.setIcon(
      Platform.isMacOS
          ? 'assets/icons/tray_icon_macos.png'
          : 'assets/icons/tray_icon_windows.png',
      isTemplate: Platform.isMacOS,
    );
    _initialized = true;
  }

  @override
  Future<void> updateStatus({
    required bool isActive,
    required String statusSummary,
  }) async {
    if (!_isDesktop || !_initialized) {
      return;
    }

    if (Platform.isMacOS) {
      await trayManager.setTitle(isActive ? 'ON' : 'OFF');
    }
    await trayManager.setToolTip(
      '${AppConstants.appName} — $statusSummary',
    );

    final presetItems = AppConstants.defaultTimerPresets
        .map(
          (duration) => MenuItem(
            key: 'preset_${duration.inMinutes}',
            label: 'Keep awake for ${DurationFormatter.formatPresetLabel(duration)}',
          ),
        )
        .toList();

    final menu = Menu(
      items: [
        MenuItem(
          key: 'status',
          label: 'Status: $statusSummary',
          disabled: true,
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'toggle',
          label: isActive ? 'Deactivate Screen Activa' : 'Activate Indefinitely',
        ),
        MenuItem.submenu(
          key: 'presets',
          label: 'Quick Timer',
          submenu: Menu(items: presetItems),
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'show',
          label: 'Open ${AppConstants.appName}',
        ),
        MenuItem(
          key: 'quit',
          label: 'Quit',
        ),
      ],
    );

    await trayManager.setContextMenu(menu);
  }

  @override
  void onTrayIconMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    final key = menuItem.key;
    if (key == null) {
      return;
    }
    if (key == 'toggle') {
      _onToggle?.call();
      return;
    }
    if (key == 'show') {
      _onShowWindow?.call();
      return;
    }
    if (key == 'quit') {
      _onQuit?.call();
      return;
    }
    if (key.startsWith('preset_')) {
      final minutes = int.tryParse(key.replaceFirst('preset_', ''));
      if (minutes != null) {
        _onStartPreset?.call(Duration(minutes: minutes));
      }
    }
  }

  @override
  Future<void> dispose() async {
    if (!_isDesktop || !_initialized) {
      return;
    }
    trayManager.removeListener(this);
    await trayManager.destroy();
    _initialized = false;
  }
}

Future<void> showDesktopWindow() async {
  if (kIsWeb || !(Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
    return;
  }
  await windowManager.show();
  await windowManager.focus();
}

/// Sizes and places the window. [revealDesktopWindow] shows it once there is
/// something to see.
Future<void> configureDesktopWindow() async {
  if (kIsWeb || !(Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
    return;
  }
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: AppConstants.defaultWindowSize,
    minimumSize: AppConstants.minWindowSize,
    center: true,
    title: AppConstants.appName,
  );

  await windowManager.waitUntilReadyToShow(windowOptions);
}

/// Shows the window after Flutter has drawn its first frame.
Future<void> revealDesktopWindow() async {
  if (kIsWeb || !(Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
    return;
  }
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  if (Platform.isMacOS) {
    // MainFlutterWindow starts fully transparent.
    await windowManager.setOpacity(1);
  }
  await showDesktopWindow();
}
