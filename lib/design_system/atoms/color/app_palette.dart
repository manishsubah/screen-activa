import 'package:flutter/painting.dart';

/// Every raw color code in the app.
///
/// Only the design system uses these. Screens use `Theme.of(context)` or the
/// roles in `AppColorRoles`, which follow the light and dark themes.
abstract final class AppPalette {
  static const Color transparent = Color(0x00000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color black87 = Color(0xDD000000);
  static const Color black54 = Color(0x8A000000);
  static const Color black26 = Color(0x42000000);

  // Amber: the brand color.
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberBright = Color(0xFFFBBF24);
  static const Color amberDeep = Color(0xFFD97706);
  static const Color amberDarkest = Color(0xFF78350F);
  static const Color amberContainerDark = Color(0xFF3B2A12);
  static const Color amberContainerLight = Color(0xFFFEF3C7);
  static const Color amberGlowDark = Color(0x38F59E0B);
  static const Color amberGlowLight = Color(0xFFFFFBEB);

  // Emerald: the "on" color.
  static const Color emerald = Color(0xFF34D399);
  static const Color emeraldDeep = Color(0xFF059669);
  static const Color emeraldDarkest = Color(0xFF065F46);
  static const Color emeraldContainerDark = Color(0xFF123328);
  static const Color emeraldContainerLight = Color(0xFFD1FAE5);

  // Red: errors.
  static const Color red = Color(0xFFF87171);
  static const Color redDeep = Color(0xFFDC2626);
  static const Color redDarkest = Color(0xFF991B1B);
  static const Color redPale = Color(0xFFFECACA);
  static const Color redContainerDark = Color(0xFF3F1D1D);
  static const Color redContainerLight = Color(0xFFFEE2E2);

  // Slate: dark theme surfaces.
  static const Color darkNav = Color(0xFF101215);
  static const Color darkGround = Color(0xFF141619);
  static const Color darkSurfaceSubtle = Color(0xFF1A1D22);
  static const Color darkSurface = Color(0xFF1D2026);
  static const Color darkSurfaceHigh = Color(0xFF242830);
  static const Color darkSurfaceHighest = Color(0xFF2D323D);
  static const Color darkOutlineSubtle = Color(0x14FFFFFF);

  // Warm paper: light theme surfaces.
  static const Color lightSurface = white;
  static const Color lightGround = Color(0xFFF6F4EF);
  static const Color lightNav = Color(0xFFF0EDE6);
  static const Color lightSurfaceSubtle = Color(0xFFECE9E1);
  static const Color lightSurfaceHigh = Color(0xFFE5E1D8);
  static const Color lightSurfaceHighest = Color(0xFFDCD7CC);
  static const Color lightOutlineSubtle = Color(0x1A141619);

  // Gray: text and outlines.
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray600 = Color(0xFF525866);
  static const Color gray700 = Color(0xFF374151);
}
