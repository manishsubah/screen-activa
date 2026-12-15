import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/domain/session_mode.dart';
import 'package:screen_activa/features/schedule/application/schedule_notifier.dart';
import 'package:screen_activa/features/schedule/domain/work_schedule.dart';

import '../../fakes/fake_services.dart';

void main() {
  late DateTime now;
  late FakeWakeLockService wakeLock;
  late ProviderContainer container;

  AwakeSessionNotifier session() =>
      container.read(awakeSessionProvider.notifier);
  ScheduleNotifier schedule() => container.read(scheduleProvider.notifier);

  setUp(() async {
    now = DateTime(2026, 12, 14, 10); // Monday
    wakeLock = FakeWakeLockService();
    final storage = InMemoryStorageService();
    await storage.setString(
      'work_schedule_v1',
      const WorkSchedule.defaults().copyWith(enabled: true).toJson(),
    );
    container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        wakeLockServiceProvider.overrideWithValue(wakeLock),
        trayServiceProvider.overrideWithValue(FakeTrayService()),
        storageServiceProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(container.dispose);
    container.read(scheduleProvider);
    await pumpEventQueue();
  });

  test('starts within hours and stops after them', () async {
    expect(container.read(awakeSessionProvider).mode, SessionMode.scheduled);
    expect(wakeLock.enabled, isTrue);

    now = DateTime(2026, 12, 14, 18);
    await schedule().evaluateNow();
    expect(wakeLock.enabled, isFalse);
  });

  test('a manual stop lasts until the next window', () async {
    await session().stop();
    now = DateTime(2026, 12, 14, 17, 59);
    await schedule().evaluateNow();
    expect(wakeLock.enabled, isFalse);

    // Even if the computer slept through the end of the first window.
    now = DateTime(2026, 12, 15, 9);
    await schedule().evaluateNow();
    expect(wakeLock.enabled, isTrue);
  });

  test('turning the schedule on again overrides a manual stop', () async {
    await session().stop();
    now = now.add(const Duration(minutes: 1));
    await schedule().setEnabled(false);
    await schedule().setEnabled(true);
    expect(wakeLock.enabled, isTrue);
  });
}
