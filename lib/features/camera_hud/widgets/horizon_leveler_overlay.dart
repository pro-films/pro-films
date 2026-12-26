import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../controllers/horizon_sensor_controller.dart';
import 'composition_frame_overlay.dart';

/// Minimalist center split-line gyroscope horizon leveler that rotates smoothly
/// with live `sensors_plus` data and snaps to **Cinema Amber (`#F5A623`)** when
/// within `±1.5°` of level (or the shot's target Dutch roll angle).
class HorizonLevelerOverlay extends StatelessWidget {
  const HorizonLevelerOverlay({
    super.key,
    required this.telemetryListenable,
    required this.activeAspect,
  });

  final ValueNotifier<HorizonTelemetry> telemetryListenable;
  final CinemaAspectRatio activeAspect;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _HorizonLevelerPainter(
            telemetryListenable: telemetryListenable,
            activeAspect: activeAspect,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _HorizonLevelerPainter extends CustomPainter {
  _HorizonLevelerPainter({
    required this.telemetryListenable,
    required this.activeAspect,
  }) : super(repaint: telemetryListenable);

  final ValueNotifier<HorizonTelemetry> telemetryListenable;
  final CinemaAspectRatio activeAspect;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final HorizonTelemetry telemetry = telemetryListenable.value;
    final Rect gate =
        CompositionFrameOverlay.computeCinemaGate(size, activeAspect);
    final Offset center = gate.center;
    final double wingOuter = math.min(gate.width * 0.25, 92.0);
    final double wingInner = math.max(18.0, wingOuter * 0.42);
    final double barOuter = math.max(wingInner + 14.0, wingOuter * 0.84);
    final double barInner = 10.0;

    final Color activeColor = telemetry.isLocked
        ? CinemaColors.cinemaAmber
        : CinemaColors.crispOffWhite.withValues(alpha: 0.78);

    // 1. Fixed target reference outer wing ticks (rotated to target Dutch angle if any)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-telemetry.targetRollDegrees * math.pi / 180.0);

    final Paint refPaint = Paint()
      ..color = telemetry.isLocked
          ? CinemaColors.cinemaAmber.withValues(alpha: 0.65)
          : CinemaColors.crispOffWhite.withValues(alpha: 0.34)
      ..strokeWidth = 1.05;

    canvas.drawLine(Offset(-wingOuter, 0), Offset(-wingOuter + 14, 0), refPaint);
    canvas.drawLine(Offset(wingOuter - 14, 0), Offset(wingOuter, 0), refPaint);
    // Tiny vertical lock notches at the reference wing tips
    canvas.drawLine(
      Offset(-wingOuter + 14, -3.5),
      Offset(-wingOuter + 14, 3.5),
      refPaint,
    );
    canvas.drawLine(
      Offset(wingOuter - 14, -3.5),
      Offset(wingOuter - 14, 3.5),
      refPaint,
    );
    canvas.restore();

    // 2. Live rotating center split-line horizon bar
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-telemetry.rollDegrees * math.pi / 180.0);

    final Paint barPaint = Paint()
      ..color = activeColor
      ..strokeWidth = telemetry.isLocked ? 1.85 : 1.15
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(-barOuter, 0), Offset(-barInner, 0), barPaint);
    canvas.drawLine(Offset(barInner, 0), Offset(barOuter, 0), barPaint);

    // Center lock diamond when locked inside ±1.5° tolerance
    if (telemetry.isLocked) {
      final Path diamond = Path()
        ..moveTo(0, -3.8)
        ..lineTo(3.8, 0)
        ..lineTo(0, 3.8)
        ..lineTo(-3.8, 0)
        ..close();
      canvas.drawPath(
        diamond,
        Paint()..color = CinemaColors.cinemaAmber,
      );
    } else {
      canvas.drawCircle(
        Offset.zero,
        1.8,
        Paint()..color = CinemaColors.crispOffWhite.withValues(alpha: 0.72),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HorizonLevelerPainter oldDelegate) {
    return oldDelegate.activeAspect != activeAspect;
  }
}
