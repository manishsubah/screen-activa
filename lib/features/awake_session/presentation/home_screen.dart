import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/app/theme/app_theme.dart';
import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/presentation/widgets/session_status_card.dart';
import 'package:screen_activa/features/awake_session/presentation/widgets/timer_presets_section.dart';
import 'package:screen_activa/features/schedule/application/schedule_notifier.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The session changes every second while active, so watch only what is used.
    final errorMessage = ref.watch(
      awakeSessionProvider.select((session) => session.errorMessage),
    );
    final activeDuration = ref.watch(
      awakeSessionProvider.select(
        (session) => session.isActive ? session.targetDuration : null,
      ),
    );
    final notifier = ref.read(awakeSessionProvider.notifier);
    final schedule = ref.watch(scheduleProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        SessionStatusCard(
          onToggle: () => unawaited(notifier.toggleIndefinite()),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 12),
          Card(
            color: colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                errorMessage,
                style: TextStyle(
                  color: colorScheme.onErrorContainer,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        TimerPresetsSection(
          activeDuration: activeDuration,
          onSelectPreset: (duration) =>
              unawaited(notifier.startCountdown(duration)),
          onPickCustomDuration: () =>
              unawaited(_showCustomDurationDialog(context, notifier)),
          onPickUntilTime: () =>
              unawaited(_showUntilTimePicker(context, notifier)),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkSurfaceSubtle
                : AppTheme.lightSurfaceSubtle,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    children: [
                      const TextSpan(text: 'Work Schedule · '),
                      TextSpan(
                        text:
                            '${schedule.startTime.format(context)}–${schedule.endTime.format(context)}',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                schedule.enabled ? 'ON' : 'OFF',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: schedule.enabled
                      ? colorScheme.secondary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showCustomDurationDialog(
    BuildContext context,
    AwakeSessionNotifier notifier,
  ) async {
    int hours = 0;
    int minutes = 45;

    final selected = await showDialog<Duration>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Custom Duration'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Hours: $hours'),
                      Expanded(
                        child: Slider(
                          value: hours.toDouble(),
                          max: 12,
                          divisions: 12,
                          onChanged: (value) =>
                              setState(() => hours = value.round()),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Minutes: $minutes'),
                      Expanded(
                        child: Slider(
                          value: minutes.toDouble(),
                          max: 55,
                          divisions: 11,
                          onChanged: (value) =>
                              setState(() => minutes = value.round()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: (hours == 0 && minutes == 0)
                      ? null
                      : () => Navigator.of(dialogContext).pop(
                            Duration(hours: hours, minutes: minutes),
                          ),
                  child: const Text('Start'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selected != null) {
      await notifier.startCountdown(selected);
    }
  }

  Future<void> _showUntilTimePicker(
    BuildContext context,
    AwakeSessionNotifier notifier,
  ) async {
    final now = DateTime.now();
    final initial = TimeOfDay.fromDateTime(now.add(const Duration(hours: 1)));
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) {
      return;
    }

    var target = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    await notifier.startUntil(target);
  }
}
