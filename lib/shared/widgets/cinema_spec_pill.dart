import 'package:flutter/widgets.dart';

import '../../core/theme/theme.dart';

/// Crisp tabular-monospace badge for technical camera metadata (e.g. `2.39:1`,
/// `04.5s`, `1x / 24mm`) with an optional signal indicator dot.
class CinemaSpecPill extends StatelessWidget {
  const CinemaSpecPill({
    super.key,
    required this.label,
    this.isActive = false,
    this.isRecording = false,
    this.showDot = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
  });

  final String label;
  final bool isActive;
  final bool isRecording;
  final bool showDot;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = isRecording
        ? CinemaColors.tallyRed
        : isActive
            ? CinemaColors.cinemaAmber
            : CinemaColors.mutedTitanium;

    final Color borderColor = isRecording
        ? CinemaColors.tallyRed
        : isActive
            ? CinemaColors.cinemaAmber
            : CinemaColors.hairlineBorder;

    final Color bgColor = isRecording
        ? CinemaColors.tallyRedDim
        : isActive
            ? CinemaColors.cinemaAmberSubtle
            : CinemaColors.subtleGraphite;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: CinemaSpacing.radius4,
        border: Border.all(color: borderColor, width: CinemaSpacing.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: CinemaTypography.monoChip.copyWith(
              color: (isActive || isRecording)
                  ? CinemaColors.crispOffWhite
                  : CinemaColors.mutedTitanium,
            ),
          ),
        ],
      ),
    );
  }
}
