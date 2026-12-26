import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';
import '../../../shared/widgets/mood_swatch_strip.dart';

/// Collapsible horizontal tactile dial letting operators swipe between all
/// **6 live `ColorFilter.matrix` Color Mood LUTs** in real time over the feed.
class ColorMoodDial extends StatelessWidget {
  const ColorMoodDial({
    super.key,
    required this.activeMood,
    required this.onSelectMood,
    required this.onClose,
  });

  final ColorMoodPreset activeMood;
  final ValueChanged<ColorMoodPreset> onSelectMood;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: CinemaColors.matteCharcoal.withValues(alpha: 0.94),
        borderRadius: CinemaSpacing.radius6,
        border: Border.all(
          color: CinemaColors.strongBorder,
          width: CinemaSpacing.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${CinemaLibrary.colorMoods.length} LUTS // ${activeMood.filmStockRef} · ${activeMood.kelvinLabel}',
                  style: CinemaTypography.monoCode.copyWith(
                    color: CinemaColors.cinemaAmber,
                    fontSize: 9,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              CinemaTactilePressable(
                onTap: onClose,
                haptic: CinemaHaptics.tick,
                child: Text(
                  'CLOSE',
                  style: CinemaTypography.monoCode.copyWith(
                    color: CinemaColors.mutedTitanium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Subtle hardware ruler ticks
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List<Widget>.generate(
              24,
              (index) => Container(
                width: 1,
                height: index % 4 == 0 ? 5 : 2.5,
                color: index % 4 == 0
                    ? CinemaColors.strongBorder
                    : CinemaColors.blueprintAxis,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: CinemaLibrary.colorMoods.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final ColorMoodPreset mood = CinemaLibrary.colorMoods[index];
                final bool isSelected = mood.id == activeMood.id;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    CinemaHaptics.tick();
                    onSelectMood(mood);
                  },
                  child: AnimatedContainer(
                    duration: CinemaMotion.fast,
                    curve: CinemaMotion.expoOut,
                    width: 112,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? CinemaColors.subtleGraphite
                          : CinemaColors.oledBlack.withValues(alpha: 0.65),
                      borderRadius: CinemaSpacing.radius4,
                      border: Border.all(
                        color: isSelected
                            ? CinemaColors.cinemaAmber
                            : CinemaColors.hairlineBorder,
                        width: isSelected
                            ? CinemaSpacing.activeBorder
                            : CinemaSpacing.hairline,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            MoodSwatchStrip(
                              mood: mood,
                              showCode: false,
                              swatchWidth: 6,
                              swatchHeight: 8,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                mood.shortCode,
                                style: CinemaTypography.monoCode.copyWith(
                                  color: isSelected
                                      ? CinemaColors.cinemaAmber
                                      : CinemaColors.crispOffWhite,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Container(
                                width: 4.5,
                                height: 4.5,
                                decoration: const BoxDecoration(
                                  color: CinemaColors.cinemaAmber,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          mood.name,
                          style: CinemaTypography.monoCode.copyWith(
                            color: isSelected
                                ? CinemaColors.crispOffWhite
                                : CinemaColors.mutedTitanium,
                            fontSize: 9,
                            letterSpacing: 0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
