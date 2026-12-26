import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/cinema_segmented_control.dart';
import '../../shared/widgets/cinema_spec_pill.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import '../../shared/widgets/mood_swatch_strip.dart';
import 'widgets/blocking_stage_canvas.dart';
import 'widgets/operator_direction_panel.dart';
import 'widgets/sequence_filmstrip.dart';
import 'widgets/subject_direction_panel.dart';
import 'widgets/talent_cue_card_modal.dart';

enum _BriefRoleTab { operatorRole, subjectRole }

/// Screen 2 — **Director's Shot Brief & Interactive Blocking Stage**.
/// Houses the dark-blueprint Top/Side interactive Bezier canvas (~40–42% of mobile
/// height), synced timecode scrubber & speed controls, Dual-Role `OPERATOR | SUBJECT`
/// hardware toggle, full-screen **Show Talent** flip cue card, multi-shot sequence
/// filmstrip, and the high-contrast `LAUNCH GUIDED CAMERA ->` CTA.
class ShotBriefScreen extends ConsumerStatefulWidget {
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

  @override
  ConsumerState<ShotBriefScreen> createState() => _ShotBriefScreenState();
}

class _ShotBriefScreenState extends ConsumerState<ShotBriefScreen>
    with SingleTickerProviderStateMixin {
  late final CinemaTemplate? _template;
  late ShotSpec _activeShot;
  late final AnimationController _playbackController;

  BlockingViewMode _viewMode = BlockingViewMode.top;
  _BriefRoleTab _activeRole = _BriefRoleTab.operatorRole;
  bool _isPlaying = true;
  bool _resumeAfterScrub = false;
  double _speedMultiplier = 1.0;

  @override
  void initState() {
    super.initState();
    _template = widget.templateId != null
        ? CinemaLibrary.templateById(widget.templateId!)
        : null;

    final ShotSpec? standalone =
        widget.shotId != null ? CinemaLibrary.shotById(widget.shotId!) : null;

    _activeShot = standalone ??
        (_template != null
            ? (widget.initialShotId != null
                ? _template.shots.firstWhere(
                    (s) => s.id == widget.initialShotId,
                    orElse: () => _template.shots.first,
                  )
                : _template.shots.first)
            : CinemaLibrary.allShots.first);

    _playbackController = AnimationController(
      vsync: this,
      duration: _durationForShot(_activeShot, _speedMultiplier),
    )..repeat();
  }

  @override
  void dispose() {
    _playbackController.dispose();
    super.dispose();
  }

  Duration _durationForShot(ShotSpec shot, double speed) {
    final int ms = ((shot.durationSeconds * 1000) / speed).round().clamp(800, 30000);
    return Duration(milliseconds: ms);
  }

  void _selectShot(ShotSpec shot) {
    if (shot.id == _activeShot.id) return;
    setState(() {
      _activeShot = shot;
      _playbackController.duration = _durationForShot(shot, _speedMultiplier);
      _playbackController.value = 0.0;
      if (_isPlaying) {
        _playbackController.repeat();
      }
    });
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _playbackController.repeat();
      } else {
        _playbackController.stop();
      }
    });
  }

  void _toggleSpeed() {
    final double nextSpeed = _speedMultiplier < 1.0 ? 1.0 : 0.5;
    final double currentPos = _playbackController.value;
    setState(() {
      _speedMultiplier = nextSpeed;
      _playbackController.duration = _durationForShot(_activeShot, nextSpeed);
      _playbackController.value = currentPos;
      if (_isPlaying) {
        _playbackController.repeat();
      }
    });
  }

  void _onScrubStart() {
    _resumeAfterScrub = _isPlaying;
    _playbackController.stop();
  }

  void _onScrubUpdate(double normalizedProgress) {
    _playbackController.value = normalizedProgress.clamp(0.0, 1.0);
  }

  void _onScrubEnd() {
    if (_resumeAfterScrub && _isPlaying) {
      _playbackController.repeat();
    }
  }

  void _seekToTimestamp(double timestampSeconds) {
    final double ratio = _activeShot.durationSeconds > 0
        ? (timestampSeconds / _activeShot.durationSeconds).clamp(0.0, 1.0)
        : 0.0;
    _playbackController.value = ratio;
    if (_isPlaying) {
      _playbackController.repeat();
    }
  }

  void _navigateBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _launchCamera() {
    CinemaHaptics.actionCue();
    final String query = _template != null ? '?templateId=${_template.id}' : '';
    context.push('/camera/${_activeShot.id}$query');
  }

  @override
  Widget build(BuildContext context) {
    final Set<String> completedShots = ref.watch(completedShotsProvider);
    final completedNotifier = ref.read(completedShotsProvider.notifier);

    final ColorMoodPreset mood = CinemaLibrary.moodById(
      _template?.primaryMoodId ?? _activeShot.recommendedMoodId,
    );
    final int activeShotIndex = _template != null
        ? _template.shots.indexWhere((s) => s.id == _activeShot.id)
        : -1;
    final bool isStandaloneDone = completedShots.contains(_activeShot.id);

    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double stageHeight = (screenHeight * 0.40).clamp(196.0, 336.0);

    final String heroTitleText = _template?.title ?? _activeShot.title;
    final Widget titleWidget = Text(
      heroTitleText,
      style: CinemaTypography.screenTitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );

    return Scaffold(
      backgroundColor: CinemaColors.oledBlack,
      body: SafeArea(
        bottom: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Compact hardware top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CinemaSpacing.md,
                CinemaSpacing.xs,
                CinemaSpacing.md,
                CinemaSpacing.xs,
              ),
              child: Row(
                children: [
                  CinemaTactilePressable(
                    onTap: _navigateBack,
                    child: Container(
                      height: 32,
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
                  Expanded(
                    child: Text(
                      'DIRECTOR BRIEF',
                      style: CinemaTypography.monoChip,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_template == null)
                    CinemaTactilePressable(
                      onTap: () => completedNotifier.toggle(_activeShot.id),
                      haptic: CinemaHaptics.latch,
                      child: CinemaSpecPill(
                        label: isStandaloneDone ? '✓ DONE' : 'MARK DONE',
                        isActive: isStandaloneDone,
                        showDot: isStandaloneDone,
                      ),
                    )
                  else
                    CinemaSpecPill(
                      label: _activeShot.aspectRatio.label,
                      isActive: true,
                    ),
                ],
              ),
            ),

            // Top Interactive Blocking Stage Canvas (~40–42% of mobile viewport)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
              child: SizedBox(
                height: stageHeight,
                child: BlockingStageCanvas(
                  shot: _activeShot,
                  playbackController: _playbackController,
                  viewMode: _viewMode,
                  isPlaying: _isPlaying,
                  speedMultiplier: _speedMultiplier,
                  onViewModeChanged: (mode) => setState(() => _viewMode = mode),
                  onTogglePlay: _togglePlay,
                  onToggleSpeed: _toggleSpeed,
                  onScrubStart: _onScrubStart,
                  onScrubUpdate: _onScrubUpdate,
                  onScrubEnd: _onScrubEnd,
                ),
              ),
            ),
            const SizedBox(height: CinemaSpacing.xs),

            // Scrollable Brief + Dual-Role Switcher
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  CinemaSpacing.md,
                  CinemaSpacing.xs,
                  CinemaSpacing.md,
                  CinemaSpacing.md,
                ),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.heroTag != null &&
                                widget.heroTag!.isNotEmpty)
                              Hero(
                                tag: widget.heroTag!,
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: titleWidget,
                                ),
                              )
                            else
                              titleWidget,
                            const SizedBox(height: 3),
                            Text(
                              _template != null
                                  ? 'SHOT 0${activeShotIndex + 1} // ${_activeShot.title.toUpperCase()}'
                                  : _activeShot.logline,
                              style: _template != null
                                  ? CinemaTypography.monoCode.copyWith(
                                      color: CinemaColors.cinemaAmber,
                                      fontSize: 10.5,
                                    )
                                  : CinemaTypography.bodySecondary.copyWith(
                                      fontSize: 12.5,
                                    ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      MoodSwatchStrip(mood: mood),
                    ],
                  ),
                  const SizedBox(height: CinemaSpacing.xs),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      CinemaSpecPill(
                        label: _activeShot.formattedDuration,
                        isActive: true,
                      ),
                      CinemaSpecPill(label: _activeShot.movementType.shortTag),
                      CinemaSpecPill(label: _activeShot.focalHint.specLabel),
                      CinemaSpecPill(
                        label: _activeShot.lightingCondition.label.toUpperCase(),
                      ),
                    ],
                  ),
                  const SizedBox(height: CinemaSpacing.sm),

                  // Dual-Role Switcher + quick Talent Flip button
                  Row(
                    children: [
                      Expanded(
                        child: CinemaSegmentedControl<_BriefRoleTab>(
                          height: 38,
                          selected: _activeRole,
                          onChanged: (role) => setState(() => _activeRole = role),
                          segments: [
                            const (
                              value: _BriefRoleTab.operatorRole,
                              label: 'OPERATOR',
                              badge: 'OP',
                            ),
                            (
                              value: _BriefRoleTab.subjectRole,
                              label: 'SUBJECT',
                              badge: '${_activeShot.subjectGuide.timedCues.length} CUES',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      CinemaTactilePressable(
                        onTap: () => showTalentCueCard(context, shot: _activeShot),
                        haptic: CinemaHaptics.actionCue,
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: CinemaColors.subtleGraphite,
                            borderRadius: CinemaSpacing.radius6,
                            border: Border.all(
                              color: CinemaColors.cinemaAmber,
                              width: CinemaSpacing.hairline,
                            ),
                          ),
                          child: Text(
                            'TALENT',
                            style: CinemaTypography.monoCode.copyWith(
                              color: CinemaColors.cinemaAmber,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CinemaSpacing.sm),

                  // Role panel body
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: CinemaMotion.expoOut,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.02),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _activeRole == _BriefRoleTab.operatorRole
                        ? OperatorDirectionPanel(
                            key: ValueKey<String>('op-${_activeShot.id}'),
                            shot: _activeShot,
                          )
                        : SubjectDirectionPanel(
                            key: ValueKey<String>('subj-${_activeShot.id}'),
                            shot: _activeShot,
                            playbackController: _playbackController,
                            onSeekToTimestamp: _seekToTimestamp,
                            onShowTalentCard: () =>
                                showTalentCueCard(context, shot: _activeShot),
                          ),
                  ),
                ],
              ),
            ),

            // Pinned Bottom Hardware Dock (Sequence Filmstrip + Launch CTA)
            Container(
              decoration: const BoxDecoration(
                color: CinemaColors.oledBlack,
                border: Border(
                  top: BorderSide(
                    color: CinemaColors.hairlineBorder,
                    width: CinemaSpacing.hairline,
                  ),
                ),
              ),
              padding: const EdgeInsets.only(
                top: CinemaSpacing.xs,
                bottom: CinemaSpacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_template != null) ...[
                    SequenceFilmstrip(
                      template: _template,
                      activeShotId: _activeShot.id,
                      completedShots: completedShots,
                      onSelectShot: _selectShot,
                      onToggleCompleted: () =>
                          completedNotifier.toggle(_activeShot.id),
                    ),
                    const SizedBox(height: CinemaSpacing.xs),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CinemaSpacing.md,
                    ),
                    child: CinemaTactilePressable(
                      onTap: _launchCamera,
                      haptic: CinemaHaptics.actionCue,
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(
                          horizontal: CinemaSpacing.md,
                        ),
                        decoration: const BoxDecoration(
                          color: CinemaColors.cinemaAmber,
                          borderRadius: CinemaSpacing.radius4,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'LAUNCH GUIDED CAMERA',
                              style: CinemaTypography.buttonLabel,
                            ),
                            const Spacer(),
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
                    ),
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
