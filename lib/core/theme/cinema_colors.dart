import 'dart:ui';

/// CINEGUIDE 2.0 palette — deep obsidian gallery canvas with frosted glass
/// surfaces, crisp pure-white primary controls, and warm Cinema Amber cues.
abstract final class CinemaColors {
  // Surfaces
  static const Color oledBlack = Color(0xFF060608);
  static const Color matteCharcoal = Color(0xFF121216);
  static const Color surfaceElevated = Color(0xFF18181D);
  static const Color subtleGraphite = Color(0xFF1E1E24);
  static const Color pressedGraphite = Color(0xFF282830);

  // Subtle translucent glass borders
  static const Color hairlineBorder = Color(0xFF26262E);
  static const Color strongBorder = Color(0xFF3A3A46);
  static const Color glassBorder = Color(0x1FFFFFFF);
  static const Color glassSurface = Color(0xB8141418);

  // Stage colors
  static const Color blueprintGrid = Color(0xFF18181F);
  static const Color blueprintAxis = Color(0xFF262630);

  // Signal accents
  static const Color cinemaAmber = Color(0xFFF5A623);
  static const Color cinemaAmberDim = Color(0x2EF5A623);
  static const Color cinemaAmberSubtle = Color(0x18F5A623);

  // Tally Red — strictly reserved for active recording state
  static const Color tallyRed = Color(0xFFE53935);
  static const Color tallyRedDim = Color(0x2EE53935);

  // Monochrome inks
  static const Color crispOffWhite = Color(0xFFF7F7FA);
  static const Color mutedTitanium = Color(0xFF9898A6);
  static const Color dimTitanium = Color(0xFF5C5C69);

  // Scrims & masks
  static const Color letterboxBlack = Color(0xFF000000);
  static const Color hudScrimTop = Color(0xA6060608);
  static const Color hudScrimBottom = Color(0xC2060608);
}
