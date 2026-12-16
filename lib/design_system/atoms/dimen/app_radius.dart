import 'package:flutter/painting.dart';

/// Corner rounding.
abstract final class AppRadius {
  static const BorderRadius xs = BorderRadius.all(Radius.circular(3));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(10));
  static const BorderRadius md = BorderRadius.all(Radius.circular(12));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(14));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(18));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}
