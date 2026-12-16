import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:screen_activa/app/app.dart';
import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/design_system/atoms/theme/app_color_schemes.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';

import 'fakes/fake_services.dart';

void main() {
  testWidgets('ScreenActivaApp renders and toggles session', (tester) async {
    final fakeWakeLock = FakeWakeLockService();
    final fakeTray = FakeTrayService();
    final fakeStorage = InMemoryStorageService();
    final fakePower = FakePowerService();
    final fakeStartup = FakeStartupService();
    final fakeHotkey = FakeHotkeyService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wakeLockServiceProvider.overrideWithValue(fakeWakeLock),
          trayServiceProvider.overrideWithValue(fakeTray),
          storageServiceProvider.overrideWithValue(fakeStorage),
          powerServiceProvider.overrideWithValue(fakePower),
          startupServiceProvider.overrideWithValue(fakeStartup),
          hotkeyServiceProvider.overrideWithValue(fakeHotkey),
        ],
        child: const ScreenActivaApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Keep Awake Indefinitely'), findsOneWidget);

    await tester.tap(find.text('Keep Awake Indefinitely'));
    await tester.pump();

    expect(find.text('Deactivate'), findsOneWidget);
    expect(fakeWakeLock.enabled, isTrue);

    await tester.tap(find.text('Deactivate'));
    await tester.pump();

    expect(find.text('Keep Awake Indefinitely'), findsOneWidget);
    expect(fakeWakeLock.enabled, isFalse);
  });

  testWidgets('tray shows a session started before it was ready',
      (tester) async {
    final fakeTray = FakeTrayService()..ready = Completer<void>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wakeLockServiceProvider.overrideWithValue(FakeWakeLockService()),
          trayServiceProvider.overrideWithValue(fakeTray),
          storageServiceProvider.overrideWithValue(InMemoryStorageService()),
          powerServiceProvider.overrideWithValue(FakePowerService()),
          startupServiceProvider.overrideWithValue(FakeStartupService()),
          hotkeyServiceProvider.overrideWithValue(FakeHotkeyService()),
        ],
        child: const ScreenActivaApp(),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ScreenActivaApp)),
    );
    await container.read(awakeSessionProvider.notifier).startIndefinite();
    expect(fakeTray.lastActive, isFalse);

    fakeTray.ready!.complete();
    await tester.pump();
    expect(fakeTray.lastActive, isTrue);

    await container.read(awakeSessionProvider.notifier).stop();
  });

  Future<void> pumpApp(
    WidgetTester tester,
    InMemoryStorageService storage, {
    DateTime Function() clock = DateTime.now,
  }) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock),
          wakeLockServiceProvider.overrideWithValue(FakeWakeLockService()),
          trayServiceProvider.overrideWithValue(FakeTrayService()),
          storageServiceProvider.overrideWithValue(storage),
          powerServiceProvider.overrideWithValue(FakePowerService()),
          startupServiceProvider.overrideWithValue(FakeStartupService()),
          hotkeyServiceProvider.overrideWithValue(FakeHotkeyService()),
        ],
        child: const ScreenActivaApp(),
      ),
    );
  }

  Color surfaceColor(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold))).colorScheme.surface;

  testWidgets('first frame already uses the saved theme', (tester) async {
    // The test platform is light, so dark can only come from storage.
    final storage = InMemoryStorageService();
    await storage.setString('settings_theme_mode', 'dark');
    await pumpApp(tester, storage);
    expect(surfaceColor(tester), AppColorSchemes.dark.surface);
  });

  testWidgets('a stored value of the wrong type falls back to defaults',
      (tester) async {
    final storage = InMemoryStorageService();
    await storage.setString('settings_battery_threshold', 'broken');
    await pumpApp(tester, storage);
    expect(tester.takeException(), isNull);
    expect(find.text('Keep Awake Indefinitely'), findsOneWidget);
  });

  testWidgets('a running timer only rebuilds its text', (tester) async {
    var now = DateTime(2026, 12, 14, 10);
    await pumpApp(tester, InMemoryStorageService(), clock: () => now);
    await tester.tap(find.text('Keep Awake Indefinitely'));
    await tester.pumpAndSettle();

    final rebuilt = <Type>[];
    debugOnRebuildDirtyWidget = (element, _) => rebuilt.add(
          element.widget.runtimeType,
        );
    try {
      now = now.add(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
    } finally {
      debugOnRebuildDirtyWidget = null;
    }

    expect(find.text('00:05'), findsOneWidget);
    expect(rebuilt.length, lessThan(5), reason: '$rebuilt');

    await tester.tap(find.text('Deactivate'));
    await tester.pump();
  });
}
