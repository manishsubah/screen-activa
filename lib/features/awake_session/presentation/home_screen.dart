import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/design_system/design_system.dart';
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
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xxs,
        AppSpacing.xxl,
        AppSpacing.xxl,
      ),
      children: [
        SessionStatusCard(
          onToggle: () => unawaited(notifier.toggleIndefinite()),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                errorMessage,
                style: AppTextStyles.body.copyWith(
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        TimerPresetsSection(
          activeDuration: activeDuration,
          onSelectPreset: (duration) =>
              unawaited(notifier.startCountdown(duration)),
          onPickCustomDuration: () =>
              unawaited(_showCustomDurationDialog(context, notifier)),
          onPickUntilTime: () =>
              unawaited(_showUntilTimePicker(context, notifier)),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: colorScheme.cardSubtle,
            borderRadius: AppRadius.md,
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: AppTextStyles.caption.copyWith(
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
                          fontFeatures: AppTextStyles.tabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                schedule.enabled ? 'ON' : 'OFF',
                style: AppTextStyles.stateLabel.copyWith(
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
    int minutes = AppConstants.customTimerDefaultMinutes;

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
                          max: AppConstants.customTimerMaxHours.toDouble(),
                          divisions: AppConstants.customTimerMaxHours,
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
                          max: AppConstants.customTimerMaxMinutes.toDouble(),
                          divisions: AppConstants.customTimerMaxMinutes ~/
                              AppConstants.customTimerMinuteStep,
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
