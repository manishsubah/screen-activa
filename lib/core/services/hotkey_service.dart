import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';

abstract interface class HotkeyService {
  Future<void> registerToggleShortcut(VoidCallback onPressed);
  Future<void> unregisterAll();
}

final class DesktopHotkeyService implements HotkeyService {
  HotKey? _registeredKey;

  bool get _isDesktop =>
      !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

  @override
  Future<void> registerToggleShortcut(VoidCallback onPressed) async {
    if (!_isDesktop) {
      return;
    }
    await unregisterAll();

    final hotKey = HotKey(
      key: PhysicalKeyboardKey.keyA,
      modifiers: [
        HotKeyModifier.alt,
        HotKeyModifier.shift,
      ],
      scope: HotKeyScope.system,
    );

    await hotKeyManager.register(
      hotKey,
      keyDownHandler: (_) => onPressed(),
    );
    _registeredKey = hotKey;
  }

  @override
  Future<void> unregisterAll() async {
    if (!_isDesktop) {
      return;
    }
    if (_registeredKey != null) {
      await hotKeyManager.unregister(_registeredKey!);
      _registeredKey = null;
    }
  }
}
