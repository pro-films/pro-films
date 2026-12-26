import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../shared/widgets/cinema_spec_pill.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';
import '../../../shared/widgets/mood_swatch_strip.dart';
import 'trajectory_wireframe_preview.dart';

/// Asymmetric editorial Bento grid of curated cinema templates.
/// Alternates wide full-width feature rows with crisp 2-column Bento pairs.
class TemplateBentoGrid extends StatelessWidget {
  const TemplateBentoGrid({
    super.key,
    required this.templates,
    required this.completedShots,
    required this.onSelectTemplate,
  });

  final List<CinemaTemplate> templates;
  final Set<String> completedShots;
  final void Function(CinemaTemplate template, String heroTag) onSelectTemplate;

  @override
  Widget build(BuildContext context) {
    if (templates.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Widget> rows = <Widget>[];
    int cursor = 0;
    int staggerIndex = 0;

    if (templates.length == 2) {
      rows.add(
        _PairRow(
          left: templates[0],
          right: templates[1],
          completedShots: completedShots,
          onSelectTemplate: onSelectTemplate,
          staggerBase: 0,
        ),
      );
    } else {
      while (cursor < templates.length) {
        final int remaining = templates.length - cursor;
        // Wide editorial card every triad lead, or if only 1 card remains.
        final bool useWide = (cursor % 3 == 0) || remaining == 1;

        if (useWide) {
          final CinemaTemplate tpl = templates[cursor];
          final String tag = 'hero-grid-${tpl.id}';
          rows.add(
            _WideBentoCard(
              template: tpl,
              heroTag: tag,
              completedCount: _doneCount(tpl),
              onTap: () => onSelectTemplate(tpl, tag),
            )
                .animate(key: ValueKey<String>('wide-${tpl.id}'))
                .fadeIn(
                  delay: Duration(milliseconds: (staggerIndex * 35).clamp(0, 180)),
                  duration: CinemaMotion.normal,
                  curve: CinemaMotion.expoOut,
                )
                .slideY(
                  begin: 0.035,
                  end: 0,
                  delay: Duration(milliseconds: (staggerIndex * 35).clamp(0, 180)),
                  duration: CinemaMotion.normal,
                  curve: CinemaMotion.expoOut,
                ),
          );
          cursor += 1;
          staggerIndex += 1;
        } else {
          rows.add(
            _PairRow(
              left: templates[cursor],
              right: templates[cursor + 1],
              completedShots: completedShots,
              onSelectTemplate: onSelectTemplate,
              staggerBase: staggerIndex,
            ),
          );
          cursor += 2;
          staggerIndex += 2;
        }

        if (cursor < templates.length) {
          rows.add(const SizedBox(height: 10));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  int _doneCount(CinemaTemplate template) =>
      template.shots.where((s) => completedShots.contains(s.id)).length;
}

class _PairRow extends StatelessWidget {
  const _PairRow({
    required this.left,
    required this.right,
    required this.completedShots,
    required this.onSelectTemplate,
    required this.staggerBase,
  });

  final CinemaTemplate left;
  final CinemaTemplate right;
  final Set<String> completedShots;
  final void Function(CinemaTemplate template, String heroTag) onSelectTemplate;
  final int staggerBase;

  int _doneCount(CinemaTemplate template) =>
      template.shots.where((s) => completedShots.contains(s.id)).length;

  @override
  Widget build(BuildContext context) {
    final String leftTag = 'hero-grid-${left.id}';
    final String rightTag = 'hero-grid-${right.id}';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _CompactBentoCard(
              template: left,
              heroTag: leftTag,
              completedCount: _doneCount(left),
              onTap: () => onSelectTemplate(left, leftTag),
            )
                .animate(key: ValueKey<String>('pair-${left.id}'))
                .fadeIn(
                  delay: Duration(milliseconds: (staggerBase * 35).clamp(0, 180)),
                  duration: CinemaMotion.normal,
                  curve: CinemaMotion.expoOut,
                )
                .slideY(
                  begin: 0.035,
                  end: 0,
                  delay: Duration(milliseconds: (staggerBase * 35).clamp(0, 180)),
                  duration: CinemaMotion.normal,
                  curve: CinemaMotion.expoOut,
                ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _CompactBentoCard(
              template: right,
              heroTag: rightTag,
              completedCount: _doneCount(right),
              onTap: () => onSelectTemplate(right, rightTag),
            )
                .animate(key: ValueKey<String>('pair-${right.id}'))
                .fadeIn(
                  delay: Duration(
                    milliseconds: ((staggerBase + 1) * 35).clamp(0, 210),
                  ),
                  duration: CinemaMotion.normal,
                  curve: CinemaMotion.expoOut,
                )
                .slideY(
                  begin: 0.035,
                  end: 0,
                  delay: Duration(
                    milliseconds: ((staggerBase + 1) * 35).clamp(0, 210),
                  ),
                  duration: CinemaMotion.normal,
                  curve: CinemaMotion.expoOut,
                ),
          ),
        ],
      ),
    );
  }
}

class _WideBentoCard extends StatelessWidget {
  const _WideBentoCard({
    required this.template,
    required this.heroTag,
    required this.completedCount,
    required this.onTap,
  });

  final CinemaTemplate template;
  final String heroTag;
  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset mood = CinemaLibrary.moodById(template.primaryMoodId);

    return CinemaTactilePressable(
      onTap: onTap,
      haptic: CinemaHaptics.latch,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CinemaColors.matteCharcoal,
          borderRadius: CinemaSpacing.radius6,
          border: Border.all(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${template.occasion.code} · ${template.difficulty.label}',
                          style: CinemaTypography.monoCode.copyWith(
                            color: CinemaColors.mutedTitanium,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      MoodSwatchStrip(mood: mood, swatchWidth: 7, swatchHeight: 9),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Hero(
                    tag: heroTag,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        template.title,
                        style: CinemaTypography.cardTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    template.subtitle,
                    style: CinemaTypography.bodySecondary.copyWith(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          template.metadataLine,
                          style: CinemaTypography.monoChip.copyWith(
                            color: CinemaColors.crispOffWhite,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (completedCount > 0) ...[
                        const SizedBox(width: 8),
                        CinemaSpecPill(
                          label: '$completedCount/${template.shotCount}',
                          isActive: true,
                          showDot: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 88,
                  height: 74,
                  child: TrajectoryWireframePreview(
                    movementType: template.signatureMovement,
                    animate: false,
                    isCompact: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  template.signatureMovement.shortTag,
                  style: CinemaTypography.monoCode.copyWith(
                    color: CinemaColors.cinemaAmber,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactBentoCard extends StatelessWidget {
  const _CompactBentoCard({
    required this.template,
    required this.heroTag,
    required this.completedCount,
    required this.onTap,
  });

  final CinemaTemplate template;
  final String heroTag;
  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset mood = CinemaLibrary.moodById(template.primaryMoodId);

    return CinemaTactilePressable(
      onTap: onTap,
      haptic: CinemaHaptics.latch,
      child: Container(
        padding: const EdgeInsets.all(12),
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
                  template.occasion.code,
                  style: CinemaTypography.monoCode.copyWith(
                    color: CinemaColors.mutedTitanium,
                  ),
                ),
                const Spacer(),
                MoodSwatchStrip(
                  mood: mood,
                  showCode: false,
                  swatchWidth: 7,
                  swatchHeight: 8,
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 62,
              width: double.infinity,
              child: TrajectoryWireframePreview(
                movementType: template.signatureMovement,
                animate: false,
                isCompact: true,
              ),
            ),
            const SizedBox(height: 10),
            Hero(
              tag: heroTag,
              child: Material(
                type: MaterialType.transparency,
                child: Text(
                  template.title,
                  style: CinemaTypography.cardTitle.copyWith(fontSize: 15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              template.signatureMovement.shortTag,
              style: CinemaTypography.monoCode.copyWith(
                color: CinemaColors.cinemaAmber,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    template.metadataLine,
                    style: CinemaTypography.monoCode.copyWith(
                      color: CinemaColors.crispOffWhite,
                      letterSpacing: 0.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (completedCount > 0) ...[
                  const SizedBox(width: 4),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: CinemaColors.cinemaAmber,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
