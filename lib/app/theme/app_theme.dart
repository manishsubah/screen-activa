import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberBright = Color(0xFFFBBF24);
  static const Color amberDeep = Color(0xFFD97706);
  static const Color emerald = Color(0xFF34D399);
  static const Color emeraldDeep = Color(0xFF059669);

  static const Color darkGround = Color(0xFF141619);
  static const Color darkSurface = Color(0xFF1D2026);
  static const Color darkSurfaceSubtle = Color(0xFF1A1D22);
  static const Color darkNav = Color(0xFF101215);

  static const Color lightGround = Color(0xFFF6F4EF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFECE9E1);
  static const Color lightNav = Color(0xFFF0EDE6);

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: amber,
      onPrimary: darkGround,
      primaryContainer: Color(0xFF3B2A12),
      onPrimaryContainer: amberBright,
      secondary: emerald,
      onSecondary: darkGround,
      secondaryContainer: Color(0xFF123328),
      onSecondaryContainer: emerald,
      tertiary: amberBright,
      onTertiary: darkGround,
      error: Color(0xFFF87171),
      onError: darkGround,
      errorContainer: Color(0xFF3F1D1D),
      onErrorContainer: Color(0xFFFECACA),
      surface: darkGround,
      onSurface: Color(0xFFF3F4F6),
      surfaceContainerLowest: darkNav,
      surfaceContainerLow: darkSurfaceSubtle,
      surfaceContainer: darkSurface,
      surfaceContainerHigh: Color(0xFF242830),
      surfaceContainerHighest: Color(0xFF2D323D),
      onSurfaceVariant: Color(0xFF9CA3AF),
      outline: Color(0xFF374151),
      outlineVariant: Color(0x14FFFFFF),
      shadow: Colors.black,
      scrim: Colors.black87,
      inverseSurface: Color(0xFFF3F4F6),
      onInverseSurface: darkGround,
      inversePrimary: amberDeep,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      navBackground: darkNav,
    );
  }

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: amberDeep,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFFEF3C7),
      onPrimaryContainer: Color(0xFF78350F),
      secondary: emeraldDeep,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD1FAE5),
      onSecondaryContainer: Color(0xFF065F46),
      tertiary: amber,
      onTertiary: darkGround,
      error: Color(0xFFDC2626),
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF991B1B),
      surface: lightGround,
      onSurface: darkGround,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: lightSurface,
      surfaceContainer: lightSurfaceSubtle,
      surfaceContainerHigh: Color(0xFFE5E1D8),
      surfaceContainerHighest: Color(0xFFDCD7CC),
      onSurfaceVariant: Color(0xFF525866),
      outline: Color(0xFF9CA3AF),
      outlineVariant: Color(0x1A141619),
      shadow: Colors.black26,
      scrim: Colors.black54,
      inverseSurface: darkGround,
      onInverseSurface: Color(0xFFF3F4F6),
      inversePrimary: amber,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      navBackground: lightNav,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color navBackground,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? darkSurface : lightSurface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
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
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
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
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.surfaceContainerHighest,
        thumbColor: colorScheme.primary,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: navBackground,
        elevation: 0,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 20,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
