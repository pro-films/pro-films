import 'package:flutter/widgets.dart';

/// Layout rhythm, organic cinema radii, and hairline stroke widths.
abstract final class CinemaSpacing {
  // Grid increments
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  // Borders
  static const double hairline = 0.75;
  static const double border = 1.0;
  static const double activeBorder = 1.25;

  // Legacy compact radii
  static const double r2 = 2.0;
  static const double r4 = 4.0;
  static const double r6 = 6.0;
  static const double r8 = 8.0;

  // CINEGUIDE 2.0 organic cinema card & pill radii
  static const double r14 = 14.0;
  static const double r18 = 18.0;
  static const double r20 = 20.0;
  static const double r24 = 24.0;
  static const double rPill = 999.0;

  static const BorderRadius radius2 = BorderRadius.all(Radius.circular(r2));
  static const BorderRadius radius4 = BorderRadius.all(Radius.circular(r4));
  static const BorderRadius radius6 = BorderRadius.all(Radius.circular(r6));
  static const BorderRadius radius8 = BorderRadius.all(Radius.circular(r8));
  static const BorderRadius radius14 = BorderRadius.all(Radius.circular(r14));
  static const BorderRadius radius18 = BorderRadius.all(Radius.circular(r18));
  static const BorderRadius radius20 = BorderRadius.all(Radius.circular(r20));
  static const BorderRadius radius24 = BorderRadius.all(Radius.circular(r24));
  static const BorderRadius radiusPill = BorderRadius.all(Radius.circular(rPill));

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);
}
