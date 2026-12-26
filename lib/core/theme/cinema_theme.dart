import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'cinema_colors.dart';
import 'cinema_spacing.dart';
import 'cinema_typography.dart';

/// Global dark OLED ThemeData enforcing strict Cinema Hardware Minimalism.
abstract final class CinemaTheme {
  static const SystemUiOverlayStyle overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: CinemaColors.oledBlack,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarDividerColor: CinemaColors.hairlineBorder,
  );

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: CinemaColors.cinemaAmber,
      onPrimary: CinemaColors.oledBlack,
      secondary: CinemaColors.crispOffWhite,
      onSecondary: CinemaColors.oledBlack,
      tertiary: CinemaColors.mutedTitanium,
      onTertiary: CinemaColors.oledBlack,
      error: CinemaColors.tallyRed,
      onError: CinemaColors.crispOffWhite,
      surface: CinemaColors.matteCharcoal,
      onSurface: CinemaColors.crispOffWhite,
      surfaceContainerLowest: CinemaColors.oledBlack,
      surfaceContainerLow: CinemaColors.matteCharcoal,
      surfaceContainer: CinemaColors.subtleGraphite,
      surfaceContainerHigh: CinemaColors.pressedGraphite,
      outline: CinemaColors.hairlineBorder,
      outlineVariant: CinemaColors.blueprintAxis,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CinemaColors.oledBlack,
      canvasColor: CinemaColors.oledBlack,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: CinemaColors.cinemaAmberSubtle,
      shadowColor: Colors.transparent,
      textTheme: TextTheme(
        displaySmall: CinemaTypography.heroTitle,
        headlineSmall: CinemaTypography.screenTitle,
        titleMedium: CinemaTypography.cardTitle,
        bodyMedium: CinemaTypography.bodyPrimary,
        bodySmall: CinemaTypography.bodySecondary,
        labelSmall: CinemaTypography.monoChip,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: CinemaColors.oledBlack,
        foregroundColor: CinemaColors.crispOffWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlayStyle,
        titleTextStyle: CinemaTypography.wordmark,
      ),
      cardTheme: const CardThemeData(
        color: CinemaColors.matteCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: CinemaSpacing.radius6,
          side: BorderSide(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.border,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: CinemaColors.hairlineBorder,
        thickness: CinemaSpacing.hairline,
        space: CinemaSpacing.hairline,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CinemaColors.matteCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(CinemaSpacing.r8),
          ),
          side: BorderSide(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.border,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CinemaColors.subtleGraphite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: CinemaSpacing.sm,
          vertical: CinemaSpacing.sm,
        ),
        hintStyle: CinemaTypography.bodySecondary.copyWith(
          color: CinemaColors.dimTitanium,
        ),
        border: const OutlineInputBorder(
          borderRadius: CinemaSpacing.radius4,
          borderSide: BorderSide(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.border,
          ),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: CinemaSpacing.radius4,
          borderSide: BorderSide(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.border,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: CinemaSpacing.radius4,
          borderSide: BorderSide(
            color: CinemaColors.cinemaAmber,
            width: CinemaSpacing.border,
          ),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(CinemaColors.strongBorder),
        thickness: WidgetStateProperty.all(2.0),
        radius: const Radius.circular(1.0),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: CinemaColors.cinemaAmber,
        selectionColor: CinemaColors.cinemaAmberDim,
        selectionHandleColor: CinemaColors.cinemaAmber,
      ),
    );
  }
}
