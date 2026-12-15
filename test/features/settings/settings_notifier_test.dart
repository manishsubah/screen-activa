import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:screen_activa/core/services/power_service.dart';
import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/domain/session_mode.dart';
import 'package:screen_activa/features/settings/application/settings_notifier.dart';

import '../../fakes/fake_services.dart';

void main() {
  const low = PowerSnapshot(batteryLevel: 10, source: PowerSource.battery);
  const charging =
      PowerSnapshot(batteryLevel: 10, source: PowerSource.pluggedIn);
  const failedReading =
      PowerSnapshot(batteryLevel: 100, source: PowerSource.unknown);

  late DateTime now;
  late FakeWakeLockService wakeLock;
  late FakePowerService power;
  late FakeStartupService startup;
  late InMemoryStorageService storage;

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        wakeLockServiceProvider.overrideWithValue(wakeLock),
        trayServiceProvider.overrideWithValue(FakeTrayService()),
        storageServiceProvider.overrideWithValue(storage),
        powerServiceProvider.overrideWithValue(power),
        startupServiceProvider.overrideWithValue(startup),
        hotkeyServiceProvider.overrideWithValue(FakeHotkeyService()),
      ],
    );
    addTearDown(container.dispose);
    container.read(settingsProvider);
    return container;
  }

  setUp(() {
    now = DateTime(2026, 12, 14, 10);
    wakeLock = FakeWakeLockService();
    power = FakePowerService();
    startup = FakeStartupService();
    storage = InMemoryStorageService();
  });

  Future<void> setPower(ProviderContainer container, PowerSnapshot value) async {
    power.snapshot = value;
    power.controller.add(value.source);
    await pumpEventQueue();
  }

  test('battery guard pauses, then resumes when power recovers', () async {
    final container = createContainer();
    await pumpEventQueue();
    await container.read(awakeSessionProvider.notifier).startIndefinite();

    await setPower(container, low);
    expect(wakeLock.enabled, isFalse);

    await setPower(container, failedReading);
    expect(wakeLock.enabled, isFalse);

    await setPower(container, charging);
    expect(wakeLock.enabled, isTrue);
    expect(container.read(awakeSessionProvider).isActive, isTrue);
  });

  test('a resumed countdown keeps its end time', () async {
    final container = createContainer();
    await pumpEventQueue();
    await container
        .read(awakeSessionProvider.notifier)
        .startCountdown(const Duration(hours: 1));
    await setPower(container, low);

    now = now.add(const Duration(minutes: 20));
    await setPower(container, charging);

    final session = container.read(awakeSessionProvider);
    expect(session.isActive, isTrue);
    expect(session.remaining, const Duration(minutes: 40));
  });

  test('an expired countdown is not resumed', () async {
    final container = createContainer();
    await pumpEventQueue();
    await container
        .read(awakeSessionProvider.notifier)
        .startCountdown(const Duration(hours: 1));
    await setPower(container, low);

    now = now.add(const Duration(hours: 2));
    await setPower(container, charging);

    expect(wakeLock.enabled, isFalse);
    expect(container.read(awakeSessionProvider).pausedByBatteryGuard, isFalse);
  });

  test('a paused scheduled session is handed back to the schedule', () async {
    final container = createContainer();
    await pumpEventQueue();
    await container
        .read(awakeSessionProvider.notifier)
        .startIndefinite(mode: SessionMode.scheduled);
    await setPower(container, low);
    await setPower(container, charging);

    final session = container.read(awakeSessionProvider);
    expect(session.isActive, isFalse);
    expect(session.pausedByBatteryGuard, isFalse);
    expect(session.stoppedByUserAt, isNull);
  });

  test('launch at startup reflects what the system accepted', () async {
    await storage.setBool('settings_launch_at_startup', true);
    final container = createContainer();
    await pumpEventQueue();
    final notifier = container.read(settingsProvider.notifier);
    expect(container.read(settingsProvider).launchAtStartup, isFalse);

    startup.failSetEnabled = true;
    expect(await notifier.setLaunchAtStartup(true), isFalse);
    expect(container.read(settingsProvider).launchAtStartup, isFalse);

    startup.failSetEnabled = false;
    expect(await notifier.setLaunchAtStartup(true), isTrue);
    expect(container.read(settingsProvider).launchAtStartup, isTrue);
  });
}
