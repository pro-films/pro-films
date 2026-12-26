import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../data/cinema_providers.dart';
import '../../../shared/widgets/cinema_spec_pill.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';
import '../../../shared/widgets/hairline_container.dart';
import 'trajectory_wireframe_preview.dart';

/// Launches the high-contrast **Shot Idea Dice** modal sheet so operators can
/// instantly draw a cinematic shot setup tailored to the active occasion (or all).
Future<void> showShotDiceSheet(
  BuildContext context, {
  required WidgetRef ref,
  required ValueChanged<ShotSpec> onOpenShot,
}) {
  final OccasionCategory? initialOccasion = ref.read(selectedOccasionProvider);
  CinemaHaptics.actionCue();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _ShotDiceSheet(
      initialOccasion: initialOccasion,
      onOpenShot: (shot) {
        Navigator.of(sheetContext).pop();
        onOpenShot(shot);
      },
    ),
  );
}

class _ShotDiceSheet extends StatefulWidget {
  const _ShotDiceSheet({
    required this.initialOccasion,
    required this.onOpenShot,
  });

  final OccasionCategory? initialOccasion;
  final ValueChanged<ShotSpec> onOpenShot;

  @override
  State<_ShotDiceSheet> createState() => _ShotDiceSheetState();
}

class _ShotDiceSheetState extends State<_ShotDiceSheet> {
  late bool _scopeToOccasion;
  late ShotSpec _currentShot;
  int _rollCount = 1;

  @override
  void initState() {
    super.initState();
    _scopeToOccasion = widget.initialOccasion != null;
    _currentShot = CinemaLibrary.rollRandomShot(
      occasion: _scopeToOccasion ? widget.initialOccasion : null,
    );
  }

  void _reroll() {
    CinemaHaptics.actionCue();
    setState(() {
      _currentShot = CinemaLibrary.rollRandomShot(
        occasion: _scopeToOccasion ? widget.initialOccasion : null,
        excludeShotId: _currentShot.id,
      );
      _rollCount += 1;
    });
  }

  void _toggleScope() {
    if (widget.initialOccasion == null) return;
    CinemaHaptics.tick();
    setState(() {
      _scopeToOccasion = !_scopeToOccasion;
      _currentShot = CinemaLibrary.rollRandomShot(
        occasion: _scopeToOccasion ? widget.initialOccasion : null,
        excludeShotId: _currentShot.id,
      );
      _rollCount += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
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
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: CinemaColors.cinemaAmber,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'SHOT IDEA DICE // DRAW #${_rollCount.toString().padLeft(2, '0')}',
                  style: CinemaTypography.monoChip.copyWith(
                    color: CinemaColors.cinemaAmber,
                  ),
                ),
              ),
              CinemaTactilePressable(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 30,
                  height: 30,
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
                    style: CinemaTypography.monoSpec.copyWith(
                      color: CinemaColors.mutedTitanium,
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (widget.initialOccasion != null) ...[
            const SizedBox(height: CinemaSpacing.sm),
            Row(
              children: [
                Text('SCOPE', style: CinemaTypography.monoCode),
                const SizedBox(width: 8),
                CinemaTactilePressable(
                  onTap: _toggleScope,
                  child: CinemaSpecPill(
                    label: _scopeToOccasion
                        ? widget.initialOccasion!.shortLabel.toUpperCase()
                        : 'ALL OCCASIONS',
                    isActive: _scopeToOccasion,
                    showDot: true,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: CinemaSpacing.md),

          // Animated drawn shot card
          AnimatedSwitcher(
            duration: CinemaMotion.normal,
            switchInCurve: CinemaMotion.expoOut,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey<String>('${_currentShot.id}-$_rollCount'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 136,
                  width: double.infinity,
                  child: TrajectoryWireframePreview(
                    movementType: _currentShot.movementType,
                    shot: _currentShot,
                    animate: true,
                    showEdgeLabels: true,
                    aspectTag: _currentShot.aspectRatio.label,
                  ),
                ),
                const SizedBox(height: CinemaSpacing.sm),
                Text(
                  _currentShot.title,
                  style: CinemaTypography.screenTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  _currentShot.logline,
                  style: CinemaTypography.bodySecondary,
                ),
                const SizedBox(height: CinemaSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    CinemaSpecPill(
                      label: _currentShot.formattedDuration,
                      isActive: true,
                    ),
                    CinemaSpecPill(label: _currentShot.movementType.shortTag),
                    CinemaSpecPill(label: _currentShot.focalHint.specLabel),
                    CinemaSpecPill(label: _currentShot.cameraAngle.toUpperCase()),
                  ],
                ),
                const SizedBox(height: CinemaSpacing.sm),
                HairlineContainer(
                  color: CinemaColors.oledBlack,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TeaserLine(
                        role: 'OP',
                        text: _currentShot.operatorGuide.stanceAndGrip,
                      ),
                      const SizedBox(height: 8),
                      _TeaserLine(
                        role: 'SUBJ ${_currentShot.subjectGuide.timedCues.first.formattedTimestamp}',
                        text: _currentShot.subjectGuide.timedCues.first.action,
                        amberRole: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: CinemaSpacing.md),

          // Actions
          Row(
            children: [
              Expanded(
                flex: 2,
                child: CinemaTactilePressable(
                  onTap: _reroll,
                  haptic: CinemaHaptics.actionCue,
                  child: Container(
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: CinemaColors.subtleGraphite,
                      borderRadius: CinemaSpacing.radius4,
                      border: Border.all(
                        color: CinemaColors.strongBorder,
                        width: CinemaSpacing.border,
                      ),
                    ),
                    child: Text(
                      'RE-ROLL',
                      style: CinemaTypography.monoSpec.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: CinemaTactilePressable(
                  onTap: () => widget.onOpenShot(_currentShot),
                  haptic: CinemaHaptics.latch,
                  child: Container(
                    height: 46,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: CinemaColors.cinemaAmber,
                      borderRadius: CinemaSpacing.radius4,
                    ),
                    child: Text(
                      'OPEN SHOT BRIEF ->',
                      style: CinemaTypography.buttonLabel,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeaserLine extends StatelessWidget {
  const _TeaserLine({
    required this.role,
    required this.text,
    this.amberRole = false,
  });

  final String role;
  final String text;
  final bool amberRole;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            role,
            style: CinemaTypography.monoCode.copyWith(
              color: amberRole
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
              fontSize: 12,
              color: CinemaColors.crispOffWhite,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
