import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/features/awake_session/application/awake_session_notifier.dart';
import 'package:screen_activa/features/awake_session/presentation/widgets/status_ring.dart';
import 'package:screen_activa/features/awake_session/presentation/widgets/timer_presets_section.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(awakeSessionProvider);
    final notifier = ref.read(awakeSessionProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 8),
        StatusRing(
          session: session,
          onToggle: () => unawaited(notifier.toggleIndefinite()),
        ),
        const SizedBox(height: 20),
        if (session.errorMessage != null) ...[
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                session.errorMessage!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => unawaited(notifier.toggleIndefinite()),
                icon: Icon(
                  session.isActive ? Icons.stop_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(
                  session.isActive ? 'Deactivate' : 'Keep Awake Indefinitely',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TimerPresetsSection(
          onSelectPreset: (duration) =>
              unawaited(notifier.startCountdown(duration)),
          onPickCustomDuration: () =>
              unawaited(_showCustomDurationDialog(context, notifier)),
          onPickUntilTime: () =>
              unawaited(_showUntilTimePicker(context, notifier)),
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
