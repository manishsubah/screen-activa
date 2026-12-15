import 'package:flutter/material.dart';

import 'package:screen_activa/app/theme/app_theme.dart';
import 'package:screen_activa/core/constants/app_constants.dart';
import 'package:screen_activa/core/utils/duration_formatter.dart';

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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    const presets = AppConstants.defaultTimerPresets;
    final tiles = <Widget>[
      for (final preset in presets)
        _PresetTile(
          label: DurationFormatter.formatPresetLabel(preset),
          isSelected: activeDuration == preset,
          isDark: isDark,
          onTap: () => onSelectPreset(preset),
        ),
      _PresetTile(
        label: 'Until Time',
        isMuted: true,
        isDark: isDark,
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
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.9,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              'Alt+Shift+A',
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 2.25,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: tiles,
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: _PresetTile(
            label: 'Custom Duration...',
            isMuted: true,
            isDark: isDark,
            icon: Icons.tune_rounded,
            onTap: onPickCustomDuration,
          ),
        ),
      ],
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.label,
    required this.isDark,
    required this.onTap,
    this.isSelected = false,
    this.isMuted = false,
    this.icon,
  });

  final String label;
  final bool isDark;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isMuted;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final background = isSelected
        ? colorScheme.primary.withValues(alpha: isDark ? 0.16 : 0.14)
        : (isDark ? AppTheme.darkSurface : AppTheme.lightSurface);

    final borderColor = isSelected
        ? colorScheme.primary.withValues(alpha: 0.5)
        : colorScheme.outlineVariant;

    final textColor = isSelected
        ? (isDark ? AppTheme.amberBright : AppTheme.amberDeep)
        : (isMuted ? colorScheme.onSurfaceVariant : colorScheme.onSurface);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: textColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: isMuted ? 13 : 14,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
