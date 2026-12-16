import 'package:flutter/material.dart';

import 'package:screen_activa/design_system/atoms/color/app_color_roles.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_radius.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_spacing.dart';
import 'package:screen_activa/design_system/atoms/text/app_text_styles.dart';

/// Rounded badge showing a short status.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.isActive});

  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color =
        isActive ? colorScheme.secondary : colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colorScheme.badgeFill(color),
        borderRadius: AppRadius.pill,
      ),
      child: Text(label, style: AppTextStyles.badge.copyWith(color: color)),
    );
  }
}
