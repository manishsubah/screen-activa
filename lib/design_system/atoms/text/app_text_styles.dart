import 'package:flutter/painting.dart';

/// Text sizes and weights. Color is added where the text is used, because it
/// depends on the theme and state.
abstract final class AppTextStyles {
  /// Equal-width digits, so changing numbers don't shift.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static const TextStyle timer = TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.4,
    height: 1.05,
    fontFeatures: tabularFigures,
  );

  static const TextStyle screenTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(fontSize: 13);

  static const TextStyle caption = TextStyle(fontSize: 12);

  static const TextStyle badge = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle shortcut = TextStyle(
    fontSize: 11,
    fontFamily: 'monospace',
  );

  /// Uppercase heading above a group of controls.
  static const TextStyle overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.9,
  );

  static const TextStyle overlineStrong = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.9,
  );

  /// Short uppercase state, such as ON or OFF.
  static const TextStyle stateLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
  );
}
