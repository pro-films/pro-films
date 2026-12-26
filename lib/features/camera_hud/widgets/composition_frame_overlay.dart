import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';

/// Toggleable viewfinder framing guides.
enum CompositionGridMode {
  thirds('3x3'),
  crosshair('CROSS'),
  golden('PHI'),
  off('OFF');

  const CompositionGridMode(this.label);
  final String label;

  CompositionGridMode get next =>
      CompositionGridMode.values[(index + 1) % CompositionGridMode.values.length];
}

/// Renders true `#000000` cinema aspect-ratio letterbox/pillarbox masks
/// (`2.39:1`, `16:9`, `9:16`) plus toggleable composition grids inside the gate.
class CompositionFrameOverlay extends StatelessWidget {
  const CompositionFrameOverlay({
    super.key,
    required this.aspectRatio,
    required this.gridMode,
  });

  final CinemaAspectRatio aspectRatio;
  final CompositionGridMode gridMode;

  /// Computes the largest centered active film gate rect inside [viewport].
  static Rect computeCinemaGate(Size viewport, CinemaAspectRatio aspect) {
    if (viewport.width <= 0 || viewport.height <= 0) {
      return Rect.zero;
    }

    final double viewRatio = viewport.width / viewport.height;
    final double targetRatio = aspect.ratio;

    double gateW;
    double gateH;
    if (targetRatio > viewRatio) {
      gateW = viewport.width;
      gateH = gateW / targetRatio;
    } else {
      gateH = viewport.height;
      gateW = gateH * targetRatio;
    }

    return Rect.fromCenter(
      center: Offset(viewport.width * 0.5, viewport.height * 0.5),
      width: gateW,
      height: gateH,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CompositionFramePainter(
            aspectRatio: aspectRatio,
            gridMode: gridMode,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _CompositionFramePainter extends CustomPainter {
  const _CompositionFramePainter({
    required this.aspectRatio,
    required this.gridMode,
  });

  final CinemaAspectRatio aspectRatio;
  final CompositionGridMode gridMode;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final Rect gate =
        CompositionFrameOverlay.computeCinemaGate(size, aspectRatio);

    // Real pure-black letterbox/pillarbox masks outside the active cinema gate.
    final Paint maskPaint = Paint()..color = CinemaColors.letterboxBlack;
    if (gate.top > 0.5) {
      canvas.drawRect(Rect.fromLTRB(0, 0, size.width, gate.top), maskPaint);
    }
    if (gate.bottom < size.height - 0.5) {
      canvas.drawRect(
        Rect.fromLTRB(0, gate.bottom, size.width, size.height),
        maskPaint,
      );
    }
    if (gate.left > 0.5) {
      canvas.drawRect(
        Rect.fromLTRB(0, gate.top, gate.left, gate.bottom),
        maskPaint,
      );
    }
    if (gate.right < size.width - 0.5) {
      canvas.drawRect(
        Rect.fromLTRB(gate.right, gate.top, size.width, gate.bottom),
        maskPaint,
      );
    }

    // Crisp hairline gate frame border
    canvas.drawRect(
      gate,
      Paint()
        ..color = CinemaColors.hairlineBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );

    if (gridMode == CompositionGridMode.off) return;

    final Paint linePaint = Paint()
      ..color = CinemaColors.crispOffWhite.withValues(alpha: 0.24)
      ..strokeWidth = 0.65;

    switch (gridMode) {
      case CompositionGridMode.thirds:
        _drawRatioLines(canvas, gate, linePaint, const <double>[1 / 3, 2 / 3]);
      case CompositionGridMode.golden:
        _drawRatioLines(canvas, gate, linePaint, const <double>[0.382, 0.618]);
      case CompositionGridMode.crosshair:
        _drawCrosshair(canvas, gate, linePaint);
      case CompositionGridMode.off:
        break;
    }
  }

  void _drawRatioLines(
    Canvas canvas,
    Rect gate,
    Paint paint,
    List<double> fractions,
  ) {
    for (final double f in fractions) {
      final double x = gate.left + gate.width * f;
      final double y = gate.top + gate.height * f;
      canvas.drawLine(Offset(x, gate.top), Offset(x, gate.bottom), paint);
      canvas.drawLine(Offset(gate.left, y), Offset(gate.right, y), paint);
    }
  }

  void _drawCrosshair(Canvas canvas, Rect gate, Paint paint) {
    final Offset c = gate.center;
    const double gap = 9.0;
    const double arm = 22.0;

    canvas.drawLine(Offset(c.dx - arm, c.dy), Offset(c.dx - gap, c.dy), paint);
    canvas.drawLine(Offset(c.dx + gap, c.dy), Offset(c.dx + arm, c.dy), paint);
    canvas.drawLine(Offset(c.dx, c.dy - arm), Offset(c.dx, c.dy - gap), paint);
    canvas.drawLine(Offset(c.dx, c.dy + gap), Offset(c.dx, c.dy + arm), paint);

    // Subtle safe-area corner L-ticks
    final double insetX = gate.width * 0.08;
    final double insetY = gate.height * 0.10;
    const double leg = 14.0;
    final Rect safe = Rect.fromLTRB(
      gate.left + insetX,
      gate.top + insetY,
      gate.right - insetX,
      gate.bottom - insetY,
    );

    canvas.drawLine(safe.topLeft, Offset(safe.left + leg, safe.top), paint);
    canvas.drawLine(safe.topLeft, Offset(safe.left, safe.top + leg), paint);
    canvas.drawLine(safe.topRight, Offset(safe.right - leg, safe.top), paint);
    canvas.drawLine(safe.topRight, Offset(safe.right, safe.top + leg), paint);
    canvas.drawLine(safe.bottomLeft, Offset(safe.left + leg, safe.bottom), paint);
    canvas.drawLine(safe.bottomLeft, Offset(safe.left, safe.bottom - leg), paint);
    canvas.drawLine(safe.bottomRight, Offset(safe.right - leg, safe.bottom), paint);
    canvas.drawLine(safe.bottomRight, Offset(safe.right, safe.bottom - leg), paint);
  }

  @override
  bool shouldRepaint(covariant _CompositionFramePainter oldDelegate) {
    return oldDelegate.aspectRatio != aspectRatio ||
        oldDelegate.gridMode != gridMode;
  }
}
