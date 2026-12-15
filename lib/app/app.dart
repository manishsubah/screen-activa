import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_activa/app/theme/app_theme.dart';
import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/core/services/tray_service.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/presentation/home_screen.dart';
import 'package:screen_activa/features/schedule/application/schedule_notifier.dart';
import 'package:screen_activa/features/schedule/presentation/schedule_screen.dart';
import 'package:screen_activa/features/settings/application/settings_notifier.dart';
import 'package:screen_activa/features/settings/presentation/settings_screen.dart';

class ScreenActivaApp extends ConsumerStatefulWidget {
  const ScreenActivaApp({super.key});

  @override
  ConsumerState<ScreenActivaApp> createState() => _ScreenActivaAppState();
}

class _ScreenActivaAppState extends ConsumerState<ScreenActivaApp> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_initializeDesktopTray());
  }

  Future<void> _initializeDesktopTray() async {
    final trayService = ref.read(trayServiceProvider);
    await trayService.initialize(
      onToggle: () => unawaited(
        ref.read(awakeSessionProvider.notifier).toggleIndefinite(),
      ),
      onStartPreset: (duration) => unawaited(
        ref.read(awakeSessionProvider.notifier).startCountdown(duration),
      ),
      onShowWindow: () => unawaited(_showWindow()),
      onQuit: () => unawaited(_quitApp()),
    );
  }

  Future<void> _showWindow() async {
    await showDesktopWindow();
  }

  Future<void> _quitApp() async {
    await ref.read(awakeSessionProvider.notifier).stop();
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    // Keep schedule evaluator active while app runs.
    ref.watch(scheduleProvider);

    const destinations = [
      HomeScreen(),
      ScheduleScreen(),
      SettingsScreen(),
    ];

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      home: Scaffold(
        appBar: AppBar(
          title: const Text(AppConstants.appName),
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: destinations,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt_rounded),
              label: 'Session',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today_rounded),
              label: 'Schedule',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
