import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../shared/widgets/cinema_spec_pill.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import '../../shared/widgets/hairline_container.dart';

/// Step 3->4 route shell for **Screen 3: Guided Cinema Viewfinder (Live Camera HUD)**.
/// Replaced with the full live `camera` preview, simulated fallback feed, motion
/// guide `CustomPainter`, composition grids, letterbox masks, and `sensors_plus`
/// gyroscope horizon leveler in Step 4.
class CameraHudScreen extends StatelessWidget {
  const CameraHudScreen({
    super.key,
    required this.shotId,
    this.templateId,
  });

  final String shotId;
  final String? templateId;

  @override
  Widget build(BuildContext context) {
    final ShotSpec shot =
        CinemaLibrary.shotById(shotId) ?? CinemaLibrary.allShots.first;

    return Scaffold(
      backgroundColor: CinemaColors.oledBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(CinemaSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CinemaTactilePressable(
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/');
                      }
                    },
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
                        '<- BRIEF',
                        style: CinemaTypography.monoChip.copyWith(
                          color: CinemaColors.crispOffWhite,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: CinemaSpacing.sm),
                  Text('GUIDED VIEWFINDER', style: CinemaTypography.monoChip),
                  const Spacer(),
                  const CinemaSpecPill(
                    label: 'STEP 04 HUD',
                    isActive: true,
                    showDot: true,
                  ),
                ],
              ),
              const Spacer(),
              HairlineContainer(
                padding: const EdgeInsets.all(CinemaSpacing.lg),
                borderColor: CinemaColors.cinemaAmber,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VIEWFINDER STANDBY // ${shot.movementType.code}',
                      style: CinemaTypography.monoCode.copyWith(
                        color: CinemaColors.cinemaAmber,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(shot.title, style: CinemaTypography.heroTitle),
                    const SizedBox(height: 6),
                    Text(shot.logline, style: CinemaTypography.bodySecondary),
                    const SizedBox(height: CinemaSpacing.md),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        CinemaSpecPill(
                          label: shot.aspectRatio.label,
                          isActive: true,
                        ),
                        CinemaSpecPill(label: shot.focalHint.specLabel),
                        CinemaSpecPill(label: shot.formattedDuration),
                        CinemaSpecPill(label: shot.cameraAngle.toUpperCase()),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
