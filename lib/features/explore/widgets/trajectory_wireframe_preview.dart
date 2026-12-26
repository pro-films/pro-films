import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';

/// Live-animated (or lightweight static) blueprint wireframe preview of a shot's
/// top-down camera trajectory, FOV frustum cone, subject marker, and gaze sector.
///
/// Performance guarantee: animation runs purely via an [AnimationController] passed
/// directly to `CustomPainter(repaint:)` inside a [RepaintBoundary]. Zero `setState`
/// calls occur on animation ticks.
class TrajectoryWireframePreview extends StatefulWidget {
  const TrajectoryWireframePreview({
    super.key,
    required this.movementType,
    this.shot,
    this.animate = true,
    this.isCompact = false,
    this.staticProgress = 0.68,
    this.duration = const Duration(milliseconds: 4400),
    this.showEdgeLabels = false,
    this.aspectTag,
  });

  final MovementType movementType;
  final ShotSpec? shot;
  final bool animate;
  final bool isCompact;
  final double staticProgress;
  final Duration duration;
  final bool showEdgeLabels;
  final String? aspectTag;

  @override
  State<TrajectoryWireframePreview> createState() =>
      _TrajectoryWireframePreviewState();
}

class _TrajectoryWireframePreviewState extends State<TrajectoryWireframePreview>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: widget.duration,
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(covariant TrajectoryWireframePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: widget.duration,
      )..repeat();
    } else if (!widget.animate && _controller != null) {
      _controller!.dispose();
      _controller = null;
    } else if (_controller != null && oldWidget.duration != widget.duration) {
      _controller!.duration = widget.duration;
      if (_controller!.isAnimating) {
        _controller!.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShotBlockingKinematics kinematics = widget.shot?.customKinematics ??
        CinemaLibrary.movementByType(widget.movementType).defaultKinematics;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF0B0B0E),
          borderRadius: widget.isCompact
              ? CinemaSpacing.radius4
              : CinemaSpacing.radius4,
          border: Border.all(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.hairline,
          ),
        ),
        child: ClipRRect(
          borderRadius: CinemaSpacing.radius4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: TrajectoryWireframePainter(
                  kinematics: kinematics,
                  movementType: widget.movementType,
                  progressListenable: _controller,
                  staticProgress: widget.staticProgress,
                  isCompact: widget.isCompact,
                ),
              ),
              if (widget.showEdgeLabels && !widget.isCompact) ...[
                Positioned(
                  top: 8,
                  left: 10,
                  child: Text(
                    '${widget.movementType.code} · ${widget.movementType.shortTag}',
                    style: CinemaTypography.monoCode.copyWith(
                      color: CinemaColors.mutedTitanium,
                    ),
                  ),
                ),
                if (widget.aspectTag != null)
                  Positioned(
                    top: 8,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: CinemaColors.oledBlack.withValues(alpha: 0.72),
                        borderRadius: CinemaSpacing.radius2,
                        border: Border.all(
                          color: CinemaColors.hairlineBorder,
                          width: CinemaSpacing.hairline,
                        ),
                      ),
                      child: Text(
                        widget.aspectTag!,
                        style: CinemaTypography.monoCode.copyWith(
                          color: CinemaColors.cinemaAmber,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 9,
                  left: 10,
                  child: Text(
                    'TOP PLAN // LIVE VECTOR',
                    style: CinemaTypography.monoCode,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pure `CustomPainter` rendering the dark-blueprint trajectory diagram.
class TrajectoryWireframePainter extends CustomPainter {
  TrajectoryWireframePainter({
    required this.kinematics,
    required this.movementType,
    required this.progressListenable,
    this.staticProgress = 0.68,
    this.isCompact = false,
  }) : super(repaint: progressListenable);

  final ShotBlockingKinematics kinematics;
  final MovementType movementType;
  final Animation<double>? progressListenable;
  final double staticProgress;
  final bool isCompact;

  static const int _curveSamples = 40;

  double _resolveProgress() {
    final Animation<double>? anim = progressListenable;
    if (anim == null) return staticProgress.clamp(0.0, 1.0);
    // Gentle ease dwell at start/end so the loop reads like real camera pacing.
    final raw = anim.value;
    if (raw < 0.08) return 0.0;
    if (raw > 0.90) return 1.0;
    final normalized = (raw - 0.08) / 0.82;
    return Curves.easeInOutCubic.transform(normalized);
  }

  Offset _toCanvas(BlueprintPoint p, Rect stage) {
    return Offset(
      stage.left + p.x * stage.width,
      stage.top + p.y * stage.height,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double t = _resolveProgress();
    final double padX = isCompact ? 6.0 : 24.0;
    final double padY = isCompact ? 6.0 : 22.0;
    final Rect stage = Rect.fromLTWH(
      padX,
      padY,
      math.max(1.0, size.width - padX * 2),
      math.max(1.0, size.height - padY * 2),
    );

    _drawGrid(canvas, size, stage);
    _drawRegistrationReticles(canvas, size);
    _drawCameraPath(canvas, stage, t);
    _drawSubjectAndGaze(canvas, stage, t);
    _drawCameraAndFrustum(canvas, stage, t);

    if (!isCompact && progressListenable != null) {
      _drawProgressRail(canvas, size, t);
    }
  }

  void _drawGrid(Canvas canvas, Size size, Rect stage) {
    final Paint gridPaint = Paint()
      ..color = CinemaColors.blueprintGrid
      ..strokeWidth = isCompact ? 0.5 : 0.65;

    final int cols = isCompact ? 4 : 8;
    final int rows = isCompact ? 3 : 5;

    for (int c = 1; c < cols; c++) {
      final double x = size.width * (c / cols);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (int r = 1; r < rows; r++) {
      final double y = size.height * (r / rows);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (!isCompact) {
      final Paint axisPaint = Paint()
        ..color = CinemaColors.blueprintAxis
        ..strokeWidth = 0.8;
      canvas.drawLine(
        Offset(stage.center.dx, 0),
        Offset(stage.center.dx, size.height),
        axisPaint,
      );
      canvas.drawLine(
        Offset(0, stage.center.dy),
        Offset(size.width, stage.center.dy),
        axisPaint,
      );
    }
  }

  void _drawRegistrationReticles(Canvas canvas, Size size) {
    final Paint reticlePaint = Paint()
      ..color = CinemaColors.dimTitanium.withValues(alpha: isCompact ? 0.55 : 0.85)
      ..strokeWidth = isCompact ? 0.7 : 0.9;

    final double inset = isCompact ? 4.0 : 8.0;
    final double arm = isCompact ? 2.5 : 4.5;

    void drawCross(Offset c) {
      canvas.drawLine(Offset(c.dx - arm, c.dy), Offset(c.dx + arm, c.dy), reticlePaint);
      canvas.drawLine(Offset(c.dx, c.dy - arm), Offset(c.dx, c.dy + arm), reticlePaint);
    }

    drawCross(Offset(inset, inset));
    drawCross(Offset(size.width - inset, inset));
    drawCross(Offset(inset, size.height - inset));
    drawCross(Offset(size.width - inset, size.height - inset));
  }

  void _drawCameraPath(Canvas canvas, Rect stage, double t) {
    final Paint ghostPaint = Paint()
      ..color = CinemaColors.strongBorder.withValues(alpha: isCompact ? 0.75 : 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCompact ? 0.9 : 1.1
      ..strokeCap = StrokeCap.round;

    // 40-segment dashed ghost trajectory.
    for (int i = 0; i < _curveSamples; i++) {
      if (i.isOdd) continue;
      final Offset a = _toCanvas(
        kinematics.cameraTopPath.evaluate(i / _curveSamples),
        stage,
      );
      final Offset b = _toCanvas(
        kinematics.cameraTopPath.evaluate((i + 1) / _curveSamples),
        stage,
      );
      canvas.drawLine(a, b, ghostPaint);
    }

    // Active Cinema Amber trace from t = 0 to current progress.
    if (t > 0.005) {
      final Path activePath = Path();
      final int activeSteps = math.max(2, (_curveSamples * t).ceil());
      for (int i = 0; i <= activeSteps; i++) {
        final double u = (i / activeSteps) * t;
        final Offset pt = _toCanvas(kinematics.cameraTopPath.evaluate(u), stage);
        if (i == 0) {
          activePath.moveTo(pt.dx, pt.dy);
        } else {
          activePath.lineTo(pt.dx, pt.dy);
        }
      }
      final Paint tracePaint = Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCompact ? 1.2 : 1.7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(activePath, tracePaint);
    }

    // Start anchor square (A) and end target ring (B).
    final Offset startPt = _toCanvas(kinematics.cameraTopPath.evaluate(0.0), stage);
    final Offset endPt = _toCanvas(kinematics.cameraTopPath.evaluate(1.0), stage);
    final double sq = isCompact ? 2.2 : 3.2;

    canvas.drawRect(
      Rect.fromCenter(center: startPt, width: sq * 2, height: sq * 2),
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.75)
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      endPt,
      isCompact ? 2.6 : 4.2,
      Paint()
        ..color = CinemaColors.strongBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCompact ? 0.9 : 1.2,
    );
  }

  void _drawSubjectAndGaze(Canvas canvas, Rect stage, double t) {
    final Offset subjectPt = _toCanvas(kinematics.subjectTopPath.evaluate(t), stage);
    final Offset gazePt = _toCanvas(kinematics.subjectGazeTopPath.evaluate(t), stage);
    final double gazeAngle = math.atan2(gazePt.dy - subjectPt.dy, gazePt.dx - subjectPt.dx);
    final double gazeLen = isCompact
        ? math.min(stage.width, stage.height) * 0.24
        : math.min(stage.width, stage.height) * 0.30;
    const double gazeHalfSpread = 0.34;

    // Translucent radial gaze sector.
    final Rect sectorRect = Rect.fromCircle(center: subjectPt, radius: gazeLen);
    final Paint gazeFill = Paint()
      ..color = CinemaColors.crispOffWhite.withValues(alpha: isCompact ? 0.08 : 0.11)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      sectorRect,
      gazeAngle - gazeHalfSpread,
      gazeHalfSpread * 2,
      true,
      gazeFill,
    );

    // Subject center node.
    final double nodeR = isCompact ? 2.8 : 5.0;
    canvas.drawCircle(
      subjectPt,
      nodeR + (isCompact ? 1.5 : 3.5),
      Paint()
        ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.drawCircle(
      subjectPt,
      nodeR,
      Paint()
        ..color = CinemaColors.crispOffWhite
        ..style = PaintingStyle.fill,
    );
  }

  void _drawCameraAndFrustum(Canvas canvas, Rect stage, double t) {
    final Offset camPt = _toCanvas(kinematics.cameraTopPath.evaluate(t), stage);
    final Offset aimPt = _toCanvas(kinematics.aimTopPath.evaluate(t), stage);
    final double aimAngle = math.atan2(aimPt.dy - camPt.dy, aimPt.dx - camPt.dx);

    final double fovRad = kinematics.fovDegrees * math.pi / 180.0;
    final double halfFov = fovRad * 0.5;
    final double rawDist = (aimPt - camPt).distance;
    final double coneLen = isCompact
        ? math.max(14.0, math.min(rawDist * 0.85, 26.0))
        : math.max(36.0, math.min(rawDist * 0.92, math.min(stage.width, stage.height) * 0.62));

    final Offset leftRay = Offset(
      camPt.dx + math.cos(aimAngle - halfFov) * coneLen,
      camPt.dy + math.sin(aimAngle - halfFov) * coneLen,
    );
    final Offset rightRay = Offset(
      camPt.dx + math.cos(aimAngle + halfFov) * coneLen,
      camPt.dy + math.sin(aimAngle + halfFov) * coneLen,
    );

    final Path conePath = Path()
      ..moveTo(camPt.dx, camPt.dy)
      ..lineTo(leftRay.dx, leftRay.dy)
      ..lineTo(rightRay.dx, rightRay.dy)
      ..close();

    canvas.drawPath(
      conePath,
      Paint()
        ..color = CinemaColors.cinemaAmberDim.withValues(alpha: isCompact ? 0.14 : 0.20)
        ..style = PaintingStyle.fill,
    );

    final Paint rayPaint = Paint()
      ..color = CinemaColors.cinemaAmber.withValues(alpha: isCompact ? 0.55 : 0.72)
      ..strokeWidth = isCompact ? 0.65 : 0.9;
    canvas.drawLine(camPt, leftRay, rayPaint);
    canvas.drawLine(camPt, rightRay, rayPaint);

    // Subtle centerline optical axis for full hero diagrams.
    if (!isCompact) {
      final Offset midRay = Offset(
        camPt.dx + math.cos(aimAngle) * coneLen,
        camPt.dy + math.sin(aimAngle) * coneLen,
      );
      canvas.drawLine(
        camPt,
        midRay,
        Paint()
          ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.28)
          ..strokeWidth = 0.7,
      );
    }

    // Vector cinema camera glyph rotated toward aim vector.
    canvas.save();
    canvas.translate(camPt.dx, camPt.dy);
    canvas.rotate(aimAngle);

    final double bodyW = isCompact ? 5.6 : 10.0;
    final double bodyH = isCompact ? 4.0 : 7.0;
    final Rect bodyRect = Rect.fromCenter(
      center: Offset(-bodyW * 0.18, 0),
      width: bodyW,
      height: bodyH,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(isCompact ? 0.8 : 1.5)),
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.fill,
    );

    // Lens matte-box trapezoid nose.
    final Path lensNose = Path()
      ..moveTo(bodyRect.right, -bodyH * 0.26)
      ..lineTo(bodyRect.right + (isCompact ? 2.2 : 4.2), -bodyH * 0.44)
      ..lineTo(bodyRect.right + (isCompact ? 2.2 : 4.2), bodyH * 0.44)
      ..lineTo(bodyRect.right, bodyH * 0.26)
      ..close();
    canvas.drawPath(
      lensNose,
      Paint()
        ..color = CinemaColors.oledBlack
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      lensNose,
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCompact ? 0.8 : 1.1,
    );

    canvas.restore();
  }

  void _drawProgressRail(Canvas canvas, Size size, double t) {
    final double y = size.height - 1.5;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..color = CinemaColors.hairlineBorder
        ..strokeWidth = 2.0,
    );
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width * t, y),
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant TrajectoryWireframePainter oldDelegate) {
    return oldDelegate.movementType != movementType ||
        oldDelegate.kinematics != kinematics ||
        oldDelegate.staticProgress != staticProgress ||
        oldDelegate.isCompact != isCompact ||
        oldDelegate.progressListenable != progressListenable;
  }
}
