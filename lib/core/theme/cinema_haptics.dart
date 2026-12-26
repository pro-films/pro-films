import 'package:flutter/services.dart';

/// Standardized haptic vocabulary mapped to physical camera hardware detents.
abstract final class CinemaHaptics {
  /// Ruler/dial ticks, LUT switches, chip filters, and horizon leveler lock-in.
  static Future<void> tick() => HapticFeedback.selectionClick();

  /// Starting/stopping recording and hitting timed subject action cues.
  static Future<void> actionCue() => HapticFeedback.mediumImpact();

  /// Mechanical switch detents (view toggles, talent cue card flip).
  static Future<void> latch() => HapticFeedback.lightImpact();
}
