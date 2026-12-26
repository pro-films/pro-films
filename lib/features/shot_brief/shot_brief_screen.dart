import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../shared/widgets/cinema_spec_pill.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import '../../shared/widgets/hairline_container.dart';
import '../../shared/widgets/mood_swatch_strip.dart';
import '../explore/widgets/trajectory_wireframe_preview.dart';

/// Step 2 functional destination route receiving matched `Hero` transitions
/// from Cinema Deck and Idea Vault. Upgraded into the full interactive Top/Side
/// Blocking Stage, Dual-Role Switcher, and Talent Flip Card in Step 3.
class ShotBriefScreen extends StatelessWidget {
  const ShotBriefScreen.forTemplate({
    super.key,
    required this.templateId,
    this.initialShotId,
    this.heroTag,
  }) : shotId = null;

  const ShotBriefScreen.forStandaloneShot({
    super.key,
    required this.shotId,
    this.heroTag,
  })  : templateId = null,
        initialShotId = null;

  final String? templateId;
  final String? initialShotId;
  final String? shotId;
  final String? heroTag;

  void _navigateBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final CinemaTemplate? template =
        templateId != null ? CinemaLibrary.templateById(templateId!) : null;
    final ShotSpec? standaloneShot =
        shotId != null ? CinemaLibrary.shotById(shotId!) : null;

    final ShotSpec activeShot = standaloneShot ??
        (template != null
            ? (initialShotId != null
                ? template.shots.firstWhere(
                    (s) => s.id == initialShotId,
                    orElse: () => template.shots.first,
                  )
                : template.shots.first)
            : CinemaLibrary.allShots.first);

    final String title = template?.title ?? activeShot.title;
    final String subtitle = template?.subtitle ?? activeShot.logline;
    final ColorMoodPreset mood = CinemaLibrary.moodById(
      template?.primaryMoodId ?? activeShot.recommendedMoodId,
    );

    final Widget titleText = Text(title, style: CinemaTypography.heroTitle);

    return Scaffold(
      backgroundColor: CinemaColors.oledBlack,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(CinemaSpacing.md),
          children: [
            // Top bar
            Row(
              children: [
                CinemaTactilePressable(
                  onTap: () => _navigateBack(context),
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: CinemaColors.subtleGraphite,
                      borderRadius: CinemaSpacing.radius4,
                      border: Border.all(
                        color: CinemaColors.hairlineBorder,
                        width: CinemaSpacing.hairline,
                      ),
                    ),
                    child: Text(
                      '<- DECK',
                      style: CinemaTypography.monoChip.copyWith(
                        color: CinemaColors.crispOffWhite,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: CinemaSpacing.sm),
                Text('DIRECTOR BRIEF', style: CinemaTypography.monoChip),
                const Spacer(),
                const CinemaSpecPill(
                  label: 'STEP 03 STAGE',
                  isActive: true,
                  showDot: true,
                ),
              ],
            ),
            const SizedBox(height: CinemaSpacing.md),

            // Wireframe stage preview
            SizedBox(
              height: 200,
              child: TrajectoryWireframePreview(
                movementType: activeShot.movementType,
                shot: activeShot,
                animate: true,
                showEdgeLabels: true,
                aspectTag: activeShot.aspectRatio.label,
              ),
            ),
            const SizedBox(height: CinemaSpacing.md),

            // Matched Hero Title
            if (heroTag != null && heroTag!.isNotEmpty)
              Hero(
                tag: heroTag!,
                child: Material(
                  type: MaterialType.transparency,
                  child: titleText,
                ),
              )
            else
              titleText,
            const SizedBox(height: 6),
            Text(subtitle, style: CinemaTypography.bodySecondary),
            const SizedBox(height: CinemaSpacing.sm),

            // Spec strip
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CinemaSpecPill(label: activeShot.formattedDuration, isActive: true),
                CinemaSpecPill(label: activeShot.movementType.shortTag),
                CinemaSpecPill(label: activeShot.focalHint.specLabel),
                CinemaSpecPill(label: activeShot.aspectRatio.label),
                MoodSwatchStrip(mood: mood),
              ],
            ),

            if (template != null) ...[
              const SizedBox(height: CinemaSpacing.lg),
              Text(
                'SEQUENCE SHOTS (${template.shotCount})',
                style: CinemaTypography.sectionLabel,
              ),
              const SizedBox(height: CinemaSpacing.xs),
              for (int i = 0; i < template.shots.length; i++) ...[
                HairlineContainer(
                  padding: const EdgeInsets.all(12),
                  borderColor: template.shots[i].id == activeShot.id
                      ? CinemaColors.cinemaAmber
                      : CinemaColors.hairlineBorder,
                  child: Row(
                    children: [
                      Text(
                        '0${i + 1}',
                        style: CinemaTypography.monoCueTimestamp,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              template.shots[i].title,
                              style: CinemaTypography.cardTitle.copyWith(fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${template.shots[i].movementType.displayName} • ${template.shots[i].formattedDuration}',
                              style: CinemaTypography.monoCode.copyWith(
                                color: CinemaColors.mutedTitanium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        template.shots[i].focalHint.specLabel,
                        style: CinemaTypography.monoCode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],

            const SizedBox(height: CinemaSpacing.md),
            HairlineContainer(
              color: CinemaColors.oledBlack,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OPERATOR // ${activeShot.cameraAngle.toUpperCase()}',
                    style: CinemaTypography.monoChip.copyWith(
                      color: CinemaColors.cinemaAmber,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activeShot.operatorGuide.stanceAndGrip,
                    style: CinemaTypography.bodyPrimary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'SUBJECT // ${activeShot.subjectGuide.timedCues.first.formattedTimestamp}',
                    style: CinemaTypography.monoChip.copyWith(
                      color: CinemaColors.crispOffWhite,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activeShot.subjectGuide.timedCues.first.action,
                    style: CinemaTypography.bodySecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
