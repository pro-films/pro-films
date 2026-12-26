import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cinema_spec_pill.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';

/// Opens the full-screen high-contrast **Talent Cue Card** with a tactile 3D flip
/// transition so the camera operator can hold the phone up and brief talent in 2 seconds.
Future<void> showTalentCueCard(
  BuildContext context, {
  required ShotSpec shot,
}) {
  CinemaHaptics.actionCue();

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss Talent Cue Card',
    barrierColor: CinemaColors.oledBlack,
    transitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (dialogContext, _, _) => _TalentCueCardScreen(shot: shot),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final double curved =
          Curves.easeOutExpo.transform(animation.value.clamp(0.0, 1.0));
      final double angleY = (1.0 - curved) * (math.pi * 0.36);

      return Opacity(
        opacity: curved,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angleY),
          child: child,
        ),
      );
    },
  );
}

class _TalentCueCardScreen extends StatefulWidget {
  const _TalentCueCardScreen({required this.shot});

  final ShotSpec shot;

  @override
  State<_TalentCueCardScreen> createState() => _TalentCueCardScreenState();
}

class _TalentCueCardScreenState extends State<_TalentCueCardScreen> {
  bool _inverted = false;

  void _toggleOrientation() {
    CinemaHaptics.latch();
    setState(() => _inverted = !_inverted);
  }

  @override
  Widget build(BuildContext context) {
    final ShotSpec shot = widget.shot;
    final List<String> steps = shot.subjectGuide.talentCueCardSteps;
    final List<TimedSubjectCue> cues = shot.subjectGuide.timedCues;

    return Material(
      color: CinemaColors.oledBlack,
      child: SafeArea(
        child: AnimatedRotation(
          turns: _inverted ? 0.5 : 0.0,
          duration: CinemaMotion.normal,
          curve: CinemaMotion.expoOut,
          child: Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(CinemaSpacing.md),
            decoration: BoxDecoration(
              color: CinemaColors.oledBlack,
              borderRadius: CinemaSpacing.radius8,
              border: Border.all(
                color: CinemaColors.cinemaAmber,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: CinemaColors.cinemaAmber,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'TALENT CUE CARD',
                        style: CinemaTypography.monoChip.copyWith(
                          color: CinemaColors.cinemaAmber,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    CinemaSpecPill(
                      label: shot.formattedDuration,
                      isActive: true,
                    ),
                    const SizedBox(width: 8),
                    CinemaTactilePressable(
                      onTap: _toggleOrientation,
                      haptic: CinemaHaptics.latch,
                      child: Container(
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: CinemaColors.subtleGraphite,
                          borderRadius: CinemaSpacing.radius4,
                          border: Border.all(
                            color: CinemaColors.strongBorder,
                            width: CinemaSpacing.hairline,
                          ),
                        ),
                        child: Text(
                          'FLIP 180°',
                          style: CinemaTypography.monoCode.copyWith(
                            color: CinemaColors.crispOffWhite,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CinemaSpacing.md),

                Text(
                  shot.title,
                  style: CinemaTypography.screenTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  shot.subjectGuide.characterBrief,
                  style: CinemaTypography.bodySecondary.copyWith(
                    color: CinemaColors.cinemaAmber,
                    fontSize: 13.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: CinemaSpacing.md),
                Container(
                  height: CinemaSpacing.hairline,
                  color: CinemaColors.hairlineBorder,
                ),

                // Three giant high-contrast scannable steps
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: CinemaSpacing.md),
                    itemCount: steps.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: CinemaSpacing.md),
                    itemBuilder: (context, index) {
                      final String rawStep = steps[index];
                      // Strip leading "1. " prefix so our bold amber index anchors cleanly.
                      final String cleanedStep = rawStep.replaceFirst(
                        RegExp(r'^\d+\.\s*'),
                        '',
                      );
                      final String? cueTimestamp = index < cues.length
                          ? cues[index].formattedTimestamp
                          : null;

                      return Container(
                        padding: const EdgeInsets.all(CinemaSpacing.md),
                        decoration: BoxDecoration(
                          color: CinemaColors.matteCharcoal,
                          borderRadius: CinemaSpacing.radius6,
                          border: Border.all(
                            color: CinemaColors.hairlineBorder,
                            width: CinemaSpacing.border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '0${index + 1}',
                                  style: CinemaTypography.monoCueTimestamp.copyWith(
                                    fontSize: 14,
                                  ),
                                ),
                                if (cueTimestamp != null) ...[
                                  const SizedBox(width: 8),
                                  CinemaSpecPill(
                                    label: 'AT $cueTimestamp',
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cleanedStep,
                              style: CinemaTypography.talentCardStep.copyWith(
                                fontSize: 25,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Close button
                CinemaTactilePressable(
                  onTap: () => Navigator.of(context).pop(),
                  haptic: CinemaHaptics.latch,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: CinemaColors.cinemaAmber,
                      borderRadius: CinemaSpacing.radius4,
                    ),
                    child: Text(
                      'FLIP BACK TO BRIEF',
                      style: CinemaTypography.buttonLabel,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
