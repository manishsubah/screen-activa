import 'package:flutter/material.dart';

import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/utils/duration_formatter.dart';

class TimerPresetsSection extends StatelessWidget {
  const TimerPresetsSection({
    super.key,
    required this.onSelectPreset,
    required this.onPickCustomDuration,
    required this.onPickUntilTime,
  });

  final ValueChanged<Duration> onSelectPreset;
  final VoidCallback onPickCustomDuration;
  final VoidCallback onPickUntilTime;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Timers',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in AppConstants.defaultTimerPresets)
                  ActionChip(
                    label: Text(DurationFormatter.formatPresetLabel(preset)),
                    onPressed: () => onSelectPreset(preset),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.tune_rounded, size: 16),
                  label: const Text('Custom'),
                  onPressed: onPickCustomDuration,
                ),
                ActionChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 16),
                  label: const Text('Until Time'),
                  onPressed: onPickUntilTime,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
