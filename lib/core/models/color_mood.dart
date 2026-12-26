import 'package:flutter/widgets.dart';

/// Live camera preview LUT / color grade preset powered by a 4x5 `ColorFilter.matrix`.
class ColorMoodPreset {
  const ColorMoodPreset({
    required this.id,
    required this.name,
    required this.shortCode,
    required this.filmStockRef,
    required this.kelvinLabel,
    required this.description,
    required this.swatchColors,
    required this.matrix,
  });

  final String id;
  final String name;
  final String shortCode;
  final String filmStockRef;
  final String kelvinLabel;
  final String description;

  /// Three-tone mood swatch strip rendered on template cards.
  final List<Color> swatchColors;

  /// Exact 20-element RGBA transform matrix for `ColorFilter.matrix`.
  final List<double> matrix;

  ColorFilter get colorFilter => ColorFilter.matrix(matrix);
}
