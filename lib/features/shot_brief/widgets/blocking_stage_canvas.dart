import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';

/// Viewing plane for the interactive 2D blocking blueprint.
enum BlockingViewMode { top, side }

/// Interactive dark-blueprint 2D **Top-Down & Side-Profile** animated blocking
/// visualizer with synced monospace timecode scrubber, play/pause, and `0.5x`/`1x`
/// speed toggle.
///
/// Performance guarantee: all high-frequency drawing is driven strictly by
/// `Listenable.merge([playbackController, _viewBlendController])` passed directly
/// to `CustomPainter(repaint:)` inside a [RepaintBoundary]. Zero `setState` calls
/// occur on animation ticks.
class BlockingStageCanvas extends StatefulWidget {
  const BlockingStageCanvas({
    super.key,
    required this.shot,
    required this.playbackController,
    required this.viewMode,
    required this.isPlaying,
    required this.speedMultiplier,
    required this.onViewModeChanged,
    required this.onTogglePlay,
    required this.onToggleSpeed,
    required this.onScrubStart,
    required this.onScrubUpdate,
    required this.onScrubEnd,
  });

  final ShotSpec shot;
  final AnimationController playbackController;
  final BlockingViewMode viewMode;
  final bool isPlaying;
  final double speedMultiplier;
  final ValueChanged<BlockingViewMode> onViewModeChanged;
  final VoidCallback onTogglePlay;
  final VoidCallback onToggleSpeed;
  final VoidCallback onScrubStart;
  final ValueChanged<double> onScrubUpdate;
  final VoidCallback onScrubEnd;

  @override
  State<BlockingStageCanvas> createState() => _BlockingStageCanvasState();
}

class _BlockingStageCanvasState extends State<BlockingStageCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _viewBlendController;
  late final Listenable _repaintListenable;
  int _lastHapticStep = -1;

  @override
  void initState() {
    super.initState();
    _viewBlendController = AnimationController(
      vsync: this,
      duration: CinemaMotion.normal,
      value: widget.viewMode == BlockingViewMode.side ? 1.0 : 0.0,
    );
    _repaintListenable = Listenable.merge(<Listenable>[
      widget.playbackController,
      _viewBlendController,
    ]);
  }

  @override
  void didUpdateWidget(covariant BlockingStageCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewMode != widget.viewMode) {
      final double target =
          widget.viewMode == BlockingViewMode.side ? 1.0 : 0.0;
      _viewBlendController.animateTo(
        target,
        duration: CinemaMotion.normal,
        curve: CinemaMotion.expoOut,
      );
    }
  }

  @override
  void dispose() {
    _viewBlendController.dispose();
    super.dispose();
  }

  void _handleScrubAt(double localX, double trackWidth) {
    if (trackWidth <= 0) return;
    final double ratio = (localX / trackWidth).clamp(0.0, 1.0);
    final double seconds = ratio * widget.shot.durationSeconds;
    final int halfSecondStep = (seconds * 2).floor();
    if (halfSecondStep != _lastHapticStep) {
      _lastHapticStep = halfSecondStep;
      CinemaHaptics.tick();
    }
    widget.onScrubUpdate(ratio);
  }

  static String _formatTimecode(double seconds) {
    final double clamped = seconds.clamp(0.0, 599.9);
    final int whole = clamped.floor();
    final int tenths = ((clamped - whole) * 10).round().clamp(0, 9);
    final String mm = (whole ~/ 60).toString().padLeft(2, '0');
    final String ss = (whole % 60).toString().padLeft(2, '0');
    return '$mm:$ss.$tenths';
  }

  @override
  Widget build(BuildContext context) {
    final ShotBlockingKinematics kinematics = widget.shot.customKinematics ??
        CinemaLibrary.movementByType(widget.shot.movementType).defaultKinematics;

    final List<double> cueFractions = widget.shot.durationSeconds > 0
        ? widget.shot.subjectGuide.timedCues
            .map((c) => (c.timestampSeconds / widget.shot.durationSeconds).clamp(0.0, 1.0))
            .toList(growable: false)
        : const <double>[];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0D),
        borderRadius: CinemaSpacing.radius6,
        border: Border.all(
          color: CinemaColors.hairlineBorder,
          width: CinemaSpacing.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Interactive blueprint stage
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: BlockingStagePainter(
                      kinematics: kinematics,
                      cueFractions: cueFractions,
                      playbackController: widget.playbackController,
                      viewBlendController: _viewBlendController,
                      repaintListenable: _repaintListenable,
                    ),
                  ),
                ),

                // Top overlay telemetry + [ TOP VIEW | SIDE VIEW ] toggle
                Positioned(
                  top: 8,
                  left: 10,
                  right: 10,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.viewMode == BlockingViewMode.top
                                  ? kinematics.topFloorLabel
                                  : kinematics.sideElevationLabel,
                              style: CinemaTypography.monoCode.copyWith(
                                color: CinemaColors.cinemaAmber,
                                letterSpacing: 1.0,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${widget.shot.movementType.code} · ${widget.shot.cameraAngle.toUpperCase()}',
                              style: CinemaTypography.monoCode.copyWith(
                                color: CinemaColors.mutedTitanium,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _ViewModeSwitch(
                        selected: widget.viewMode,
                        onChanged: widget.onViewModeChanged,
                      ),
                    ],
                  ),
                ),

                // Bottom-left compact legend
                Positioned(
                  bottom: 6,
                  left: 10,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        color: CinemaColors.cinemaAmber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'CAM',
                        style: CinemaTypography.monoCode.copyWith(fontSize: 9),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: CinemaColors.crispOffWhite,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'SUBJ',
                        style: CinemaTypography.monoCode.copyWith(fontSize: 9),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 6,
                  right: 10,
                  child: Text(
                    'FOV ${kinematics.fovDegrees.round()}°',
                    style: CinemaTypography.monoCode.copyWith(fontSize: 9),
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Container(
            height: CinemaSpacing.hairline,
            color: CinemaColors.hairlineBorder,
          ),

          // Transport & interactive timecode scrubber bar
          Container(
            height: 38,
            color: CinemaColors.matteCharcoal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                CinemaTactilePressable(
                  onTap: widget.onTogglePlay,
                  haptic: CinemaHaptics.tick,
                  child: Container(
                    width: 28,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: CinemaColors.subtleGraphite,
                      borderRadius: CinemaSpacing.radius4,
                      border: Border.all(
                        color: widget.isPlaying
                            ? CinemaColors.cinemaAmber
                            : CinemaColors.strongBorder,
                        width: CinemaSpacing.hairline,
                      ),
                    ),
                    child: Semantics(
                      label: widget.isPlaying ? 'Pause' : 'Play',
                      child: SizedBox(
                        width: 10,
                        height: 10,
                        child: CustomPaint(
                          painter: _PlayPauseGlyphPainter(
                            isPlaying: widget.isPlaying,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Precision interactive scrubber track
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double width = constraints.maxWidth;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) {
                          _lastHapticStep = -1;
                          widget.onScrubStart();
                          _handleScrubAt(details.localPosition.dx, width);
                          widget.onScrubEnd();
                        },
                        onHorizontalDragStart: (details) {
                          _lastHapticStep = -1;
                          widget.onScrubStart();
                          _handleScrubAt(details.localPosition.dx, width);
                        },
                        onHorizontalDragUpdate: (details) {
                          _handleScrubAt(details.localPosition.dx, width);
                        },
                        onHorizontalDragEnd: (_) => widget.onScrubEnd(),
                        child: SizedBox(
                          height: 34,
                          child: AnimatedBuilder(
                            animation: widget.playbackController,
                            builder: (context, _) {
                              final double t =
                                  widget.playbackController.value.clamp(0.0, 1.0);
                              return CustomPaint(
                                painter: _ScrubberRailPainter(
                                  progress: t,
                                  cueFractions: cueFractions,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),

                // Leaf monospace timecode readout
                AnimatedBuilder(
                  animation: widget.playbackController,
                  builder: (context, _) {
                    final double elapsed =
                        widget.playbackController.value * widget.shot.durationSeconds;
                    return Text(
                      '${_formatTimecode(elapsed)} / ${widget.shot.formattedTimecodeTotal}',
                      style: CinemaTypography.monoCode.copyWith(
                        fontSize: 10,
                        color: CinemaColors.crispOffWhite,
                        letterSpacing: 0.3,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),

                // Speed toggle (0.5x / 1x)
                CinemaTactilePressable(
                  onTap: widget.onToggleSpeed,
                  haptic: CinemaHaptics.tick,
                  child: Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: widget.speedMultiplier < 1.0
                          ? CinemaColors.cinemaAmberSubtle
                          : CinemaColors.subtleGraphite,
                      borderRadius: CinemaSpacing.radius4,
                      border: Border.all(
                        color: widget.speedMultiplier < 1.0
                            ? CinemaColors.cinemaAmber
                            : CinemaColors.hairlineBorder,
                        width: CinemaSpacing.hairline,
                      ),
                    ),
                    child: Text(
                      widget.speedMultiplier < 1.0 ? '0.5x' : '1x',
                      style: CinemaTypography.monoCode.copyWith(
                        color: widget.speedMultiplier < 1.0
                            ? CinemaColors.cinemaAmber
                            : CinemaColors.crispOffWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewModeSwitch extends StatelessWidget {
  const _ViewModeSwitch({
    required this.selected,
    required this.onChanged,
  });

  final BlockingViewMode selected;
  final ValueChanged<BlockingViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: CinemaColors.oledBlack.withValues(alpha: 0.85),
        borderRadius: CinemaSpacing.radius4,
        border: Border.all(
          color: CinemaColors.hairlineBorder,
          width: CinemaSpacing.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ViewKey(
            label: 'TOP VIEW',
            isSelected: selected == BlockingViewMode.top,
            onTap: () {
              if (selected != BlockingViewMode.top) {
                CinemaHaptics.latch();
                onChanged(BlockingViewMode.top);
              }
            },
          ),
          _ViewKey(
            label: 'SIDE VIEW',
            isSelected: selected == BlockingViewMode.side,
            onTap: () {
              if (selected != BlockingViewMode.side) {
                CinemaHaptics.latch();
                onChanged(BlockingViewMode.side);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ViewKey extends StatelessWidget {
  const _ViewKey({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: CinemaMotion.fast,
        curve: CinemaMotion.expoOut,
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? CinemaColors.subtleGraphite
              : const Color(0x00000000),
          borderRadius: CinemaSpacing.radius2,
          border: Border.all(
            color: isSelected
                ? CinemaColors.cinemaAmber
                : const Color(0x00000000),
            width: CinemaSpacing.hairline,
          ),
        ),
        child: Text(
          label,
          style: CinemaTypography.monoCode.copyWith(
            fontSize: 9,
            color: isSelected
                ? CinemaColors.crispOffWhite
                : CinemaColors.mutedTitanium,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Pure `CustomPainter` morphing smoothly between 2D Top-Down floor plan and
/// Side-Profile Z-elevation blocking views.
class BlockingStagePainter extends CustomPainter {
  BlockingStagePainter({
    required this.kinematics,
    required this.cueFractions,
    required this.playbackController,
    required this.viewBlendController,
    required Listenable repaintListenable,
  }) : super(repaint: repaintListenable);

  final ShotBlockingKinematics kinematics;
  final List<double> cueFractions;
  final Animation<double> playbackController;
  final Animation<double> viewBlendController;

  static const int _samples = 44;

  Offset _topToCanvas(BlueprintPoint p, Rect stage) {
    return Offset(
      stage.left + p.x * stage.width,
      stage.top + p.y * stage.height,
    );
  }

  /// Side view inverts Y so `y = 0` sits on the floor plane and `y = 1` at ceiling.
  Offset _sideToCanvas(BlueprintPoint p, Rect stage) {
    return Offset(
      stage.left + p.x * stage.width,
      stage.bottom - p.y * stage.height,
    );
  }

  Offset _lerpPath(
    CubicBezier2D topPath,
    CubicBezier2D sidePath,
    double t,
    Rect stage,
    double blend,
  ) {
    final Offset a = _topToCanvas(topPath.evaluate(t), stage);
    final Offset b = _sideToCanvas(sidePath.evaluate(t), stage);
    return Offset.lerp(a, b, blend)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double t = playbackController.value.clamp(0.0, 1.0);
    final double blend =
        Curves.easeOutExpo.transform(viewBlendController.value.clamp(0.0, 1.0));

    final Rect stage = Rect.fromLTWH(
      26.0,
      36.0,
      math.max(1.0, size.width - 52.0),
      math.max(1.0, size.height - 54.0),
    );

    _drawGridAndReticles(canvas, size, stage, blend);
    if (blend > 0.02) {
      _drawSideFloorAndTicks(canvas, stage, blend);
    }
    _drawCameraPath(canvas, stage, t, blend);
    _drawSubject(canvas, stage, t, blend);
    _drawCameraAndFrustum(canvas, stage, t, blend);
  }

  void _drawGridAndReticles(
    Canvas canvas,
    Size size,
    Rect stage,
    double blend,
  ) {
    final Paint gridPaint = Paint()
      ..color = CinemaColors.blueprintGrid
      ..strokeWidth = 0.65;

    for (int i = 1; i < 8; i++) {
      final double x = size.width * (i / 8);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (int j = 1; j < 6; j++) {
      final double y = size.height * (j / 6);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Top-view center axis fades out in Side view.
    if (blend < 0.98) {
      final Paint axisPaint = Paint()
        ..color = CinemaColors.blueprintAxis.withValues(alpha: 1.0 - blend)
        ..strokeWidth = 0.85;
      canvas.drawLine(
        Offset(stage.center.dx, stage.top),
        Offset(stage.center.dx, stage.bottom),
        axisPaint,
      );
      canvas.drawLine(
        Offset(stage.left, stage.center.dy),
        Offset(stage.right, stage.center.dy),
        axisPaint,
      );
    }

    // Corner registration crosshairs.
    final Paint reticlePaint = Paint()
      ..color = CinemaColors.dimTitanium.withValues(alpha: 0.75)
      ..strokeWidth = 0.9;
    const double arm = 4.0;
    for (final Offset c in <Offset>[
      const Offset(8, 8),
      Offset(size.width - 8, 8),
      Offset(8, size.height - 8),
      Offset(size.width - 8, size.height - 8),
    ]) {
      canvas.drawLine(Offset(c.dx - arm, c.dy), Offset(c.dx + arm, c.dy), reticlePaint);
      canvas.drawLine(Offset(c.dx, c.dy - arm), Offset(c.dx, c.dy + arm), reticlePaint);
    }
  }

  void _drawSideFloorAndTicks(Canvas canvas, Rect stage, double blend) {
    final double floorY = stage.bottom - 0.08 * stage.height;
    final Paint floorPaint = Paint()
      ..color = CinemaColors.strongBorder.withValues(alpha: blend)
      ..strokeWidth = 1.25;

    canvas.drawLine(
      Offset(stage.left - 10, floorY),
      Offset(stage.right + 10, floorY),
      floorPaint,
    );

    // Subtle ground hatch ticks below the floor baseline.
    final Paint hatchPaint = Paint()
      ..color = CinemaColors.blueprintAxis.withValues(alpha: blend)
      ..strokeWidth = 0.8;
    for (double x = stage.left - 6; x < stage.right + 10; x += 12) {
      canvas.drawLine(Offset(x, floorY), Offset(x - 6, floorY + 7), hatchPaint);
    }

    // Left vertical elevation ruler ticks.
    for (int i = 0; i <= 4; i++) {
      final double normY = 0.08 + i * 0.20;
      final double y = stage.bottom - normY * stage.height;
      canvas.drawLine(
        Offset(stage.left - 14, y),
        Offset(stage.left - 8, y),
        hatchPaint,
      );
    }
  }

  void _drawCameraPath(Canvas canvas, Rect stage, double t, double blend) {
    // Dashed ghost trajectory.
    final Paint ghostPaint = Paint()
      ..color = CinemaColors.strongBorder
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < _samples; i++) {
      if (i.isOdd) continue;
      final Offset a = _lerpPath(
        kinematics.cameraTopPath,
        kinematics.cameraSidePath,
        i / _samples,
        stage,
        blend,
      );
      final Offset b = _lerpPath(
        kinematics.cameraTopPath,
        kinematics.cameraSidePath,
        (i + 1) / _samples,
        stage,
        blend,
      );
      canvas.drawLine(a, b, ghostPaint);
    }

    // Active Cinema Amber trace from 0.0 -> t.
    if (t > 0.005) {
      final Path trace = Path();
      final int steps = math.max(2, (_samples * t).ceil());
      for (int i = 0; i <= steps; i++) {
        final double u = (i / steps) * t;
        final Offset pt = _lerpPath(
          kinematics.cameraTopPath,
          kinematics.cameraSidePath,
          u,
          stage,
          blend,
        );
        if (i == 0) {
          trace.moveTo(pt.dx, pt.dy);
        } else {
          trace.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        trace,
        Paint()
          ..color = CinemaColors.cinemaAmber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.85
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Cue beat dots plotted directly along the trajectory.
    for (final double cf in cueFractions) {
      final Offset cuePt = _lerpPath(
        kinematics.cameraTopPath,
        kinematics.cameraSidePath,
        cf,
        stage,
        blend,
      );
      final bool reached = t >= cf - 0.01;
      canvas.drawCircle(
        cuePt,
        2.5,
        Paint()
          ..color = reached
              ? CinemaColors.cinemaAmber
              : CinemaColors.dimTitanium,
      );
    }

    // Start anchor square (A) and end target ring (B).
    final Offset startPt = _lerpPath(
      kinematics.cameraTopPath,
      kinematics.cameraSidePath,
      0.0,
      stage,
      blend,
    );
    final Offset endPt = _lerpPath(
      kinematics.cameraTopPath,
      kinematics.cameraSidePath,
      1.0,
      stage,
      blend,
    );
    canvas.drawRect(
      Rect.fromCenter(center: startPt, width: 6.5, height: 6.5),
      Paint()..color = CinemaColors.cinemaAmber.withValues(alpha: 0.8),
    );
    canvas.drawCircle(
      endPt,
      4.5,
      Paint()
        ..color = CinemaColors.strongBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawSubject(Canvas canvas, Rect stage, double t, double blend) {
    final Offset subjectAnchor = _lerpPath(
      kinematics.subjectTopPath,
      kinematics.subjectSidePath,
      t,
      stage,
      blend,
    );

    // Top-plan subject: shoulders + head + translucent gaze cone.
    if (blend < 0.98) {
      final double alpha = 1.0 - blend;
      final Offset topPos =
          _topToCanvas(kinematics.subjectTopPath.evaluate(t), stage);
      final Offset gazePos =
          _topToCanvas(kinematics.subjectGazeTopPath.evaluate(t), stage);
      final double gazeAngle =
          math.atan2(gazePos.dy - topPos.dy, gazePos.dx - topPos.dx);
      final double gazeLen = math.min(stage.width, stage.height) * 0.34;

      canvas.drawArc(
        Rect.fromCircle(center: subjectAnchor, radius: gazeLen),
        gazeAngle - 0.36,
        0.72,
        true,
        Paint()
          ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.12 * alpha),
      );
      canvas.drawLine(
        subjectAnchor,
        Offset(
          subjectAnchor.dx + math.cos(gazeAngle) * gazeLen,
          subjectAnchor.dy + math.sin(gazeAngle) * gazeLen,
        ),
        Paint()
          ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.38 * alpha)
          ..strokeWidth = 0.85,
      );

      // Shoulders capsule rotated perpendicular to gaze direction.
      canvas.save();
      canvas.translate(subjectAnchor.dx, subjectAnchor.dy);
      canvas.rotate(gazeAngle + math.pi * 0.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 22, height: 8.5),
          const Radius.circular(4.2),
        ),
        Paint()
          ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.24 * alpha),
      );
      canvas.restore();

      canvas.drawCircle(
        subjectAnchor,
        5.0,
        Paint()..color = CinemaColors.crispOffWhite.withValues(alpha: alpha),
      );
    }

    // Side-profile subject: standing silhouette (or tabletop pedestal for nadir shots).
    if (blend > 0.02) {
      final double alpha = blend;
      final double floorY = stage.bottom - 0.08 * stage.height;
      final double bodyH =
          (kinematics.subjectHeightNormalized * stage.height).clamp(14.0, stage.height * 0.72);
      final double topY = floorY - bodyH;
      final bool isTabletop = kinematics.subjectHeightNormalized <= 0.20;

      if (isTabletop) {
        final double tableY = _sideToCanvas(
          kinematics.subjectSidePath.evaluate(t),
          stage,
        ).dy;
        canvas.drawLine(
          Offset(subjectAnchor.dx - 28, tableY),
          Offset(subjectAnchor.dx + 28, tableY),
          Paint()
            ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.85 * alpha)
            ..strokeWidth = 2.0,
        );
        canvas.drawLine(
          Offset(subjectAnchor.dx - 18, tableY),
          Offset(subjectAnchor.dx - 18, floorY),
          Paint()
            ..color = CinemaColors.mutedTitanium.withValues(alpha: 0.7 * alpha)
            ..strokeWidth = 1.2,
        );
        canvas.drawLine(
          Offset(subjectAnchor.dx + 18, tableY),
          Offset(subjectAnchor.dx + 18, floorY),
          Paint()
            ..color = CinemaColors.mutedTitanium.withValues(alpha: 0.7 * alpha)
            ..strokeWidth = 1.2,
        );
      } else {
        final double headR = (bodyH * 0.11).clamp(4.0, 6.5);
        final Offset headCenter = Offset(subjectAnchor.dx, topY + headR);
        // Torso
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              subjectAnchor.dx - 5.5,
              topY + headR * 2.1,
              subjectAnchor.dx + 5.5,
              floorY,
            ),
            const Radius.circular(3.5),
          ),
          Paint()
            ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.24 * alpha),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              subjectAnchor.dx - 5.5,
              topY + headR * 2.1,
              subjectAnchor.dx + 5.5,
              floorY,
            ),
            const Radius.circular(3.5),
          ),
          Paint()
            ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.85 * alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
        // Head
        canvas.drawCircle(
          headCenter,
          headR,
          Paint()..color = CinemaColors.crispOffWhite.withValues(alpha: alpha),
        );
        // Subtle horizontal eyeline tick
        canvas.drawLine(
          Offset(headCenter.dx - 12, headCenter.dy),
          Offset(headCenter.dx - headR - 2, headCenter.dy),
          Paint()
            ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.4 * alpha)
            ..strokeWidth = 0.8,
        );
      }
    }
  }

  void _drawCameraAndFrustum(
    Canvas canvas,
    Rect stage,
    double t,
    double blend,
  ) {
    final Offset camPt = _lerpPath(
      kinematics.cameraTopPath,
      kinematics.cameraSidePath,
      t,
      stage,
      blend,
    );
    final Offset aimPt = _lerpPath(
      kinematics.aimTopPath,
      kinematics.aimSidePath,
      t,
      stage,
      blend,
    );

    // Side-view vertical plumb line from camera down to floor plane.
    if (blend > 0.02) {
      final double floorY = stage.bottom - 0.08 * stage.height;
      final Paint plumbPaint = Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.4 * blend)
        ..strokeWidth = 0.9;
      for (double y = camPt.dy + 6; y < floorY; y += 6) {
        canvas.drawLine(
          Offset(camPt.dx, y),
          Offset(camPt.dx, math.min(y + 3, floorY)),
          plumbPaint,
        );
      }
    }

    final double aimAngle = math.atan2(aimPt.dy - camPt.dy, aimPt.dx - camPt.dx);
    final double halfFov = (kinematics.fovDegrees * math.pi / 180.0) * 0.5;
    final double rawDist = (aimPt - camPt).distance;
    final double coneLen = math.max(
      40.0,
      math.min(rawDist * 0.96, math.min(stage.width, stage.height) * 0.70),
    );

    final Offset leftRay = Offset(
      camPt.dx + math.cos(aimAngle - halfFov) * coneLen,
      camPt.dy + math.sin(aimAngle - halfFov) * coneLen,
    );
    final Offset rightRay = Offset(
      camPt.dx + math.cos(aimAngle + halfFov) * coneLen,
      camPt.dy + math.sin(aimAngle + halfFov) * coneLen,
    );

    final Path frustum = Path()
      ..moveTo(camPt.dx, camPt.dy)
      ..lineTo(leftRay.dx, leftRay.dy)
      ..lineTo(rightRay.dx, rightRay.dy)
      ..close();

    canvas.drawPath(
      frustum,
      Paint()..color = CinemaColors.cinemaAmberDim.withValues(alpha: 0.22),
    );
    final Paint rayPaint = Paint()
      ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.78)
      ..strokeWidth = 0.95;
    canvas.drawLine(camPt, leftRay, rayPaint);
    canvas.drawLine(camPt, rightRay, rayPaint);

    // Center optical axis line.
    canvas.drawLine(
      camPt,
      Offset(
        camPt.dx + math.cos(aimAngle) * coneLen,
        camPt.dy + math.sin(aimAngle) * coneLen,
      ),
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.30)
        ..strokeWidth = 0.7,
    );

    // Rotated cinema camera body + matte box.
    canvas.save();
    canvas.translate(camPt.dx, camPt.dy);
    canvas.rotate(aimAngle);

    final Rect bodyRect = Rect.fromCenter(
      center: const Offset(-2, 0),
      width: 11.5,
      height: 8.0,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(1.6)),
      Paint()..color = CinemaColors.cinemaAmber,
    );

    final Path matteBox = Path()
      ..moveTo(bodyRect.right, -2.4)
      ..lineTo(bodyRect.right + 4.8, -4.0)
      ..lineTo(bodyRect.right + 4.8, 4.0)
      ..lineTo(bodyRect.right, 2.4)
      ..close();
    canvas.drawPath(matteBox, Paint()..color = CinemaColors.oledBlack);
    canvas.drawPath(
      matteBox,
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BlockingStagePainter oldDelegate) {
    return oldDelegate.kinematics != kinematics ||
        oldDelegate.cueFractions != cueFractions;
  }
}

class _ScrubberRailPainter extends CustomPainter {
  const _ScrubberRailPainter({
    required this.progress,
    required this.cueFractions,
  });

  final double progress;
  final List<double> cueFractions;

  @override
  void paint(Canvas canvas, Size size) {
    final double midY = size.height * 0.5;
    // Track base
    canvas.drawLine(
      Offset(0, midY),
      Offset(size.width, midY),
      Paint()
        ..color = CinemaColors.strongBorder
        ..strokeWidth = 2.0,
    );
    // Active fill
    canvas.drawLine(
      Offset(0, midY),
      Offset(size.width * progress, midY),
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..strokeWidth = 2.2,
    );
    // Cue ticks
    for (final double cf in cueFractions) {
      final double x = size.width * cf;
      canvas.drawLine(
        Offset(x, midY - 5),
        Offset(x, midY + 5),
        Paint()
          ..color = progress >= cf
              ? CinemaColors.cinemaAmber
              : CinemaColors.mutedTitanium
          ..strokeWidth = 1.2,
      );
    }
    // Vertical playhead needle
    final double px = size.width * progress;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(px, midY), width: 3.5, height: 14),
        const Radius.circular(1.0),
      ),
      Paint()..color = CinemaColors.crispOffWhite,
    );
  }

  @override
  bool shouldRepaint(covariant _ScrubberRailPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.cueFractions != cueFractions;
  }
}

class _PlayPauseGlyphPainter extends CustomPainter {
  const _PlayPauseGlyphPainter({required this.isPlaying});

  final bool isPlaying;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = isPlaying ? CinemaColors.cinemaAmber : CinemaColors.crispOffWhite
      ..style = PaintingStyle.fill;

    if (isPlaying) {
      canvas.drawRect(
        Rect.fromLTWH(size.width * 0.14, size.height * 0.1, size.width * 0.26, size.height * 0.8),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(size.width * 0.60, size.height * 0.1, size.width * 0.26, size.height * 0.8),
        paint,
      );
    } else {
      final Path tri = Path()
        ..moveTo(size.width * 0.20, size.height * 0.08)
        ..lineTo(size.width * 0.88, size.height * 0.50)
        ..lineTo(size.width * 0.20, size.height * 0.92)
        ..close();
      canvas.drawPath(tri, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PlayPauseGlyphPainter oldDelegate) {
    return oldDelegate.isPlaying != isPlaying;
  }
}
