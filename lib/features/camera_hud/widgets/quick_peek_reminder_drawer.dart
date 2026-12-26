import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cinema_spec_pill.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';
import '../../../shared/widgets/hairline_container.dart';
import '../../shot_brief/widgets/talent_cue_card_modal.dart';

/// Quick-peek in-viewfinder reminder drawer surfacing both **Operator** cues and
/// **Subject** timed beats without losing camera position or exiting the HUD.
Future<void> showQuickPeekReminderDrawer(
  BuildContext context, {
  required ShotSpec shot,
}) {
  CinemaHaptics.latch();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final double bottomInset = MediaQuery.viewPaddingOf(sheetContext).bottom;

      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.72,
        ),
        child: Container(
          margin: EdgeInsets.fromLTRB(10, 0, 10, bottomInset + 10),
          padding: const EdgeInsets.all(CinemaSpacing.md),
          decoration: BoxDecoration(
            color: CinemaColors.matteCharcoal,
            borderRadius: CinemaSpacing.radius8,
            border: Border.all(
              color: CinemaColors.strongBorder,
              width: CinemaSpacing.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'QUICK PEEK // ${shot.title.toUpperCase()}',
                      style: CinemaTypography.monoChip.copyWith(
                        color: CinemaColors.cinemaAmber,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CinemaSpecPill(
                    label: shot.formattedDuration,
                    isActive: true,
                  ),
                  const SizedBox(width: 8),
                  CinemaTactilePressable(
                    onTap: () => Navigator.of(sheetContext).pop(),
                    child: Container(
                      width: 28,
                      height: 28,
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
                        'X',
                        style: CinemaTypography.monoCode.copyWith(
                          color: CinemaColors.mutedTitanium,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: CinemaSpacing.sm),

              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Operator block
                      HairlineContainer(
                        color: CinemaColors.oledBlack,
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'OPERATOR // ${shot.cameraAngle.toUpperCase()} · ${shot.focalHint.specLabel}',
                              style: CinemaTypography.monoCode.copyWith(
                                color: CinemaColors.cinemaAmber,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _PeekLine(
                              label: 'STANCE',
                              text: shot.operatorGuide.stanceAndGrip,
                            ),
                            const SizedBox(height: 6),
                            _PeekLine(
                              label: 'VECTOR',
                              text: shot.operatorGuide.movementPath,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: CinemaColors.cinemaAmberSubtle,
                                borderRadius: CinemaSpacing.radius4,
                                border: Border.all(
                                  color: CinemaColors.cinemaAmber,
                                  width: CinemaSpacing.hairline,
                                ),
                              ),
                              child: Text(
                                'PRO TIP: ${shot.proTip}',
                                style: CinemaTypography.bodySecondary.copyWith(
                                  color: CinemaColors.crispOffWhite,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: CinemaSpacing.sm),

                      // Subject block
                      HairlineContainer(
                        color: CinemaColors.oledBlack,
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SUBJECT TIMED CUES',
                              style: CinemaTypography.monoCode.copyWith(
                                color: CinemaColors.crispOffWhite,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (int i = 0;
                                i < shot.subjectGuide.timedCues.length;
                                i++) ...[
                              _PeekLine(
                                label: shot.subjectGuide.timedCues[i].formattedTimestamp,
                                text: shot.subjectGuide.timedCues[i].action,
                                amberLabel: true,
                              ),
                              if (i < shot.subjectGuide.timedCues.length - 1)
                                const SizedBox(height: 6),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: CinemaSpacing.sm),

              CinemaTactilePressable(
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showTalentCueCard(context, shot: shot);
                },
                haptic: CinemaHaptics.actionCue,
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: CinemaColors.cinemaAmber,
                    borderRadius: CinemaSpacing.radius4,
                  ),
                  child: Text(
                    'SHOW TALENT CUE CARD ->',
                    style: CinemaTypography.buttonLabel,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _PeekLine extends StatelessWidget {
  const _PeekLine({
    required this.label,
    required this.text,
    this.amberLabel = false,
  });

  final String label;
  final String text;
  final bool amberLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: CinemaTypography.monoCode.copyWith(
              color: amberLabel
                  ? CinemaColors.cinemaAmber
                  : CinemaColors.mutedTitanium,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: CinemaTypography.bodySecondary.copyWith(
              color: CinemaColors.crispOffWhite,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
