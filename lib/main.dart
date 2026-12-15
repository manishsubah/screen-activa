import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_activa/app/app.dart';
import 'package:screen_activa/core/services/service_providers.dart';
import 'package:screen_activa/core/services/storage_service.dart';
import 'package:screen_activa/core/services/tray_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDesktopWindow();

  final preferences = await SharedPreferences.getInstance();
  final storageService = SharedPreferencesStorageService(preferences);

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const ScreenActivaApp(),
    ),
  );
  await revealDesktopWindow();
}
