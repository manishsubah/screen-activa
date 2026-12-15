import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:screen_activa/app/app.dart';
import 'package:screen_activa/core/services/service_providers.dart';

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

    expect(find.text('Screen Activa'), findsOneWidget);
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
}
