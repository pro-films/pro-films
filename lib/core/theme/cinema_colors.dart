import 'dart:ui';

/// Strict OLED Cinema Hardware Minimalism palette.
/// Inspired by Blackmagic Camera, Halide, and Teenage Engineering hardware.
abstract final class CinemaColors {
  // Surfaces (zero drop-shadow elevation hierarchy)
  static const Color oledBlack = Color(0xFF08080A);
  static const Color matteCharcoal = Color(0xFF121215);
  static const Color subtleGraphite = Color(0xFF1C1C21);
  static const Color pressedGraphite = Color(0xFF26262E);

  // Machined hairline borders
  static const Color hairlineBorder = Color(0xFF2A2A32);
  static const Color strongBorder = Color(0xFF3A3A46);

  // Blueprint blocking stage colors
  static const Color blueprintGrid = Color(0xFF191920);
  static const Color blueprintAxis = Color(0xFF24242D);

  // Signal accents
  static const Color cinemaAmber = Color(0xFFF5A623);
  static const Color cinemaAmberDim = Color(0x2EF5A623);
  static const Color cinemaAmberSubtle = Color(0x14F5A623);

  // Tally Red — strictly reserved for active recording state
  static const Color tallyRed = Color(0xFFE53935);
  static const Color tallyRedDim = Color(0x2EE53935);

  // Monochrome inks
  static const Color crispOffWhite = Color(0xFFF4F4F6);
  static const Color mutedTitanium = Color(0xFF8A8A96);
  static const Color dimTitanium = Color(0xFF52525E);

  // Scrims & pure masks
  static const Color letterboxBlack = Color(0xFF000000);
  static const Color hudScrimTop = Color(0x9908080A);
  static const Color hudScrimBottom = Color(0xB308080A);
}
