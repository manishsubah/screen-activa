import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/constants/legal_constants.dart';
import 'package:screen_activa/design_system/design_system.dart';
import 'package:screen_activa/features/settings/application/settings_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.huge),
      children: [
        SectionCard(
          title: 'Appearance',
          child: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('Dark'),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selection) =>
                unawaited(notifier.setThemeMode(selection.first)),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Battery Guard'),
                subtitle: Text(
                  'Pause when battery drops to ${settings.batteryThreshold}% or below.',
                ),
                value: settings.batteryGuardEnabled,
                onChanged: (value) =>
                    unawaited(notifier.setBatteryGuardEnabled(value)),
              ),
              if (settings.batteryGuardEnabled)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    0,
                    AppSpacing.xxl,
                    AppSpacing.lg,
                  ),
                  child: Slider(
                    value: settings.batteryThreshold.toDouble(),
                    min: AppConstants.minBatteryThreshold.toDouble(),
                    max: AppConstants.maxBatteryThreshold.toDouble(),
                    divisions: (AppConstants.maxBatteryThreshold -
                            AppConstants.minBatteryThreshold) ~/
                        AppConstants.batteryThresholdStep,
                    label: '${settings.batteryThreshold}%',
                    onChanged: (value) =>
                        unawaited(notifier.setBatteryThreshold(value.round())),
                  ),
                ),
              const Divider(height: AppSize.hairline),
              SwitchListTile(
                title: const Text('Pause When Unplugged'),
                subtitle: const Text(
                  'Automatically stop keep-awake when switching to battery power.',
                ),
                value: settings.pauseOnUnplug,
                onChanged: (value) =>
                    unawaited(notifier.setPauseOnUnplug(value)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Launch at Startup'),
                subtitle: const Text(
                  'Start Screen Activa automatically when you log in.',
                ),
                value: settings.launchAtStartup,
                onChanged: (value) =>
                    unawaited(_setLaunchAtStartup(context, notifier, value)),
              ),
              const Divider(height: AppSize.hairline),
              SwitchListTile(
                title: const Text('Global Shortcut (Alt + Shift + A)'),
                subtitle: const Text(
                  'Toggle Screen Activa from anywhere on your desktop.',
                ),
                value: settings.globalHotkeyEnabled,
                onChanged: (value) =>
                    unawaited(notifier.setGlobalHotkeyEnabled(value)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Terms & Conditions'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => unawaited(
                  _showLegalDialog(
                    context,
                    title: 'Terms & Conditions',
                    body: LegalConstants.termsAndConditions,
                  ),
                ),
              ),
              const Divider(height: AppSize.hairline),
              ListTile(
                leading: const Icon(Icons.gavel_outlined),
                title: const Text('License'),
                subtitle: const Text('MIT License'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => unawaited(
                  _showLegalDialog(
                    context,
                    title: 'License',
                    body: LegalConstants.appLicense,
                  ),
                ),
              ),
              const Divider(height: AppSize.hairline),
              ListTile(
                leading: const Icon(Icons.article_outlined),
                title: const Text('Open Source Licenses'),
                subtitle: const Text('Third-party package attributions'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppConstants.appName,
                  applicationVersion: AppConstants.appVersion,
                ),
              ),
              const Divider(height: AppSize.hairline),
              const ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('Version'),
                trailing: Text(AppConstants.appVersion),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _setLaunchAtStartup(
    BuildContext context,
    SettingsNotifier notifier,
    bool enabled,
  ) async {
    final changed = await notifier.setLaunchAtStartup(enabled);
    if (changed || !context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Couldn't change Launch at Startup. Check your system's startup or login items settings.",
        ),
      ),
    );
  }

  Future<void> _showLegalDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: AppSize.dialogWidth,
          child: SingleChildScrollView(
            child: Text(
              body.trim(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
