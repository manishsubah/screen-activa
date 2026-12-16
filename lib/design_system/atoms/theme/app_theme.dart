import 'package:flutter/material.dart';

import 'package:screen_activa/design_system/atoms/color/app_color_roles.dart';
import 'package:screen_activa/design_system/atoms/color/app_palette.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_radius.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_size.dart';
import 'package:screen_activa/design_system/atoms/dimen/app_spacing.dart';
import 'package:screen_activa/design_system/atoms/text/app_text_styles.dart';
import 'package:screen_activa/design_system/atoms/theme/app_color_schemes.dart';

/// Styles Material's own widgets from the design system values.
abstract final class AppTheme {
  static ThemeData get dark => _buildTheme(AppColorSchemes.dark);

  static ThemeData get light => _buildTheme(AppColorSchemes.light);

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.card,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lg,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: AppSize.hairline,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: AppTextStyles.button,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xl,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.md,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.all(AppPalette.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.surfaceContainerHighest,
        thumbColor: colorScheme.primary,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: AppTextStyles.labelSmall.copyWith(color: colorScheme.onSurface),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.sm,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AppSize.navigationBar,
        backgroundColor: colorScheme.navigationBackground,
        elevation: 0,
        indicatorColor: colorScheme.navigationIndicator,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTextStyles.badge.copyWith(
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: AppSize.iconLg,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
