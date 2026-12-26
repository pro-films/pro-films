import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../shared/widgets/cinema_spec_pill.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';
import '../../../shared/widgets/mood_swatch_strip.dart';
import 'trajectory_wireframe_preview.dart';

/// Featured edge-to-edge template hero card displaying an embedded live-animated
/// `CustomPainter` wireframe trajectory preview and crisp hardware metadata.
class FeaturedHeroCard extends StatelessWidget {
  const FeaturedHeroCard({
    super.key,
    required this.template,
    required this.onTap,
    required this.completedShots,
    this.isFilteredLead = false,
  });

  final CinemaTemplate template;
  final VoidCallback onTap;
  final Set<String> completedShots;
  final bool isFilteredLead;

  String get heroTag => 'hero-featured-${template.id}';

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset mood = CinemaLibrary.moodById(template.primaryMoodId);
    final int doneCount =
        template.shots.where((s) => completedShots.contains(s.id)).length;

    return CinemaTactilePressable(
      onTap: onTap,
      haptic: CinemaHaptics.latch,
      child: Container(
        decoration: BoxDecoration(
          color: CinemaColors.matteCharcoal,
          borderRadius: CinemaSpacing.radius6,
          border: Border.all(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thin top Cinema Amber calibration rule.
            Container(
              height: 2,
              color: CinemaColors.cinemaAmber,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CinemaSpacing.md,
                CinemaSpacing.sm,
                CinemaSpacing.md,
                CinemaSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top telemetry strip
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: CinemaColors.cinemaAmber,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          isFilteredLead
                              ? 'LEAD SEQUENCE · ${template.occasion.code}'
                              : 'FEATURED SEQUENCE · ${template.occasion.code}',
                          style: CinemaTypography.monoChip.copyWith(
                            color: CinemaColors.cinemaAmber,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CinemaSpecPill(
                        label: template.difficulty.label,
                        isActive: false,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CinemaSpacing.sm),

                  // Live animated trajectory wireframe stage
                  SizedBox(
                    height: 176,
                    width: double.infinity,
                    child: TrajectoryWireframePreview(
                      movementType: template.signatureMovement,
                      animate: true,
                      showEdgeLabels: true,
                      aspectTag: template.aspectRatio.label,
                    ),
                  ),
                  const SizedBox(height: CinemaSpacing.md),

                  // Title (matched Hero tag into Director's Shot Brief)
                  Hero(
                    tag: heroTag,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        template.title,
                        style: CinemaTypography.heroTitle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    template.subtitle,
                    style: CinemaTypography.bodySecondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: CinemaSpacing.sm),

                  // Metadata & LUT swatch row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          template.metadataLine,
                          style: CinemaTypography.monoSpec.copyWith(
                            color: CinemaColors.crispOffWhite,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: CinemaSpacing.xs),
                      if (doneCount > 0) ...[
                        CinemaSpecPill(
                          label: '$doneCount/${template.shotCount} DONE',
                          isActive: true,
                          showDot: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                        ),
                        const SizedBox(width: CinemaSpacing.xs),
                      ],
                      MoodSwatchStrip(mood: mood),
                    ],
                  ),
                  const SizedBox(height: CinemaSpacing.md),

                  // Primary action strip
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
                    decoration: const BoxDecoration(
                      color: CinemaColors.cinemaAmber,
                      borderRadius: CinemaSpacing.radius4,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'OPEN DIRECTOR BRIEF',
                            style: CinemaTypography.buttonLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '->',
                          style: CinemaTypography.monoTimecode.copyWith(
                            color: CinemaColors.oledBlack,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate(key: ValueKey<String>(template.id))
        .fadeIn(duration: CinemaMotion.normal, curve: CinemaMotion.expoOut)
        .slideY(
          begin: 0.03,
          end: 0,
          duration: CinemaMotion.normal,
          curve: CinemaMotion.expoOut,
        );
  }
}
