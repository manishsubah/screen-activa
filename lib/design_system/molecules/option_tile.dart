import 'package:flutter/material.dart';

import 'package:screen_activa/design_system/atoms/color/app_color_roles.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_radius.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_size.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_spacing.dart';
import 'package:screen_activa/design_system/atoms/text/app_text_styles.dart';

/// Tappable tile for one choice. [isMuted] marks a secondary choice.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.isMuted = false,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isMuted;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textColor = isSelected
        ? colorScheme.accentText
        : (isMuted ? colorScheme.onSurfaceVariant : colorScheme.onSurface);
    final textStyle = isMuted ? AppTextStyles.labelSmall : AppTextStyles.label;

    return Material(
      color: isSelected ? colorScheme.selectedFill : colorScheme.card,
      borderRadius: AppRadius.md,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.md,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.md,
            border: Border.all(
              color: isSelected
                  ? colorScheme.selectedBorder
                  : colorScheme.outlineVariant,
            ),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSize.iconSm, color: textColor),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: textStyle.copyWith(
                  fontFeatures: AppTextStyles.tabularFigures,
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
