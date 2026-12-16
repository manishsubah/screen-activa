import 'package:flutter/material.dart';

import 'package:screen_activa/design_system/atoms/color/app_palette.dart';

/// Colors named by purpose, for what Material's [ColorScheme] has no role for.
extension AppColorRoles on ColorScheme {
  bool get _isDark => brightness == Brightness.dark;

  Color get card => _isDark ? AppPalette.darkSurface : AppPalette.lightSurface;

  Color get cardSubtle =>
      _isDark ? AppPalette.darkSurfaceSubtle : AppPalette.lightSurfaceSubtle;

  Color get navigationBackground =>
      _isDark ? AppPalette.darkNav : AppPalette.lightNav;

  Color get navigationIndicator => primary.withValues(alpha: 0.16);

  /// Brand-colored text, readable on cards.
  Color get accentText =>
      _isDark ? AppPalette.amberBright : AppPalette.amberDeep;

  Color get textSoft => onSurface.withValues(alpha: 0.8);

  Color get textHint => onSurfaceVariant.withValues(alpha: 0.8);

  Color get selectedFill => primary.withValues(alpha: _isDark ? 0.16 : 0.14);

  Color get selectedBorder => primary.withValues(alpha: 0.5);

  Color get progressTrack => onSurface.withValues(alpha: 0.1);

  Color get dotIdle => onSurfaceVariant.withValues(alpha: 0.4);

  Color get dotGlow => primary.withValues(alpha: 0.7);

  Color get sessionBorder =>
      primary.withValues(alpha: _isDark ? 0.32 : 0.45);

  Gradient get sessionGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          _isDark ? AppPalette.amberGlowDark : AppPalette.amberGlowLight,
          card,
        ],
        stops: [0, _isDark ? 0.7 : 0.75],
      );

  /// Faint background for a badge whose text is [color].
  Color badgeFill(Color color) => color.withValues(alpha: 0.14);
}
