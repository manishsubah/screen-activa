import 'package:flutter/material.dart';

import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/utils/duration_formatter.dart';
import 'package:screen_activa/design_system/design_system.dart';

class TimerPresetsSection extends StatelessWidget {
  const TimerPresetsSection({
    super.key,
    required this.onSelectPreset,
    required this.onPickCustomDuration,
    required this.onPickUntilTime,
    this.activeDuration,
  });

  final ValueChanged<Duration> onSelectPreset;
  final VoidCallback onPickCustomDuration;
  final VoidCallback onPickUntilTime;
  final Duration? activeDuration;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    const presets = AppConstants.defaultTimerPresets;
    final tiles = <Widget>[
      for (final preset in presets)
        OptionTile(
          label: DurationFormatter.formatPresetLabel(preset),
          isSelected: activeDuration == preset,
          onTap: () => onSelectPreset(preset),
        ),
      OptionTile(
        label: 'Until Time',
        isMuted: true,
        onTap: onPickUntilTime,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'QUICK TIMERS',
              style: AppTextStyles.overline.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              'Alt+Shift+A',
              style: AppTextStyles.shortcut.copyWith(
                color: colorScheme.textHint,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          childAspectRatio: AppSize.optionTileRatio,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: tiles,
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: OptionTile(
            label: 'Custom Duration...',
            isMuted: true,
            icon: Icons.tune_rounded,
            onTap: onPickCustomDuration,
          ),
        ),
      ],
    );
  }
}
