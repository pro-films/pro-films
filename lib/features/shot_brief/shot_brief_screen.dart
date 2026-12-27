import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/character_3d_stage.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import '../../shared/widgets/real_video_preview.dart';
import 'widgets/talent_cue_card_modal.dart';

enum _StageMode { preview, stage3d }

/// Redesigned visual-first **Shot Brief & 3D Studio**.
/// Top 54%: Full-bleed animated real-footage preview OR interactive drag-to-orbit
/// **3D Character Studio**. Bottom: scannable shot strip, ultra-concise camera
/// move + clickable timed subject cue pills, and bold `Open Camera` pill CTA.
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

  _StageMode _stageMode = _StageMode.preview;
  Stage3DViewPreset _viewPreset = Stage3DViewPreset.orbit;
  bool _isPlaying = true;
  double _speed = 1.0;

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
      duration: _durationForShot(_activeShot, _speed),
    )..repeat();
  }

  @override
  void dispose() {
    _playbackController.dispose();
    super.dispose();
  }

  Duration _durationForShot(ShotSpec shot, double speed) {
    final int ms = ((shot.durationSeconds * 1000) / speed).round().clamp(900, 24000);
    return Duration(milliseconds: ms);
  }

  void _selectShot(ShotSpec shot) {
    if (shot.id == _activeShot.id) return;
    CinemaHaptics.tick();
    setState(() {
      _activeShot = shot;
      _playbackController.duration = _durationForShot(shot, _speed);
      _playbackController.value = 0.0;
      if (_isPlaying) _playbackController.repeat();
    });
  }

  void _togglePlay() {
    CinemaHaptics.tick();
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
    CinemaHaptics.tick();
    final double next = _speed < 1.0 ? 1.0 : 0.5;
    final double pos = _playbackController.value;
    setState(() {
      _speed = next;
      _playbackController.duration = _durationForShot(_activeShot, next);
      _playbackController.value = pos;
      if (_isPlaying) _playbackController.repeat();
    });
  }

  void _seekToCue(TimedSubjectCue cue) {
    CinemaHaptics.tick();
    final double frac = _activeShot.durationSeconds > 0
        ? (cue.timestampSeconds / _activeShot.durationSeconds).clamp(0.0, 1.0)
        : 0.0;
    _playbackController.value = frac;
  }

  void _openCamera() {
    CinemaHaptics.actionCue();
    final String query = _template != null ? '?templateId=${_template.id}' : '';
    context.push('/camera/video/${_activeShot.id}$query');
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final Set<String> completed = ref.watch(completedShotsProvider);
    final String coverAsset =
        _template?.coverAsset ?? CinemaLibrary.coverAssetForShot(_activeShot);
    final double stageHeight =
        (MediaQuery.sizeOf(context).height * 0.50).clamp(280.0, 440.0);

    final String heroTitle = _template?.title ?? _activeShot.title;
    final Widget titleWidget = Text(
      heroTitle,
      style: CinemaTypography.screenTitle.copyWith(fontSize: 22),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return Scaffold(
      backgroundColor: CinemaColors.oledBlack,
      body: Column(
        children: [
          // Top Full-Bleed Visual Stage (Real Footage Preview OR Interactive 3D Character Studio)
          SizedBox(
            height: stageHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: CinemaMotion.expoOut,
                  child: _stageMode == _StageMode.stage3d
                      ? Character3DStage(
                          key: ValueKey<String>('3d-${_activeShot.id}'),
                          shot: _activeShot,
                          playbackAnimation: _playbackController,
                          preset: _viewPreset,
                        )
                      : Stack(
                          key: ValueKey<String>('prev-${_activeShot.id}'),
                          fit: StackFit.expand,
                          children: [
                            RealVideoPreview(
                              key: ValueKey<String>('vid-${_activeShot.id}'),
                              videoUrl: _activeShot.previewVideoUrl,
                              posterUrl: _activeShot.thumbnailUrl,
                              posterAsset: coverAsset,
                              movementType: _activeShot.movementType,
                              isPlaying: _isPlaying,
                              playbackSpeed: _speed,
                              externalAnimation: _playbackController,
                              showLiveBadge: true,
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    Color(0x66060608),
                                    Color(0x00000000),
                                    Color(0xAA060608),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                ),

                // Top floating glass controls
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                      child: Row(
                        children: [
                          _GlassIconButton(
                            icon: LucideIcons.chevronLeft,
                            label: 'Back',
                            onTap: _back,
                          ),
                          const Spacer(),
                          _StageModeToggle(
                            mode: _stageMode,
                            onChanged: (m) {
                              CinemaHaptics.tick();
                              setState(() => _stageMode = m);
                            },
                          ),
                          const Spacer(),
                          _GlassIconButton(
                            icon: LucideIcons.userRound,
                            label: 'Show Friend',
                            onTap: () =>
                                showTalentCueCard(context, shot: _activeShot),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom floating transport & drag hint
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Row(
                    children: [
                      _GlassChip(
                        icon: _isPlaying ? LucideIcons.pause : LucideIcons.play,
                        label: '',
                        onTap: _togglePlay,
                      ),
                      const SizedBox(width: 6),
                      _GlassChip(
                        label: _speed < 1.0 ? '0.5x' : '1x',
                        highlight: _speed < 1.0,
                        onTap: _toggleSpeed,
                      ),
                      const SizedBox(width: 8),
                      if (_stageMode == _StageMode.stage3d)
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xAA060608),
                                  borderRadius: CinemaSpacing.radiusPill,
                                  border: Border.all(
                                    color: CinemaColors.glassBorder,
                                    width: 0.75,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: Stage3DViewPreset.values.map((p) {
                                    final bool selected = _viewPreset == p;
                                    return GestureDetector(
                                      onTap: () {
                                        CinemaHaptics.tick();
                                        setState(() => _viewPreset = p);
                                      },
                                      child: AnimatedContainer(
                                        duration: CinemaMotion.fast,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? CinemaColors.cinemaAmber
                                              : const Color(0x00000000),
                                          borderRadius: CinemaSpacing.radiusPill,
                                        ),
                                        child: Text(
                                          p.label,
                                          style: CinemaTypography.bodyPrimary
                                              .copyWith(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? CinemaColors.oledBlack
                                                : CinemaColors.crispOffWhite,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(growable: false),
                                ),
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

          // Clean, Low-Text Visual Direction Sheet
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: [
                // Title + concise shot pills
                if (widget.heroTag != null && widget.heroTag!.isNotEmpty)
                  Hero(
                    tag: widget.heroTag!,
                    child: Material(
                      type: MaterialType.transparency,
                      child: titleWidget,
                    ),
                  )
                else
                  titleWidget,
                const SizedBox(height: 4),
                Text(
                  _template != null
                      ? _activeShot.title
                      : _activeShot.movementType.displayName,
                  style: CinemaTypography.bodySecondary.copyWith(
                    color: CinemaColors.cinemaAmber,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 12),

                // Quick spec pill row
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QuietPill(
                      icon: LucideIcons.move,
                      label: _activeShot.movementType.displayName,
                    ),
                    _QuietPill(
                      icon: LucideIcons.clock,
                      label: _activeShot.formattedDuration,
                    ),
                    _QuietPill(
                      icon: LucideIcons.aperture,
                      label: _activeShot.focalHint.label,
                    ),
                    _QuietPill(
                      icon: LucideIcons.ratio,
                      label: _activeShot.aspectRatio.label,
                    ),
                  ],
                ),

                // Visual thumbnail shot strip (for multi-shot sequences)
                if (_template != null) ...[
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _template.shots.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final ShotSpec shot = _template.shots[index];
                        final bool isActive = shot.id == _activeShot.id;
                        final bool isDone = completed.contains(shot.id);
                        return GestureDetector(
                          onTap: () => _selectShot(shot),
                          child: AnimatedContainer(
                            duration: CinemaMotion.fast,
                            curve: CinemaMotion.expoOut,
                            width: 112,
                            decoration: BoxDecoration(
                              borderRadius: CinemaSpacing.radius14,
                              border: Border.all(
                                color: isActive
                                    ? CinemaColors.cinemaAmber
                                    : CinemaColors.glassBorder,
                                width: isActive ? 2.0 : 0.75,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                (shot.thumbnailUrl != null &&
                                        !WidgetsBinding.instance.runtimeType
                                            .toString()
                                            .contains('Test'))
                                    ? Image.network(
                                        shot.thumbnailUrl!,
                                        fit: BoxFit.cover,
                                        headers: const <String, String>{
                                          'User-Agent': 'Mozilla/5.0',
                                        },
                                        errorBuilder: (_, _, _) => Image.asset(
                                          _template.coverAsset,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              const ColoredBox(
                                            color: CinemaColors.surfaceElevated,
                                          ),
                                        ),
                                      )
                                    : Image.asset(
                                        _template.coverAsset,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) =>
                                            const ColoredBox(
                                          color: CinemaColors.surfaceElevated,
                                        ),
                                      ),
                                ColoredBox(
                                  color: CinemaColors.oledBlack.withValues(
                                    alpha: isActive ? 0.36 : 0.58,
                                  ),
                                ),
                                const Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Icon(
                                    LucideIcons.play,
                                    size: 11,
                                    color: CinemaColors.crispOffWhite,
                                  ),
                                ),
                                Positioned(
                                  left: 8,
                                  right: 8,
                                  bottom: 7,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'Shot ${index + 1}',
                                            style: CinemaTypography.bodyPrimary
                                                .copyWith(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: isActive
                                                  ? CinemaColors.cinemaAmber
                                                  : CinemaColors.crispOffWhite,
                                            ),
                                          ),
                                          const Spacer(),
                                          if (isDone)
                                            const Icon(
                                              LucideIcons.check,
                                              size: 12,
                                              color: CinemaColors.cinemaAmber,
                                            ),
                                        ],
                                      ),
                                      Text(
                                        shot.formattedDuration,
                                        style: CinemaTypography.bodySecondary
                                            .copyWith(
                                          fontSize: 10,
                                          color: CinemaColors.crispOffWhite
                                              .withValues(alpha: 0.75),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                // Ultra-concise Camera Move card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: CinemaColors.matteCharcoal,
                    borderRadius: CinemaSpacing.radius18,
                    border: Border.all(
                      color: CinemaColors.glassBorder,
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: CinemaColors.cinemaAmberSubtle,
                          borderRadius: CinemaSpacing.radius14,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          LucideIcons.video,
                          size: 16,
                          color: CinemaColors.cinemaAmber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Camera move',
                              style: CinemaTypography.bodyPrimary.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _activeShot.operatorGuide.movementPath,
                              style: CinemaTypography.bodySecondary.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Tappable Subject Cue beats
                Row(
                  children: [
                    Text(
                      'Subject cues',
                      style: CinemaTypography.bodyPrimary.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () =>
                          showTalentCueCard(context, shot: _activeShot),
                      child: Text(
                        'Show friend',
                        style: CinemaTypography.bodyPrimary.copyWith(
                          color: CinemaColors.cinemaAmber,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: _playbackController,
                  builder: (context, _) {
                    final double elapsed =
                        _playbackController.value * _activeShot.durationSeconds;
                    final cues = _activeShot.subjectGuide.timedCues;
                    int activeIdx = 0;
                    for (int i = 0; i < cues.length; i++) {
                      if (elapsed >= cues[i].timestampSeconds - 0.08) {
                        activeIdx = i;
                      }
                    }

                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (int i = 0; i < cues.length; i++)
                          GestureDetector(
                            onTap: () => _seekToCue(cues[i]),
                            child: AnimatedContainer(
                              duration: CinemaMotion.fast,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: i == activeIdx
                                    ? CinemaColors.cinemaAmberSubtle
                                    : CinemaColors.matteCharcoal,
                                borderRadius: CinemaSpacing.radius14,
                                border: Border.all(
                                  color: i == activeIdx
                                      ? CinemaColors.cinemaAmber
                                      : CinemaColors.glassBorder,
                                  width: i == activeIdx ? 1.1 : 0.75,
                                ),
                              ),
                              child: Text(
                                '${cues[i].formattedTimestamp} · ${cues[i].action}',
                                style: CinemaTypography.bodySecondary.copyWith(
                                  fontSize: 12,
                                  color: i == activeIdx
                                      ? CinemaColors.crispOffWhite
                                      : CinemaColors.mutedTitanium,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Pinned sleek Open Camera pill CTA
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: CinemaTactilePressable(
                onTap: _openCamera,
                haptic: CinemaHaptics.actionCue,
                child: Container(
                  height: 54,
                  decoration: const BoxDecoration(
                    color: CinemaColors.crispOffWhite,
                    borderRadius: CinemaSpacing.radiusPill,
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.video,
                        size: 18,
                        color: CinemaColors.oledBlack,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'Open Camera',
                        style: CinemaTypography.bodyPrimary.copyWith(
                          color: CinemaColors.oledBlack,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageModeToggle extends StatelessWidget {
  const _StageModeToggle({
    required this.mode,
    required this.onChanged,
  });

  final _StageMode mode;
  final ValueChanged<_StageMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: CinemaSpacing.radiusPill,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0x990C0C10),
            borderRadius: CinemaSpacing.radiusPill,
            border: Border.all(color: CinemaColors.glassBorder, width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModePill(
                label: 'Preview',
                active: mode == _StageMode.preview,
                onTap: () => onChanged(_StageMode.preview),
              ),
              _ModePill(
                label: '3D Stage',
                active: mode == _StageMode.stage3d,
                onTap: () => onChanged(_StageMode.stage3d),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: CinemaMotion.fast,
        curve: CinemaMotion.expoOut,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: active ? CinemaColors.crispOffWhite : const Color(0x00000000),
          borderRadius: CinemaSpacing.radiusPill,
        ),
        child: Text(
          label,
          style: CinemaTypography.bodyPrimary.copyWith(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active
                ? CinemaColors.oledBlack
                : CinemaColors.crispOffWhite,
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CinemaTactilePressable(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: label,
        child: ClipRRect(
          borderRadius: CinemaSpacing.radiusPill,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0x990C0C10),
                shape: BoxShape.circle,
                border: Border.all(
                  color: CinemaColors.glassBorder,
                  width: 0.8,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 18,
                color: CinemaColors.crispOffWhite,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  const _GlassChip({
    this.icon,
    required this.label,
    this.highlight = false,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool iconOnly = label.isEmpty && icon != null;
    return CinemaTactilePressable(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: label.isNotEmpty
            ? label
            : (icon == LucideIcons.pause ? 'Pause' : 'Play'),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: iconOnly ? 10 : 12,
            vertical: iconOnly ? 8 : 7,
          ),
          decoration: BoxDecoration(
            color: highlight
                ? CinemaColors.cinemaAmber
                : const Color(0x990C0C10),
            borderRadius: CinemaSpacing.radiusPill,
            border: Border.all(
              color: highlight
                  ? CinemaColors.cinemaAmber
                  : CinemaColors.glassBorder,
              width: 0.75,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 13,
                  color: highlight
                      ? CinemaColors.oledBlack
                      : CinemaColors.crispOffWhite,
                ),
                if (label.isNotEmpty) const SizedBox(width: 5),
              ],
              if (label.isNotEmpty)
                Text(
                  label,
                  style: CinemaTypography.bodyPrimary.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: highlight
                        ? CinemaColors.oledBlack
                        : CinemaColors.crispOffWhite,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuietPill extends StatelessWidget {
  const _QuietPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CinemaColors.surfaceElevated,
        borderRadius: CinemaSpacing.radiusPill,
        border: Border.all(color: CinemaColors.glassBorder, width: 0.75),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: CinemaColors.mutedTitanium),
          const SizedBox(width: 5),
          Text(
            label,
            style: CinemaTypography.bodySecondary.copyWith(
              fontSize: 11.5,
              color: CinemaColors.crispOffWhite,
            ),
          ),
        ],
      ),
    );
  }
}
