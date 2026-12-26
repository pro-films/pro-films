import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';
import '../../../shared/widgets/hairline_container.dart';

/// In-front-of-the-lens direction displaying character energy, a one-tap
/// **"Show Talent"** cue card launcher, and a live-synced **Timed Action Timeline**.
class SubjectDirectionPanel extends StatelessWidget {
  const SubjectDirectionPanel({
    super.key,
    required this.shot,
    required this.playbackController,
    required this.onSeekToTimestamp,
    required this.onShowTalentCard,
  });

  final ShotSpec shot;
  final AnimationController playbackController;
  final ValueChanged<double> onSeekToTimestamp;
  final VoidCallback onShowTalentCard;

  int _activeCueIndex(double elapsedSeconds) {
    final List<TimedSubjectCue> cues = shot.subjectGuide.timedCues;
    int active = 0;
    for (int i = 0; i < cues.length; i++) {
      if (elapsedSeconds >= cues[i].timestampSeconds - 0.05) {
        active = i;
      }
    }
    return active;
  }

  @override
  Widget build(BuildContext context) {
    final List<TimedSubjectCue> cues = shot.subjectGuide.timedCues;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Character brief + high-contrast Show Talent CTA
        HairlineContainer(
          color: CinemaColors.matteCharcoal,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CHARACTER & ENERGY',
                style: CinemaTypography.monoCode.copyWith(
                  color: CinemaColors.cinemaAmber,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                shot.subjectGuide.characterBrief,
                style: CinemaTypography.bodyPrimary.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 12),
              CinemaTactilePressable(
                onTap: onShowTalentCard,
                haptic: CinemaHaptics.actionCue,
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: CinemaColors.subtleGraphite,
                    borderRadius: CinemaSpacing.radius4,
                    border: Border.all(
                      color: CinemaColors.cinemaAmber,
                      width: CinemaSpacing.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: CinemaColors.cinemaAmber,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'SHOW TALENT CUE CARD',
                        style: CinemaTypography.monoSpec.copyWith(
                          color: CinemaColors.crispOffWhite,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'FLIP ->',
                        style: CinemaTypography.monoCode.copyWith(
                          color: CinemaColors.cinemaAmber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CinemaSpacing.md),

        Row(
          children: [
            Text(
              'TIMED ACTION TIMELINE',
              style: CinemaTypography.sectionLabel,
            ),
            const Spacer(),
            Text(
              'TAP CUE TO SCRUB',
              style: CinemaTypography.monoCode,
            ),
          ],
        ),
        const SizedBox(height: CinemaSpacing.xs),

        // Leaf AnimatedBuilder highlighting only the active cue beat
        AnimatedBuilder(
          animation: playbackController,
          builder: (context, _) {
            final double elapsed =
                playbackController.value * shot.durationSeconds;
            final int activeIdx = _activeCueIndex(elapsed);

            return Column(
              children: [
                for (int i = 0; i < cues.length; i++) ...[
                  _CueTimelineRow(
                    cue: cues[i],
                    isActive: i == activeIdx,
                    isLast: i == cues.length - 1,
                    onTap: () {
                      CinemaHaptics.tick();
                      onSeekToTimestamp(cues[i].timestampSeconds);
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CueTimelineRow extends StatelessWidget {
  const _CueTimelineRow({
    required this.cue,
    required this.isActive,
    required this.isLast,
    required this.onTap,
  });

  final TimedSubjectCue cue;
  final bool isActive;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline node & rail
            SizedBox(
              width: 22,
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  Container(
                    width: isActive ? 10 : 7,
                    height: isActive ? 10 : 7,
                    decoration: BoxDecoration(
                      color: isActive
                          ? CinemaColors.cinemaAmber
                          : CinemaColors.subtleGraphite,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive
                            ? CinemaColors.cinemaAmber
                            : CinemaColors.strongBorder,
                        width: 1.2,
                      ),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        color: CinemaColors.hairlineBorder,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 6),

            // Cue card
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                child: AnimatedContainer(
                  duration: CinemaMotion.fast,
                  curve: CinemaMotion.expoOut,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isActive
                        ? CinemaColors.subtleGraphite
                        : CinemaColors.matteCharcoal,
                    borderRadius: CinemaSpacing.radius6,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            cue.formattedTimestamp,
                            style: CinemaTypography.monoCueTimestamp.copyWith(
                              color: isActive
                                  ? CinemaColors.cinemaAmber
                                  : CinemaColors.mutedTitanium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cue.hudBanner,
                              style: CinemaTypography.monoCode.copyWith(
                                color: isActive
                                    ? CinemaColors.crispOffWhite
                                    : CinemaColors.dimTitanium,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isActive)
                            Text(
                              'ACTIVE',
                              style: CinemaTypography.monoCode.copyWith(
                                color: CinemaColors.cinemaAmber,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        cue.action,
                        style: CinemaTypography.bodyPrimary.copyWith(
                          fontSize: 13,
                          color: isActive
                              ? CinemaColors.crispOffWhite
                              : CinemaColors.mutedTitanium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
