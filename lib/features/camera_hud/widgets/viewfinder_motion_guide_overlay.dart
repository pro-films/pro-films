import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import 'composition_frame_overlay.dart';

/// Translucent animated on-camera motion guide rendered directly over the live
/// viewfinder inside the active cinema gate. Exhaustively renders every
/// `ViewfinderGuideSpec` subtype.
///
/// Zero `setState` calls: driven solely by `Listenable.merge([guideAnimation, opacityNotifier])`.
class ViewfinderMotionGuideOverlay extends StatelessWidget {
  const ViewfinderMotionGuideOverlay({
    super.key,
    required this.shot,
    required this.activeAspect,
    required this.guideAnimation,
    required this.opacityNotifier,
  });

  final ShotSpec shot;
  final CinemaAspectRatio activeAspect;
  final Animation<double> guideAnimation;
  final ValueNotifier<double> opacityNotifier;

  @override
  Widget build(BuildContext context) {
    final ViewfinderGuideSpec spec =
        CinemaLibrary.movementByType(shot.movementType).hudGuide;

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _MotionGuidePainter(
            spec: spec,
            activeAspect: activeAspect,
            targetRollDegrees: shot.targetRollDegrees,
            guideAnimation: guideAnimation,
            opacityNotifier: opacityNotifier,
            repaintListenable: Listenable.merge(<Listenable>[
              guideAnimation,
              opacityNotifier,
            ]),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _MotionGuidePainter extends CustomPainter {
  _MotionGuidePainter({
    required this.spec,
    required this.activeAspect,
    required this.targetRollDegrees,
    required this.guideAnimation,
    required this.opacityNotifier,
    required Listenable repaintListenable,
  }) : super(repaint: repaintListenable);

  final ViewfinderGuideSpec spec;
  final CinemaAspectRatio activeAspect;
  final double targetRollDegrees;
  final Animation<double> guideAnimation;
  final ValueNotifier<double> opacityNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    final double alpha = opacityNotifier.value.clamp(0.0, 1.0);
    if (alpha <= 0.01 || size.width <= 0 || size.height <= 0) return;

    final Rect gate =
        CompositionFrameOverlay.computeCinemaGate(size, activeAspect);
    final double rawT = guideAnimation.value.clamp(0.0, 1.0);

    canvas.save();
    canvas.clipRect(gate);

    switch (spec) {
      case final DirectionalVectorGuide g:
        _paintDirectionalVector(canvas, gate, rawT, alpha, g);
      case final DepthBracketGuide g:
        _paintDepthBrackets(canvas, gate, rawT, alpha, g);
      case final VerticalPitchGuide g:
        _paintVerticalPitch(canvas, gate, rawT, alpha, g);
      case final HorizonLockGuide g:
        _paintHorizonLock(canvas, gate, rawT, alpha, g);
    }

    canvas.restore();
  }

  void _paintDirectionalVector(
    Canvas canvas,
    Rect gate,
    double rawT,
    double alpha,
    DirectionalVectorGuide guide,
  ) {
    final double t = guide.isWhipRamp
        ? (rawT < 0.55 ? rawT * 0.16 : 0.088 + Curves.easeInExpo.transform((rawT - 0.55) / 0.45) * 0.912)
        : rawT;

    // Foreground wipe edge clearing off-frame during first 45% of shot.
    if (guide.hasForegroundWipeEdge && rawT < 0.55) {
      final double wipeProgress = (rawT / 0.55).clamp(0.0, 1.0);
      final double wipeX = gate.left + gate.width * (0.36 - wipeProgress * 0.42);
      canvas.drawRect(
        Rect.fromLTRB(gate.left, gate.top, math.max(gate.left, wipeX), gate.bottom),
        Paint()..color = CinemaColors.oledBlack.withValues(alpha: 0.36 * alpha),
      );
      canvas.drawLine(
        Offset(wipeX, gate.top),
        Offset(wipeX, gate.bottom),
        Paint()
          ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.65 * alpha)
          ..strokeWidth = 1.4,
      );
    }

    final double startX = gate.left + gate.width * 0.18;
    final double endX = gate.left + gate.width * 0.82;
    final double midY = gate.center.dy;
    final double arcDrop = guide.isCurvedOrbit ? gate.height * 0.16 : 0.0;

    // Guide track curve/line
    final Path rail = Path();
    if (guide.isCurvedOrbit) {
      rail.moveTo(startX, midY);
      rail.quadraticBezierTo(gate.center.dx, midY + arcDrop, endX, midY);
    } else {
      rail.moveTo(startX, midY);
      rail.lineTo(endX, midY);
    }

    canvas.drawPath(
      rail,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.30 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Three directional chevrons spaced along rail
    final Paint chevronPaint = Paint()
      ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.52 * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.square;

    for (final double frac in const <double>[0.28, 0.50, 0.72]) {
      final Offset p = _pointOnRail(startX, endX, midY, arcDrop, frac);
      _drawChevronRight(canvas, p, 6.0, chevronPaint);
    }

    // Moving amber pacing target dot + outer pulsing ring
    final Offset dot = _pointOnRail(startX, endX, midY, arcDrop, t);
    canvas.drawCircle(
      dot,
      11.5,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.32 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      dot,
      4.5,
      Paint()..color = CinemaColors.cinemaAmber.withValues(alpha: 0.95 * alpha),
    );
  }

  Offset _pointOnRail(
    double startX,
    double endX,
    double midY,
    double arcDrop,
    double t,
  ) {
    final double x = startX + (endX - startX) * t;
    final double y = midY + 4.0 * arcDrop * t * (1.0 - t);
    return Offset(x, y);
  }

  void _drawChevronRight(
    Canvas canvas,
    Offset center,
    double size,
    Paint paint,
  ) {
    final Path path = Path()
      ..moveTo(center.dx - size * 0.5, center.dy - size)
      ..lineTo(center.dx + size * 0.5, center.dy)
      ..lineTo(center.dx - size * 0.5, center.dy + size);
    canvas.drawPath(path, paint);
  }

  void _paintDepthBrackets(
    Canvas canvas,
    Rect gate,
    double rawT,
    double alpha,
    DepthBracketGuide guide,
  ) {
    final double eased = Curves.easeInOutCubic.transform(rawT);
    final double delta = guide.scaleDelta;
    // Push-in brackets expand outward (subject grows closer); pull-back contracts.
    final double baseFraction = guide.isPushIn
        ? (0.54 + eased * delta)
        : (0.78 - eased * delta);
    final double targetFraction = guide.isPushIn ? (0.54 + delta) : (0.78 - delta);

    final Rect ghostRect = Rect.fromCenter(
      center: gate.center,
      width: gate.width * targetFraction,
      height: gate.height * targetFraction,
    );
    final Rect liveRect = Rect.fromCenter(
      center: gate.center,
      width: gate.width * baseFraction,
      height: gate.height * baseFraction,
    );

    _drawCornerBrackets(
      canvas,
      ghostRect,
      14.0,
      Paint()
        ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.24 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    _drawCornerBrackets(
      canvas,
      liveRect,
      18.0,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.88 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65,
    );
  }

  void _drawCornerBrackets(
    Canvas canvas,
    Rect rect,
    double leg,
    Paint paint,
  ) {
    final double safeLeg = math.min(leg, math.min(rect.width, rect.height) * 0.28);
    // TL
    canvas.drawLine(rect.topLeft, Offset(rect.left + safeLeg, rect.top), paint);
    canvas.drawLine(rect.topLeft, Offset(rect.left, rect.top + safeLeg), paint);
    // TR
    canvas.drawLine(rect.topRight, Offset(rect.right - safeLeg, rect.top), paint);
    canvas.drawLine(rect.topRight, Offset(rect.right, rect.top + safeLeg), paint);
    // BL
    canvas.drawLine(rect.bottomLeft, Offset(rect.left + safeLeg, rect.bottom), paint);
    canvas.drawLine(rect.bottomLeft, Offset(rect.left, rect.bottom - safeLeg), paint);
    // BR
    canvas.drawLine(rect.bottomRight, Offset(rect.right - safeLeg, rect.bottom), paint);
    canvas.drawLine(rect.bottomRight, Offset(rect.right, rect.bottom - safeLeg), paint);
  }

  void _paintVerticalPitch(
    Canvas canvas,
    Rect gate,
    double rawT,
    double alpha,
    VerticalPitchGuide guide,
  ) {
    final double eased = Curves.easeInOutCubic.transform(rawT);
    final double startY =
        gate.top + gate.height * (guide.isTiltUp ? 0.80 : 0.20);
    final double endY =
        gate.top + gate.height * (guide.isTiltUp ? 0.20 : 0.80);
    final double liveY = startY + (endY - startY) * eased;

    final double cx = gate.center.dx;
    final Paint ladderPaint = Paint()
      ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.24 * alpha)
      ..strokeWidth = 0.8;

    // Vertical pitch ladder ticks
    for (int i = 0; i <= 6; i++) {
      final double y = gate.top + gate.height * (0.20 + i * 0.10);
      final double halfW = i.isEven ? 14.0 : 8.0;
      canvas.drawLine(Offset(cx - halfW, y), Offset(cx + halfW, y), ladderPaint);
    }

    // Moving amber horizon pitch bar
    final double barHalf = math.min(gate.width * 0.28, 86.0);
    canvas.drawLine(
      Offset(cx - barHalf, liveY),
      Offset(cx + barHalf, liveY),
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.90 * alpha)
        ..strokeWidth = 1.65,
    );

    // Direction chevron above/below moving bar
    final double dir = guide.isTiltUp ? -1.0 : 1.0;
    final Path chevron = Path()
      ..moveTo(cx - 7, liveY + dir * 8)
      ..lineTo(cx, liveY + dir * 15)
      ..lineTo(cx + 7, liveY + dir * 8);
    canvas.drawPath(
      chevron,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.85 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _paintHorizonLock(
    Canvas canvas,
    Rect gate,
    double rawT,
    double alpha,
    HorizonLockGuide guide,
  ) {
    final double effectiveRoll =
        targetRollDegrees != 0.0 ? targetRollDegrees : guide.targetRollDegrees;
    final double breathPulse = math.sin(rawT * 2.0 * math.pi) * 0.18 + 1.0;
    final double radius =
        math.min(gate.width, gate.height) * guide.organicBreathRadius * 2.4 * breathPulse;

    canvas.save();
    canvas.translate(gate.center.dx, gate.center.dy);
    canvas.rotate(-effectiveRoll * math.pi / 180.0);

    // Subtle organic breathing anchor circle
    canvas.drawCircle(
      Offset.zero,
      math.max(18.0, radius),
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.34 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Dutch target canted guide wings
    if (effectiveRoll.abs() > 0.5) {
      final Paint wingPaint = Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.58 * alpha)
        ..strokeWidth = 1.1;
      final double wing = math.min(gate.width * 0.34, 110.0);
      canvas.drawLine(Offset(-wing, 0), Offset(-wing + 18, 0), wingPaint);
      canvas.drawLine(Offset(wing - 18, 0), Offset(wing, 0), wingPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MotionGuidePainter oldDelegate) {
    return oldDelegate.spec != spec ||
        oldDelegate.activeAspect != activeAspect ||
        oldDelegate.targetRollDegrees != targetRollDegrees;
  }
}
