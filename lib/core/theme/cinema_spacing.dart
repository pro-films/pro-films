import 'package:flutter/widgets.dart';

/// Layout rhythm, corner radii, and hairline stroke widths.
abstract final class CinemaSpacing {
  // Grid increments
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // Machined hairline widths
  static const double hairline = 0.75;
  static const double border = 1.0;
  static const double activeBorder = 1.25;

  // Subtle hardware radii (no pill bloat)
  static const double r2 = 2.0;
  static const double r4 = 4.0;
  static const double r6 = 6.0;
  static const double r8 = 8.0;

  static const BorderRadius radius2 = BorderRadius.all(Radius.circular(r2));
  static const BorderRadius radius4 = BorderRadius.all(Radius.circular(r4));
  static const BorderRadius radius6 = BorderRadius.all(Radius.circular(r6));
  static const BorderRadius radius8 = BorderRadius.all(Radius.circular(r8));

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
}
