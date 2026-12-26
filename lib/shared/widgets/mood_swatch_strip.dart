import 'package:flutter/widgets.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';

/// Compact 3-tone LUT color swatch strip with optional tabular short code
/// (e.g. `2383`, `CYBR`, `NOIR`).
class MoodSwatchStrip extends StatelessWidget {
  const MoodSwatchStrip({
    super.key,
    required this.mood,
    this.showCode = true,
    this.swatchWidth = 8.0,
    this.swatchHeight = 10.0,
  });

  final ColorMoodPreset mood;
  final bool showCode;
  final double swatchWidth;
  final double swatchHeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: CinemaSpacing.radius2,
            border: Border.all(
              color: CinemaColors.hairlineBorder,
              width: CinemaSpacing.hairline,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: mood.swatchColors
                .map(
                  (color) => Container(
                    width: swatchWidth,
                    height: swatchHeight,
                    color: color,
                  ),
                )
                .toList(growable: false),
          ),
        ),
        if (showCode) ...[
          const SizedBox(width: 6),
          Text(
            mood.shortCode,
            style: CinemaTypography.monoCode.copyWith(
              color: CinemaColors.mutedTitanium,
            ),
          ),
        ],
      ],
    );
  }
}
