import 'dart:math' as math;

import 'cinema_enums.dart';

/// Normalized 2D coordinate on the dark-blueprint blocking stage (`0.0..1.0`).
typedef BlueprintPoint = ({double x, double y});

/// Immutable cubic Bezier trajectory evaluated directly inside `CustomPainter`
/// without allocating intermediate path objects on high-frequency ticks.
class CubicBezier2D {
  const CubicBezier2D({
    required this.p0,
    required this.p1,
    required this.p2,
    required this.p3,
  });

  const CubicBezier2D.stationary(BlueprintPoint p)
      : p0 = p,
        p1 = p,
        p2 = p,
        p3 = p;

  /// Linear cubic Bezier segment from [start] to [end].
  CubicBezier2D.linear(BlueprintPoint start, BlueprintPoint end)
      : p0 = start,
        p1 = (
          x: start.x + (end.x - start.x) / 3,
          y: start.y + (end.y - start.y) / 3,
        ),
        p2 = (
          x: start.x + (end.x - start.x) * 2 / 3,
          y: start.y + (end.y - start.y) * 2 / 3,
        ),
        p3 = end;

  final BlueprintPoint p0;
  final BlueprintPoint p1;
  final BlueprintPoint p2;
  final BlueprintPoint p3;

  /// Position along the curve for `t` clamped to `[0.0, 1.0]`.
  BlueprintPoint evaluate(double t) {
    final u = t.clamp(0.0, 1.0);
    final inv = 1.0 - u;
    final b0 = inv * inv * inv;
    final b1 = 3.0 * inv * inv * u;
    final b2 = 3.0 * inv * u * u;
    final b3 = u * u * u;

    return (
      x: b0 * p0.x + b1 * p1.x + b2 * p2.x + b3 * p3.x,
      y: b0 * p0.y + b1 * p1.y + b2 * p2.y + b3 * p3.y,
    );
  }

  /// First derivative (velocity vector) at `t` clamped to `[0.0, 1.0]`.
  BlueprintPoint tangent(double t) {
    final u = t.clamp(0.0, 1.0);
    final inv = 1.0 - u;
    final c0 = 3.0 * inv * inv;
    final c1 = 6.0 * inv * u;
    final c2 = 3.0 * u * u;

    return (
      x: c0 * (p1.x - p0.x) + c1 * (p2.x - p1.x) + c2 * (p3.x - p2.x),
      y: c0 * (p1.y - p0.y) + c1 * (p2.y - p1.y) + c2 * (p3.y - p2.y),
    );
  }

  /// Heading angle in radians along the curve tangent at `t`.
  double headingRadians(double t) {
    final d = tangent(t);
    if (d.x.abs() < 1e-6 && d.y.abs() < 1e-6) {
      return 0.0;
    }
    return math.atan2(d.y, d.x);
  }
}

/// Complete 2D Top-Down and Side-Profile blocking kinematics for a shot.
///
/// Top View coordinates: `x = 0` left, `x = 1` right, `y = 0` far background, `y = 1` foreground.
/// Side View coordinates: `x = 0` back, `x = 1` front, `y = 0` floor plane, `y = 1` ceiling.
class ShotBlockingKinematics {
  const ShotBlockingKinematics({
    required this.cameraTopPath,
    required this.aimTopPath,
    required this.subjectTopPath,
    required this.subjectGazeTopPath,
    required this.cameraSidePath,
    required this.aimSidePath,
    required this.subjectSidePath,
    this.subjectHeightNormalized = 0.56,
    this.fovDegrees = 52.0,
    this.topFloorLabel = 'TOP PLAN / FLOOR AXIS',
    this.sideElevationLabel = 'SIDE PROFILE / Z-HEIGHT',
  });

  final CubicBezier2D cameraTopPath;
  final CubicBezier2D aimTopPath;
  final CubicBezier2D subjectTopPath;
  final CubicBezier2D subjectGazeTopPath;

  final CubicBezier2D cameraSidePath;
  final CubicBezier2D aimSidePath;
  final CubicBezier2D subjectSidePath;

  final double subjectHeightNormalized;
  final double fovDegrees;
  final String topFloorLabel;
  final String sideElevationLabel;
}

/// Exhaustive sealed union driving the live on-camera motion guide overlay.
sealed class ViewfinderGuideSpec {
  const ViewfinderGuideSpec({required this.paceLabel});
  final String paceLabel;
}

/// Lateral pan, orbit, tracking, foreground wipe, or whip-pan guide.
final class DirectionalVectorGuide extends ViewfinderGuideSpec {
  const DirectionalVectorGuide({
    required this.dx,
    required this.dy,
    required super.paceLabel,
    this.isCurvedOrbit = false,
    this.isWhipRamp = false,
    this.hasForegroundWipeEdge = false,
  });

  final double dx;
  final double dy;
  final bool isCurvedOrbit;
  final bool isWhipRamp;
  final bool hasForegroundWipeEdge;
}

/// Expanding/contracting corner framing brackets for dolly push-in or pull-back.
final class DepthBracketGuide extends ViewfinderGuideSpec {
  const DepthBracketGuide({
    required this.isPushIn,
    required this.scaleDelta,
    required super.paceLabel,
  });

  final bool isPushIn;
  final double scaleDelta;
}

/// Vertical moving horizon line for crane/jib rises and vertical tilts.
final class VerticalPitchGuide extends ViewfinderGuideSpec {
  const VerticalPitchGuide({
    required this.isTiltUp,
    required this.startPitchDeg,
    required this.endPitchDeg,
    required super.paceLabel,
  });

  final bool isTiltUp;
  final double startPitchDeg;
  final double endPitchDeg;
}

/// Roll-locked horizon or organic breathing anchor for static/Dutch compositions.
final class HorizonLockGuide extends ViewfinderGuideSpec {
  const HorizonLockGuide({
    required this.targetRollDegrees,
    required this.organicBreathRadius,
    required super.paceLabel,
  });

  final double targetRollDegrees;
  final double organicBreathRadius;
}

/// Metadata and default kinematics for one of the 10 signature movements.
class CameraMovementSpec {
  const CameraMovementSpec({
    required this.type,
    required this.summary,
    required this.physicsNote,
    required this.defaultKinematics,
    required this.hudGuide,
  });

  final MovementType type;
  final String summary;
  final String physicsNote;
  final ShotBlockingKinematics defaultKinematics;
  final ViewfinderGuideSpec hudGuide;
}
