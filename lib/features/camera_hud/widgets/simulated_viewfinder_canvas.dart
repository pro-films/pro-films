import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';

/// Atmospheric dark cinema stage rendered when no physical camera or permission
/// is available (emulators, desktop, headless tests).
///
/// Paired with the live `ColorFilter.matrix` LUT wrapper so users can still test
/// grades, aspect letterbox masks, framing grids, motion guides, and the gyro leveler.
class SimulatedViewfinderCanvas extends StatefulWidget {
  const SimulatedViewfinderCanvas({
    super.key,
    required this.lighting,
    required this.activeFocal,
    required this.lensDirection,
  });

  final LightingCondition lighting;
  final FocalLengthHint activeFocal;
  final CameraLensDirection lensDirection;

  @override
  State<SimulatedViewfinderCanvas> createState() =>
      _SimulatedViewfinderCanvasState();
}

class _SimulatedViewfinderCanvasState extends State<SimulatedViewfinderCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _SimulatedStagePainter(
          lighting: widget.lighting,
          zoomMultiplier: widget.activeFocal.zoomMultiplier,
          isFrontLens: widget.lensDirection == CameraLensDirection.front,
          ambientListenable: _ambientController,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _SimulatedStagePainter extends CustomPainter {
  _SimulatedStagePainter({
    required this.lighting,
    required this.zoomMultiplier,
    required this.isFrontLens,
    required Animation<double> ambientListenable,
  })  : _ambient = ambientListenable,
        super(repaint: ambientListenable);

  final LightingCondition lighting;
  final double zoomMultiplier;
  final bool isFrontLens;
  final Animation<double> _ambient;

  ({Color keyGlow, Color rimGlow, Color floorTint}) _paletteForLighting() {
    return switch (lighting) {
      LightingCondition.goldenHour => (
          keyGlow: const Color(0x55D48A3B),
          rimGlow: const Color(0x33F5C276),
          floorTint: const Color(0x222B1E14),
        ),
      LightingCondition.ambientCandle => (
          keyGlow: const Color(0x55C86D2E),
          rimGlow: const Color(0x33F5A623),
          floorTint: const Color(0x22261811),
        ),
      LightingCondition.neonNight => (
          keyGlow: const Color(0x551888A8),
          rimGlow: const Color(0x3CE04A7A),
          floorTint: const Color(0x2810222C),
        ),
      LightingCondition.windowDiffused => (
          keyGlow: const Color(0x448A9CB5),
          rimGlow: const Color(0x30CFD8E6),
          floorTint: const Color(0x22161A21),
        ),
      LightingCondition.overcastSoft => (
          keyGlow: const Color(0x3D6E7684),
          rimGlow: const Color(0x28A7B0BF),
          floorTint: const Color(0x2214171D),
        ),
      LightingCondition.hardBacklight => (
          keyGlow: const Color(0x52B8BECA),
          rimGlow: const Color(0x44F4F4F6),
          floorTint: const Color(0x22141418),
        ),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double phase = _ambient.value * 2 * math.pi;
    final double driftX = math.sin(phase) * 14.0;
    final double driftY = math.cos(phase * 0.5) * 6.0;
    final palette = _paletteForLighting();
    final double horizonY = size.height * 0.56 + driftY * 0.4;

    // Deep cinema matte background gradient
    final Rect full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            const Color(0xFF0E0F13),
            const Color(0xFF15171D),
            palette.floorTint,
            const Color(0xFF09090C),
          ],
          stops: const <double>[0.0, 0.44, 0.56, 1.0],
        ).createShader(full),
    );

    // Volumetric key-light & secondary rim wash (shifts softly over time)
    final Offset keyCenter = Offset(
      size.width * (isFrontLens ? 0.68 : 0.34) + driftX,
      size.height * 0.36 + driftY,
    );
    canvas.drawCircle(
      keyCenter,
      size.width * 0.72,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            palette.keyGlow,
            const Color(0x00000000),
          ],
        ).createShader(
          Rect.fromCircle(center: keyCenter, radius: size.width * 0.72),
        ),
    );

    final Offset rimCenter = Offset(
      size.width * (isFrontLens ? 0.25 : 0.74) - driftX * 0.7,
      size.height * 0.46,
    );
    canvas.drawCircle(
      rimCenter,
      size.width * 0.54,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            palette.rimGlow,
            const Color(0x00000000),
          ],
        ).createShader(
          Rect.fromCircle(center: rimCenter, radius: size.width * 0.54),
        ),
    );

    // Perspective optical stage floor grid scaled by active lens focal zoom
    final double focalScale = (0.72 + zoomMultiplier * 0.28).clamp(0.75, 1.45);
    final Offset vanish = Offset(size.width * 0.5 + driftX * 0.25, horizonY);
    final Paint gridPaint = Paint()
      ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.065)
      ..strokeWidth = 0.7;

    // Horizontal horizon line
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      Paint()
        ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.12)
        ..strokeWidth = 0.9,
    );

    // Converging perspective rays
    for (int i = -6; i <= 6; i++) {
      final double spreadX = size.width * 0.5 + i * (size.width * 0.18 * focalScale);
      canvas.drawLine(vanish, Offset(spreadX, size.height), gridPaint);
    }

    // Receding floor cross-bars
    for (int row = 1; row <= 6; row++) {
      final double depth = math.pow(row / 6.0, 2.0).toDouble();
      final double y = horizonY + (size.height - horizonY) * depth;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Minimalist geometric subject stand-in silhouette so framing/LUT checks pop
    final double scale = (0.82 + zoomMultiplier * 0.28).clamp(0.72, 1.48);
    final double figureCenterX = size.width * 0.5 - driftX * 0.12;
    final double headY = horizonY - 38.0 * scale;
    final double headR = 13.5 * scale;
    final Paint silFill = Paint()
      ..color = const Color(0xCC0A0A0D);
    final Paint silRim = Paint()
      ..color = palette.rimGlow.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final RRect shoulders = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(figureCenterX, horizonY + 22.0 * scale),
        width: 58.0 * scale,
        height: 84.0 * scale,
      ),
      topLeft: Radius.circular(24.0 * scale),
      topRight: Radius.circular(24.0 * scale),
      bottomLeft: Radius.circular(4.0 * scale),
      bottomRight: Radius.circular(4.0 * scale),
    );
    canvas.drawRRect(shoulders, silFill);
    canvas.drawRRect(shoulders, silRim);

    canvas.drawCircle(Offset(figureCenterX, headY), headR, silFill);
    canvas.drawCircle(Offset(figureCenterX, headY), headR, silRim);
  }

  @override
  bool shouldRepaint(covariant _SimulatedStagePainter oldDelegate) {
    return oldDelegate.lighting != lighting ||
        oldDelegate.zoomMultiplier != zoomMultiplier ||
        oldDelegate.isFrontLens != isFrontLens;
  }
}
