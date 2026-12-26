import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';

/// Horizontal filmstrip of shots inside a multi-shot template with active
/// shot selection, subtle sprocket perforations, and completion checkmarks.
class SequenceFilmstrip extends StatelessWidget {
  const SequenceFilmstrip({
    super.key,
    required this.template,
    required this.activeShotId,
    required this.completedShots,
    required this.onSelectShot,
    required this.onToggleCompleted,
  });

  final CinemaTemplate template;
  final String activeShotId;
  final Set<String> completedShots;
  final ValueChanged<ShotSpec> onSelectShot;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final int doneCount =
        template.shots.where((s) => completedShots.contains(s.id)).length;
    final bool activeDone = completedShots.contains(activeShotId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        'SEQUENCE SHOTS (${template.shotCount})',
                        style: CinemaTypography.monoCode.copyWith(
                          color: CinemaColors.mutedTitanium,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$doneCount/${template.shotCount} DONE',
                      style: CinemaTypography.monoCode.copyWith(
                        color: doneCount > 0
                            ? CinemaColors.cinemaAmber
                            : CinemaColors.dimTitanium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CinemaTactilePressable(
                onTap: onToggleCompleted,
                haptic: CinemaHaptics.latch,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: activeDone
                        ? CinemaColors.cinemaAmberSubtle
                        : CinemaColors.subtleGraphite,
                    borderRadius: CinemaSpacing.radius4,
                    border: Border.all(
                      color: activeDone
                          ? CinemaColors.cinemaAmber
                          : CinemaColors.hairlineBorder,
                      width: CinemaSpacing.hairline,
                    ),
                  ),
                  child: Text(
                    activeDone ? '✓ COMPLETED' : 'MARK DONE',
                    style: CinemaTypography.monoCode.copyWith(
                      color: activeDone
                          ? CinemaColors.cinemaAmber
                          : CinemaColors.crispOffWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
            itemCount: template.shots.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final ShotSpec shot = template.shots[index];
              final bool isActive = shot.id == activeShotId;
              final bool isDone = completedShots.contains(shot.id);

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (!isActive) {
                    CinemaHaptics.tick();
                    onSelectShot(shot);
                  }
                },
                child: AnimatedContainer(
                  duration: CinemaMotion.fast,
                  curve: CinemaMotion.expoOut,
                  width: 132,
                  decoration: BoxDecoration(
                    color: isActive
                        ? CinemaColors.subtleGraphite
                        : CinemaColors.matteCharcoal,
                    borderRadius: CinemaSpacing.radius4,
                    border: Border.all(
                      color: isActive
                          ? CinemaColors.cinemaAmber
                          : CinemaColors.hairlineBorder,
                      width: isActive
                          ? CinemaSpacing.activeBorder
                          : CinemaSpacing.hairline,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Subtle filmstrip sprocket perforation strip
                      _SprocketRow(isActive: isActive),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '0${index + 1}',
                                    style: CinemaTypography.monoCode.copyWith(
                                      color: isActive
                                          ? CinemaColors.cinemaAmber
                                          : CinemaColors.mutedTitanium,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      shot.formattedDuration,
                                      style: CinemaTypography.monoCode,
                                    ),
                                  ),
                                  if (isDone)
                                    Text(
                                      '✓',
                                      style: CinemaTypography.monoCode.copyWith(
                                        color: CinemaColors.cinemaAmber,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                shot.title,
                                style: CinemaTypography.monoCode.copyWith(
                                  color: isActive
                                      ? CinemaColors.crispOffWhite
                                      : CinemaColors.mutedTitanium,
                                  fontSize: 9.5,
                                  letterSpacing: 0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                      _SprocketRow(isActive: isActive),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SprocketRow extends StatelessWidget {
  const _SprocketRow({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 5,
      color: CinemaColors.oledBlack.withValues(alpha: 0.65),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List<Widget>.generate(
          6,
          (_) => Container(
            width: 8,
            height: 2,
            color: isActive
                ? CinemaColors.cinemaAmber.withValues(alpha: 0.45)
                : CinemaColors.blueprintAxis,
          ),
        ),
      ),
    );
  }
}
