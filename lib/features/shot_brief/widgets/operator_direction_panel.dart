import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../shared/widgets/hairline_container.dart';

/// Behind-the-lens physical blocking guide for the camera operator.
class OperatorDirectionPanel extends StatelessWidget {
  const OperatorDirectionPanel({
    super.key,
    required this.shot,
  });

  final ShotSpec shot;

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset mood = CinemaLibrary.moodById(shot.recommendedMoodId);
    final OperatorGuide op = shot.operatorGuide;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 4-cell technical spec grid
        Row(
          children: [
            Expanded(
              child: _SpecCell(label: 'LENS', value: shot.focalHint.specLabel),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SpecCell(label: 'PACE', value: shot.speed.label.toUpperCase()),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _SpecCell(label: 'ANGLE', value: shot.cameraAngle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SpecCell(
                label: 'FRAME / LUT',
                value: '${shot.aspectRatio.label} · ${mood.shortCode}',
              ),
            ),
          ],
        ),
        const SizedBox(height: CinemaSpacing.sm),

        // Numbered physical blocking cards
        _ExecutionStepCard(
          indexLabel: '01',
          title: 'STANCE & GRIP',
          body: op.stanceAndGrip,
        ),
        const SizedBox(height: 8),
        _ExecutionStepCard(
          indexLabel: '02',
          title: 'START POSITION',
          body: op.startPosition,
        ),
        const SizedBox(height: 8),
        _ExecutionStepCard(
          indexLabel: '03',
          title: 'MOVEMENT VECTOR',
          body: op.movementPath,
        ),
        const SizedBox(height: 8),
        _ExecutionStepCard(
          indexLabel: '04',
          title: 'END FRAME',
          body: op.endFrame,
        ),
        const SizedBox(height: CinemaSpacing.sm),

        // Pre-roll checklist
        HairlineContainer(
          color: CinemaColors.oledBlack,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PRE-ROLL CHECKLIST',
                style: CinemaTypography.monoCode.copyWith(
                  color: CinemaColors.mutedTitanium,
                ),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < op.quickChecklist.length; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Container(
                        width: 5,
                        height: 5,
                        color: CinemaColors.cinemaAmber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        op.quickChecklist[i],
                        style: CinemaTypography.bodySecondary.copyWith(
                          color: CinemaColors.crispOffWhite,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
                if (i < op.quickChecklist.length - 1) const SizedBox(height: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: CinemaSpacing.sm),

        // Pro tip lighting & framing secret
        HairlineContainer(
          color: CinemaColors.cinemaAmberSubtle,
          borderColor: CinemaColors.cinemaAmber,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PRO TIP // LIGHTING & FRAMING',
                style: CinemaTypography.monoCode.copyWith(
                  color: CinemaColors.cinemaAmber,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                shot.proTip,
                style: CinemaTypography.bodyPrimary.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecCell extends StatelessWidget {
  const _SpecCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return HairlineContainer(
      color: CinemaColors.matteCharcoal,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: CinemaTypography.monoCode),
          const SizedBox(height: 4),
          Text(
            value,
            style: CinemaTypography.monoSpec.copyWith(
              color: CinemaColors.crispOffWhite,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ExecutionStepCard extends StatelessWidget {
  const _ExecutionStepCard({
    required this.indexLabel,
    required this.title,
    required this.body,
  });

  final String indexLabel;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return HairlineContainer(
      color: CinemaColors.matteCharcoal,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            indexLabel,
            style: CinemaTypography.monoCueTimestamp,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '// $title',
                  style: CinemaTypography.monoCode.copyWith(
                    color: CinemaColors.mutedTitanium,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: CinemaTypography.bodyPrimary.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
