import 'package:flutter/animation.dart';

/// Shared hardware-inspired physics and timing constants.
abstract final class CinemaMotion {
  static const Curve expoOut = Curves.easeOutExpo;
  static const Curve expoInOut = Curves.easeInOutExpo;
  static const Curve linear = Curves.linear;

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 320);
  static const Duration cinematic = Duration(milliseconds: 520);
  static const Duration cueBannerHold = Duration(milliseconds: 1800);

  /// Tactile spring for segmented hardware switches, modal sheets, and drawers.
  static const SpringDescription hardwareSpring = SpringDescription(
    mass: 1.0,
    stiffness: 380.0,
    damping: 32.0,
  );
}
