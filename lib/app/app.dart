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
      onShowWindow: () => unawaited(showDesktopWindow()),
      onQuit: () => unawaited(_quitApp()),
    );
    if (!mounted) {
      return;
    }
    // A schedule may have started a session before the tray was ready.
    await ref.read(awakeSessionProvider.notifier).syncTray();
  }

  Future<void> _quitApp() async {
    await ref.read(awakeSessionProvider.notifier).stop();
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isActive = ref.watch(
      awakeSessionProvider.select((session) => session.isActive),
    );
    // Keep schedule evaluator active while app runs.
    ref.watch(scheduleProvider);

    const destinations = [
      HomeScreen(),
      ScheduleScreen(),
      SettingsScreen(),
    ];
    const titles = [
      'Session',
      'Schedule',
      'Settings',
    ];

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      home: Builder(
        builder: (context) {
          final colorScheme = Theme.of(context).colorScheme;
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 52,
              titleSpacing: 16,
              title: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: colorScheme.primary.withValues(alpha: 0.7),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    titles[_selectedIndex],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (isActive
                              ? colorScheme.secondary
                              : colorScheme.onSurfaceVariant)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isActive ? 'Active' : 'Idle',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isActive
                            ? colorScheme.secondary
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: IndexedStack(
              index: _selectedIndex,
              children: destinations,
            ),
            bottomNavigationBar: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: NavigationBar(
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
        },
      ),
    );
  }
}
