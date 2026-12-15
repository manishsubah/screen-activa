import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/domain/session_mode.dart';

import '../../fakes/fake_services.dart';

void main() {
  late FakeWakeLockService fakeWakeLock;
  late FakeTrayService fakeTray;
  late ProviderContainer container;

  setUp(() {
    fakeWakeLock = FakeWakeLockService();
    fakeTray = FakeTrayService();
    container = ProviderContainer(
      overrides: [
        wakeLockServiceProvider.overrideWithValue(fakeWakeLock),
        trayServiceProvider.overrideWithValue(fakeTray),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('toggleIndefinite enables and disables wake lock and syncs tray', () async {
    final notifier = container.read(awakeSessionProvider.notifier);

    expect(container.read(awakeSessionProvider).isActive, isFalse);

    await notifier.toggleIndefinite();
    expect(container.read(awakeSessionProvider).isActive, isTrue);
    expect(container.read(awakeSessionProvider).mode, SessionMode.indefinite);
    expect(fakeWakeLock.enabled, isTrue);
    expect(fakeTray.lastActive, isTrue);

    await notifier.toggleIndefinite();
    expect(container.read(awakeSessionProvider).isActive, isFalse);
    expect(fakeWakeLock.enabled, isFalse);
    expect(fakeTray.lastActive, isFalse);
  });

  test('startCountdown sets countdown mode and target duration', () async {
    final notifier = container.read(awakeSessionProvider.notifier);

    await notifier.startCountdown(const Duration(minutes: 30));
    final session = container.read(awakeSessionProvider);

    expect(session.isActive, isTrue);
    expect(session.mode, SessionMode.countdown);
    expect(session.targetDuration, const Duration(minutes: 30));
    expect(session.remaining, const Duration(minutes: 30));
    expect(fakeWakeLock.enabled, isTrue);
  });

  test('pauseForBatteryGuard disables wake lock and marks paused state', () async {
    final notifier = container.read(awakeSessionProvider.notifier);

    await notifier.startIndefinite();
    await notifier.pauseForBatteryGuard();

    final session = container.read(awakeSessionProvider);
    expect(session.isActive, isFalse);
    expect(session.pausedByBatteryGuard, isTrue);
    expect(fakeWakeLock.enabled, isFalse);
    expect(fakeTray.lastSummary, contains('Battery Guard'));
  });

  test('session stays active when the wake lock cannot be released', () async {
    final notifier = container.read(awakeSessionProvider.notifier);
    await notifier.startIndefinite();
    fakeWakeLock.failDisable = true;

    await notifier.pauseForBatteryGuard();
    expect(container.read(awakeSessionProvider).isActive, isTrue);
    expect(container.read(awakeSessionProvider).errorMessage, isNotNull);

    await notifier.stop();
    expect(container.read(awakeSessionProvider).isActive, isTrue);
  });
}
