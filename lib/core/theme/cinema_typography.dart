import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'cinema_colors.dart';

/// Typography pairing Space Grotesk (display/editorial) with strict tabular
/// JetBrains Mono for every cinematography spec, angle, duration, and timecode.
abstract final class CinemaTypography {
  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  // ── Display & Editorial (Space Grotesk) ────────────────────────────────────

  static TextStyle get wordmark => GoogleFonts.spaceGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 3.2,
        height: 1.0,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get heroTitle => GoogleFonts.spaceGrotesk(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.08,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get screenTitle => GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.15,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get sectionLabel => GoogleFonts.spaceGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
        height: 1.2,
        color: CinemaColors.mutedTitanium,
      );

  static TextStyle get cardTitle => GoogleFonts.spaceGrotesk(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.22,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get bodyPrimary => GoogleFonts.spaceGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.0,
        height: 1.48,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get bodySecondary => GoogleFonts.spaceGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.0,
        height: 1.45,
        color: CinemaColors.mutedTitanium,
      );

  static TextStyle get buttonLabel => GoogleFonts.spaceGrotesk(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        height: 1.0,
        color: CinemaColors.oledBlack,
      );

  static TextStyle get talentCardStep => GoogleFonts.spaceGrotesk(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.18,
        color: CinemaColors.crispOffWhite,
      );

  // ── Technical Telemetry & Specs (JetBrains Mono Tabular) ───────────────────

  static TextStyle get monoTimecodeLarge => GoogleFonts.jetBrainsMono(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        height: 1.0,
        fontFeatures: _tabular,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get monoTimecode => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        height: 1.0,
        fontFeatures: _tabular,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get monoSpec => GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.1,
        fontFeatures: _tabular,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get monoChip => GoogleFonts.jetBrainsMono(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.9,
        height: 1.0,
        fontFeatures: _tabular,
        color: CinemaColors.mutedTitanium,
      );

  static TextStyle get monoCueTimestamp => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.0,
        fontFeatures: _tabular,
        color: CinemaColors.cinemaAmber,
      );

  static TextStyle get monoStatValue => GoogleFonts.jetBrainsMono(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.8,
        height: 1.0,
        fontFeatures: _tabular,
        color: CinemaColors.crispOffWhite,
      );

  static TextStyle get monoCode => GoogleFonts.jetBrainsMono(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.0,
        height: 1.1,
        fontFeatures: _tabular,
        color: CinemaColors.dimTitanium,
      );
}
