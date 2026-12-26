import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';

/// Camera preset mode inside the interactive 3D Character Studio.
enum Stage3DViewPreset {
  orbit('Orbit'),
  lensPov('Lens POV'),
  top('Top');

  const Stage3DViewPreset(this.label);
  final String label;
}

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  _Vec3 operator +(_Vec3 o) => _Vec3(x + o.x, y + o.y, z + o.z);
  _Vec3 operator -(_Vec3 o) => _Vec3(x - o.x, y - o.y, z - o.z);
  _Vec3 operator *(double s) => _Vec3(x * s, y * s, z * s);

  double dot(_Vec3 o) => x * o.x + y * o.y + z * o.z;

  _Vec3 cross(_Vec3 o) => _Vec3(
        y * o.z - z * o.y,
        z * o.x - x * o.z,
        x * o.y - y * o.x,
      );

  double get length => math.sqrt(x * x + y * y + z * z);

  _Vec3 normalized() {
    final double l = length;
    return l < 1e-6 ? const _Vec3(0, 0, 1) : _Vec3(x / l, y / l, z / l);
  }
}

class _Projected {
  const _Projected(this.offset, this.depth, this.scale);
  final Offset offset;
  final double depth;
  final double scale;
}

class _ViewCamera {
  const _ViewCamera({
    required this.origin,
    required this.right,
    required this.up,
    required this.forward,
    required this.focal,
    required this.screenCenter,
  });

  final _Vec3 origin;
  final _Vec3 right;
  final _Vec3 up;
  final _Vec3 forward;
  final double focal;
  final Offset screenCenter;

  _Projected project(_Vec3 world) {
    final _Vec3 rel = world - origin;
    final double cx = rel.dot(right);
    final double cy = rel.dot(up);
    final double cz = rel.dot(forward);
    final double safeZ = math.max(0.35, cz);
    final double s = focal / safeZ;
    return _Projected(
      Offset(screenCenter.dx + cx * s, screenCenter.dy - cy * s),
      safeZ,
      s,
    );
  }
}

class _DrawItem {
  const _DrawItem(this.depth, this.paintFn);
  final double depth;
  final void Function(Canvas canvas) paintFn;
}

/// Next-gen **Volumetric Depth-Sorted 3D Character Studio** featuring:
/// - Painter's-algorithm depth-sorted 3D geometry with directional studio lighting
///   and warm Cinema Amber rim highlights.
/// - **Sculpted 3D Subject** (anatomical tapered ribcage, pelvis, articulated limbs,
///   head + glowing gaze cone). Context-aware: spawns a **2nd partner** for Couples,
///   a **3D sports coupe with glowing headlights** for Cars/Bikes, and a **3D café
///   table & steaming cup** for Coffee/Overhead scenes!
/// - **Sculpted 3D Camera Operator** crouching/standing dynamically behind the
///   extruded **3D Cinema Camera Rig** + volumetric frustum pyramid.
/// - Drag-to-orbit 360° + pinch-to-zoom + **`Orbit` / `Lens POV` / `Top`** views!
class Character3DStage extends StatefulWidget {
  const Character3DStage({
    super.key,
    required this.shot,
    required this.playbackAnimation,
    this.preset = Stage3DViewPreset.orbit,
    this.interactive = true,
  });

  final ShotSpec shot;
  final Animation<double> playbackAnimation;
  final Stage3DViewPreset preset;
  final bool interactive;

  @override
  State<Character3DStage> createState() => _Character3DStageState();
}

class _Character3DStageState extends State<Character3DStage> {
  final ValueNotifier<({double yaw, double pitch, double dist})> _orbitNotifier =
      ValueNotifier<({double yaw, double pitch, double dist})>(
    (yaw: 0.56, pitch: 0.34, dist: 4.45),
  );
  double _baseDist = 4.45;

  @override
  void didUpdateWidget(covariant Character3DStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preset != widget.preset) {
      if (widget.preset == Stage3DViewPreset.top) {
        _orbitNotifier.value = (yaw: 0.0, pitch: 1.32, dist: 5.1);
      } else if (widget.preset == Stage3DViewPreset.orbit) {
        _orbitNotifier.value = (yaw: 0.56, pitch: 0.34, dist: 4.45);
      }
    }
  }

  @override
  void dispose() {
    _orbitNotifier.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _baseDist = _orbitNotifier.value.dist;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (widget.preset == Stage3DViewPreset.lensPov) return;
    final current = _orbitNotifier.value;
    final double nextDist = (_baseDist / details.scale).clamp(2.5, 7.6);
    _orbitNotifier.value = (
      yaw: current.yaw + details.focalPointDelta.dx * 0.011,
      pitch: (current.pitch + details.focalPointDelta.dy * 0.008).clamp(0.06, 1.42),
      dist: nextDist,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ShotBlockingKinematics kinematics = widget.shot.customKinematics ??
        CinemaLibrary.movementByType(widget.shot.movementType).defaultKinematics;

    final Widget canvas = RepaintBoundary(
      child: CustomPaint(
        painter: _Volumetric3DPainter(
          shot: widget.shot,
          kinematics: kinematics,
          playbackAnimation: widget.playbackAnimation,
          orbitNotifier: _orbitNotifier,
          preset: widget.preset,
          isCameraGhost: false,
          repaintListenable: Listenable.merge(<Listenable>[
            widget.playbackAnimation,
            _orbitNotifier,
          ]),
        ),
        child: const SizedBox.expand(),
      ),
    );

    if (!widget.interactive) return canvas;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      child: canvas,
    );
  }
}

/// Live camera **Blurred 3D Lens-POV Ghost Overlay**.
/// Renders the sculpted 3D subject + context prop + glowing motion ribbon from
/// the **exact moving camera's own perspective**, softened via `ImageFilter.blur`
/// with optional luminous `BlendMode.screen` mode.
class Blurred3DCameraGhostOverlay extends StatelessWidget {
  const Blurred3DCameraGhostOverlay({
    super.key,
    required this.shot,
    required this.animation,
    required this.opacity,
    required this.blurSigma,
    this.screenGlow = false,
  });

  final ShotSpec shot;
  final Animation<double> animation;
  final double opacity;
  final double blurSigma;
  final bool screenGlow;

  @override
  Widget build(BuildContext context) {
    if (opacity <= 0.01) return const SizedBox.shrink();

    final ShotBlockingKinematics kinematics = shot.customKinematics ??
        CinemaLibrary.movementByType(shot.movementType).defaultKinematics;

    Widget painter = CustomPaint(
      painter: _Volumetric3DPainter(
        shot: shot,
        kinematics: kinematics,
        playbackAnimation: animation,
        orbitNotifier: null,
        preset: Stage3DViewPreset.lensPov,
        isCameraGhost: true,
        screenGlow: screenGlow,
        repaintListenable: animation,
      ),
      child: const SizedBox.expand(),
    );

    if (blurSigma > 0.1) {
      painter = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: blurSigma.clamp(0.0, 32.0),
          sigmaY: blurSigma.clamp(0.0, 32.0),
          tileMode: TileMode.decal,
        ),
        child: painter,
      );
    }

    return IgnorePointer(
      child: RepaintBoundary(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: painter,
        ),
      ),
    );
  }
}

class _Volumetric3DPainter extends CustomPainter {
  _Volumetric3DPainter({
    required this.shot,
    required this.kinematics,
    required this.playbackAnimation,
    required this.orbitNotifier,
    required this.preset,
    required this.isCameraGhost,
    this.screenGlow = false,
    required Listenable repaintListenable,
  }) : super(repaint: repaintListenable);

  final ShotSpec shot;
  final ShotBlockingKinematics kinematics;
  final Animation<double> playbackAnimation;
  final ValueNotifier<({double yaw, double pitch, double dist})>? orbitNotifier;
  final Stage3DViewPreset preset;
  final bool isCameraGhost;
  final bool screenGlow;

  static final _Vec3 _keyLight = const _Vec3(-0.55, 0.72, -0.42).normalized();

  _Vec3 _toWorld(BlueprintPoint top, BlueprintPoint side) {
    final double x = (top.x - 0.5) * 3.0;
    final double z = (top.y - 0.45) * 3.2;
    final double y = (side.y - 0.08).clamp(0.0, 1.0) * 1.95;
    return _Vec3(x, y, z);
  }

  _ViewCamera _buildViewCamera(Size size, _Vec3 camPos, _Vec3 aimPos, double t) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.53);
    final double baseFocal = math.min(size.width, size.height) * 0.96;

    if (preset == Stage3DViewPreset.lensPov) {
      final _Vec3 origin = isCameraGhost
          ? _Vec3(camPos.x, math.max(0.55, camPos.y), camPos.z + 0.65)
          : camPos;
      final _Vec3 target = _Vec3(aimPos.x, math.max(0.65, aimPos.y), aimPos.z);
      final _Vec3 fwd = (target - origin).normalized();
      final double rollRad = shot.targetRollDegrees * math.pi / 180.0;
      final _Vec3 worldUp = _Vec3(math.sin(rollRad), math.cos(rollRad), 0);
      final _Vec3 right = worldUp.cross(fwd).normalized();
      final _Vec3 up = fwd.cross(right).normalized();

      return _ViewCamera(
        origin: origin,
        right: right,
        up: up,
        forward: fwd,
        focal: baseFocal * (isCameraGhost ? 0.95 : 1.06),
        screenCenter: isCameraGhost
            ? Offset(size.width * 0.5, size.height * 0.56)
            : center,
      );
    }

    final double yaw = orbitNotifier?.value.yaw ?? 0.56;
    final double pitch = orbitNotifier?.value.pitch ?? 0.34;
    final double dist = orbitNotifier?.value.dist ?? 4.45;
    const _Vec3 target = _Vec3(0.0, 0.78, 0.0);

    final _Vec3 origin = _Vec3(
      target.x + dist * math.cos(pitch) * math.sin(yaw),
      target.y + dist * math.sin(pitch),
      target.z + dist * math.cos(pitch) * math.cos(yaw),
    );
    final _Vec3 fwd = (target - origin).normalized();
    final _Vec3 worldUp = const _Vec3(0, 1, 0);
    final _Vec3 right = worldUp.cross(fwd).normalized();
    final _Vec3 up = fwd.cross(right).normalized();

    return _ViewCamera(
      origin: origin,
      right: right,
      up: up,
      forward: fwd,
      focal: baseFocal,
      screenCenter: center,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double t = playbackAnimation.value.clamp(0.0, 1.0);
    final _Vec3 subjPos = _toWorld(
      kinematics.subjectTopPath.evaluate(t),
      kinematics.subjectSidePath.evaluate(t),
    );
    final _Vec3 gazePt = _toWorld(
      kinematics.subjectGazeTopPath.evaluate(t),
      kinematics.aimSidePath.evaluate(t),
    );
    final _Vec3 camPos = _toWorld(
      kinematics.cameraTopPath.evaluate(t),
      kinematics.cameraSidePath.evaluate(t),
    );
    final _Vec3 aimPos = _toWorld(
      kinematics.aimTopPath.evaluate(t),
      kinematics.aimSidePath.evaluate(t),
    );

    final _ViewCamera view = _buildViewCamera(size, camPos, aimPos, t);

    if (!isCameraGhost) {
      _drawCycloramaBackdrop(canvas, size);
      _drawReflectiveStudioFloor(canvas, view, subjPos, camPos);
      _drawFloorTrajectoryRibbon(canvas, view, t);
    } else {
      _drawGhostMotionRibbon(canvas, view, t);
    }

    final List<_DrawItem> queue = <_DrawItem>[];

    // Context-aware 3D hero props & characters
    final bool isCouples = shot.occasion == OccasionCategory.couplesPortraits;
    final bool isAuto = shot.occasion == OccasionCategory.carBikeRollers;
    final bool isCafe = shot.occasion == OccasionCategory.coffeeFoodAesthetics ||
        shot.movementType == MovementType.overheadFlatLayGlide;

    if (isAuto) {
      _enqueueSportsCar(queue, view, subjPos, gazePt);
    } else {
      if (isCafe) {
        _enqueueCafeTable(queue, view, subjPos + const _Vec3(0, 0, 0.56));
      }
      _enqueueHumanoid(
        queue,
        view,
        basePos: subjPos,
        lookAt: gazePt,
        t: t,
        isOperator: false,
        isWalking: _shouldWalk(shot.movementType),
        crouchFactor: 0.0,
      );
      if (isCouples) {
        _enqueueHumanoid(
          queue,
          view,
          basePos: subjPos + const _Vec3(0.56, 0.0, -0.10),
          lookAt: subjPos,
          t: (t + 0.18) % 1.0,
          isOperator: false,
          isWalking: _shouldWalk(shot.movementType),
          crouchFactor: 0.0,
          tintWarm: true,
        );
      }
    }

    // Draw 3D Camera Operator + Extruded Cinema Camera Rig in Orbit & Top modes
    if (!isCameraGhost && preset != Stage3DViewPreset.lensPov) {
      final _Vec3 camDir = (aimPos - camPos).normalized();
      final _Vec3 opPos = _Vec3(
        camPos.x - camDir.x * 0.62,
        0.0,
        camPos.z - camDir.z * 0.62,
      );
      final double crouch = ((0.95 - camPos.y) / 0.72).clamp(0.0, 0.85);
      _enqueueHumanoid(
        queue,
        view,
        basePos: opPos,
        lookAt: aimPos,
        t: t,
        isOperator: true,
        isWalking: true,
        crouchFactor: crouch,
      );
      _enqueueCinemaRig(queue, view, camPos, aimPos);
    }

    // Painter's algorithm: farthest first
    queue.sort((a, b) => b.depth.compareTo(a.depth));
    for (final _DrawItem item in queue) {
      item.paintFn(canvas);
    }
  }

  bool _shouldWalk(MovementType type) {
    return type == MovementType.lowAngleTracking ||
        type == MovementType.dollyPushIn ||
        type == MovementType.slowPullBackReveal;
  }

  void _drawCycloramaBackdrop(Canvas canvas, Size size) {
    final Rect full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF1D202A),
            Color(0xFF111319),
            Color(0xFF07070A),
          ],
          stops: <double>[0.0, 0.56, 1.0],
        ).createShader(full),
    );

    // Dual studio softbox halos (warm amber key + cool cyan edge fill)
    final Offset keyGlow = Offset(size.width * 0.24, size.height * 0.16);
    canvas.drawCircle(
      keyGlow,
      size.width * 0.58,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0x2AF5A623), Color(0x00000000)],
        ).createShader(Rect.fromCircle(center: keyGlow, radius: size.width * 0.58)),
    );
    final Offset rimGlow = Offset(size.width * 0.84, size.height * 0.28);
    canvas.drawCircle(
      rimGlow,
      size.width * 0.48,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0x1E4BA8C8), Color(0x00000000)],
        ).createShader(Rect.fromCircle(center: rimGlow, radius: size.width * 0.48)),
    );
  }

  void _drawReflectiveStudioFloor(
    Canvas canvas,
    _ViewCamera view,
    _Vec3 subjPos,
    _Vec3 camPos,
  ) {
    // Soft radial studio cyclorama floor glow
    final _Projected floorCenter = view.project(const _Vec3(0, 0.0, 0));
    final double poolR = (2.6 * floorCenter.scale).clamp(120.0, 520.0);
    final Rect floorPool =
        Rect.fromCenter(center: floorCenter.offset, width: poolR * 2.2, height: poolR * 1.15);
    canvas.drawOval(
      floorPool,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0x283A4152),
            Color(0x12222732),
            Color(0x00000000),
          ],
          stops: <double>[0.0, 0.55, 1.0],
        ).createShader(floorPool),
    );

    // Subtle depth-faded studio floor crosshairs & concentric rings
    final Paint gridPaint = Paint()
      ..color = const Color(0x0DFFFFFF)
      ..strokeWidth = 0.65;

    for (double i = -2; i <= 2; i += 1.0) {
      final _Projected a = view.project(_Vec3(i, 0, -2.6));
      final _Projected b = view.project(_Vec3(i, 0, 2.6));
      canvas.drawLine(a.offset, b.offset, gridPaint);

      final _Projected c = view.project(_Vec3(-2.6, 0, i));
      final _Projected d = view.project(_Vec3(2.6, 0, i));
      canvas.drawLine(c.offset, d.offset, gridPaint);
    }

    for (final ({double r, double alpha}) spec in const [
      (r: 1.25, alpha: 0.14),
      (r: 2.15, alpha: 0.22),
    ]) {
      final Path ring = Path();
      for (int i = 0; i <= 48; i++) {
        final double ang = (i / 48) * math.pi * 2;
        final Offset p = view
            .project(_Vec3(math.cos(ang) * spec.r, 0.0, math.sin(ang) * spec.r))
            .offset;
        if (i == 0) {
          ring.moveTo(p.dx, p.dy);
        } else {
          ring.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        ring,
        Paint()
          ..color = Color.fromARGB((spec.alpha * 255).round(), 255, 255, 255)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    // Warm key spotlight pool under hero subject
    final _Projected heroFloor = view.project(_Vec3(subjPos.x, 0.008, subjPos.z));
    final double spotR = (0.85 * heroFloor.scale).clamp(32.0, 170.0);
    final Rect spotRect =
        Rect.fromCenter(center: heroFloor.offset, width: spotR * 2.2, height: spotR * 1.05);
    canvas.drawOval(
      spotRect,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0x2EF5A623),
            Color(0x0CF5A623),
            Color(0x00000000),
          ],
          stops: <double>[0.0, 0.55, 1.0],
        ).createShader(spotRect),
    );

    // Subtle glossy floor reflection silhouette beneath subject
    if (preset != Stage3DViewPreset.top && preset != Stage3DViewPreset.lensPov) {
      final _Projected reflPt = view.project(_Vec3(subjPos.x, 0.005, subjPos.z));
      final double rw = (0.28 * reflPt.scale).clamp(12.0, 56.0);
      final double rh = (0.68 * reflPt.scale).clamp(24.0, 125.0);
      final Rect reflRect =
          Rect.fromCenter(center: reflPt.offset + Offset(0, rh * 0.42), width: rw * 1.6, height: rh);
      canvas.drawOval(
        reflRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0x20E8ECF4),
              Color(0x00000000),
            ],
          ).createShader(reflRect),
      );
    }

    // Soft ambient occlusion contact shadows under subject & camera rig
    void drawShadow(_Vec3 world, double radius, double alpha) {
      final _Projected s = view.project(_Vec3(world.x, 0.01, world.z));
      final double rx = (radius * s.scale).clamp(12.0, 150.0);
      final double ry = rx * 0.42;
      final Rect oval =
          Rect.fromCenter(center: s.offset, width: rx * 2, height: ry * 2);
      canvas.drawOval(
        oval,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              Color.fromARGB((alpha * 255).round(), 0, 0, 0),
              Color.fromARGB((alpha * 90).round(), 0, 0, 0),
              const Color(0x00000000),
            ],
            stops: const <double>[0.0, 0.55, 1.0],
          ).createShader(oval),
      );
    }

    drawShadow(subjPos, shot.occasion == OccasionCategory.carBikeRollers ? 1.15 : 0.44, 0.78);
    if (preset != Stage3DViewPreset.lensPov) {
      drawShadow(camPos, 0.36, 0.52);
    }
  }

  void _drawFloorTrajectoryRibbon(
    Canvas canvas,
    _ViewCamera view,
    double t,
  ) {
    const int samples = 40;
    final Path ghost = Path();
    final Path active = Path();

    for (int i = 0; i <= samples; i++) {
      final double u = i / samples;
      final _Vec3 pt = _toWorld(
        kinematics.cameraTopPath.evaluate(u),
        kinematics.cameraSidePath.evaluate(u),
      );
      final Offset s = view.project(pt).offset;
      if (i == 0) {
        ghost.moveTo(s.dx, s.dy);
        active.moveTo(s.dx, s.dy);
      } else {
        ghost.lineTo(s.dx, s.dy);
        if (u <= t) active.lineTo(s.dx, s.dy);
      }
    }

    canvas.drawPath(
      ghost,
      Paint()
        ..color = const Color(0x26FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    // Soft glowing outer amber halo ribbon
    canvas.drawPath(
      active,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      active,
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6
        ..strokeCap = StrokeCap.round,
    );

    // 3 animated traveling directional pulse dots showing move direction & pace
    for (int k = 0; k < 3; k++) {
      final double u = (t + k * 0.33) % 1.0;
      final double uNext = (u + 0.03).clamp(0.0, 1.0);
      final _Projected p0 = view.project(
        _toWorld(
          kinematics.cameraTopPath.evaluate(u),
          kinematics.cameraSidePath.evaluate(u),
        ),
      );
      final _Projected p1 = view.project(
        _toWorld(
          kinematics.cameraTopPath.evaluate(uNext),
          kinematics.cameraSidePath.evaluate(uNext),
        ),
      );
      final Offset dir = p1.offset - p0.offset;
      final double len = dir.distance;
      final double dotR = (3.4 + (k == 0 ? 1.6 : 0.0)).clamp(2.5, 6.0);
      canvas.drawCircle(
        p0.offset,
        dotR * 2.1,
        Paint()..color = CinemaColors.cinemaAmber.withValues(alpha: 0.24),
      );
      if (len > 1.5) {
        final Offset unit = dir / len;
        final Offset perp = Offset(-unit.dy, unit.dx);
        final Path chevron = Path()
          ..moveTo(p0.offset.dx + unit.dx * 5.0, p0.offset.dy + unit.dy * 5.0)
          ..lineTo(
            p0.offset.dx - unit.dx * 3.5 + perp.dx * 4.2,
            p0.offset.dy - unit.dy * 3.5 + perp.dy * 4.2,
          )
          ..lineTo(
            p0.offset.dx - unit.dx * 3.5 - perp.dx * 4.2,
            p0.offset.dy - unit.dy * 3.5 - perp.dy * 4.2,
          )
          ..close();
        canvas.drawPath(chevron, Paint()..color = const Color(0xFFFFE6B3));
      } else {
        canvas.drawCircle(p0.offset, dotR, Paint()..color = const Color(0xFFFFE6B3));
      }
    }
  }

  void _drawGhostMotionRibbon(Canvas canvas, _ViewCamera view, double t) {
    final double yawWave = math.sin(t * math.pi * 2) * 0.25;
    final Path curve = Path();
    for (int i = 0; i <= 24; i++) {
      final double u = i / 24;
      final Offset p = view
          .project(_Vec3((u - 0.5) * 2.1 + yawWave, 0.85 + math.sin(u * math.pi) * 0.14, 0))
          .offset;
      if (i == 0) {
        curve.moveTo(p.dx, p.dy);
      } else {
        curve.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      curve,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10.0
        ..strokeCap = StrokeCap.round
        ..blendMode = screenGlow ? BlendMode.screen : BlendMode.srcOver,
    );
  }

  void _enqueueHumanoid(
    List<_DrawItem> queue,
    _ViewCamera view, {
    required _Vec3 basePos,
    required _Vec3 lookAt,
    required double t,
    required bool isOperator,
    required bool isWalking,
    required double crouchFactor,
    bool tintWarm = false,
  }) {
    final double stride = t * math.pi * 4.0;
    final double swing = isWalking ? math.sin(stride) * 0.24 : 0.03;
    final double bob = isWalking
        ? math.sin(stride).abs() * 0.035
        : math.sin(t * math.pi * 2) * 0.012;
    final double drop = crouchFactor * 0.34;

    final double heading = math.atan2(
      lookAt.x - basePos.x,
      lookAt.z - basePos.z,
    );
    final _Vec3 right = _Vec3(math.cos(heading), 0, -math.sin(heading));
    final _Vec3 fwd = _Vec3(math.sin(heading), 0, math.cos(heading));

    _Vec3 loc(double r, double h, double f) =>
        basePos + right * r + _Vec3(0, math.max(0.03, h + bob - drop * (h / 1.4)), 0) + fwd * f;

    final _Vec3 chest = loc(0, 1.32, isOperator ? 0.06 : 0);
    final _Vec3 neck = loc(0, 1.46, isOperator ? 0.08 : 0);
    final _Vec3 head = loc(0, 1.64, isOperator ? 0.10 : 0);

    final _Vec3 lSh = loc(-0.22, 1.35, 0);
    final _Vec3 rSh = loc(0.22, 1.35, 0);
    final _Vec3 lEl = isOperator
        ? loc(-0.22, 1.16, 0.24)
        : loc(-0.27, 1.04, -swing * 0.65);
    final _Vec3 rEl = isOperator
        ? loc(0.22, 1.16, 0.24)
        : loc(0.27, 1.04, swing * 0.65);
    final _Vec3 lHn = isOperator
        ? loc(-0.14, 1.24, 0.44)
        : loc(-0.25, 0.78, -swing * 1.1);
    final _Vec3 rHn = isOperator
        ? loc(0.14, 1.24, 0.44)
        : loc(0.25, 0.78, swing * 1.1);

    final _Vec3 lHp = loc(-0.11, 0.86, 0);
    final _Vec3 rHp = loc(0.11, 0.86, 0);
    final _Vec3 lKn = loc(-0.12, 0.45, swing * 0.85 + crouchFactor * 0.18);
    final _Vec3 rKn = loc(0.12, 0.45, -swing * 0.85 + crouchFactor * 0.18);
    final _Vec3 lFt = _Vec3(basePos.x - right.x * 0.12 + fwd.x * (swing * 1.1), 0.04, basePos.z - right.z * 0.12 + fwd.z * (swing * 1.1));
    final _Vec3 rFt = _Vec3(basePos.x + right.x * 0.12 - fwd.x * (swing * 1.1), 0.04, basePos.z + right.z * 0.12 - fwd.z * (swing * 1.1));

    final BlendMode mode = (isCameraGhost && screenGlow)
        ? BlendMode.screen
        : BlendMode.srcOver;

    final double lit = (fwd.dot(_keyLight) * 0.5 + 0.5).clamp(0.0, 1.0);
    final Color hiColor = isCameraGhost
        ? (screenGlow ? const Color(0xDDFFF0CF) : const Color(0xCCF5F7FC))
        : isOperator
            ? Color.lerp(const Color(0xFF3E4452), const Color(0xFF60687C), lit)!
            : tintWarm
                ? Color.lerp(const Color(0xFFD9BCA8), const Color(0xFFFFF0E6), lit)!
                : Color.lerp(const Color(0xFFD7DCE6), const Color(0xFFFFFFFF), lit)!;
    final Color midColor = isCameraGhost
        ? (screenGlow ? const Color(0xAAF5C878) : const Color(0x99CED3DF))
        : isOperator
            ? Color.lerp(const Color(0xFF232731), const Color(0xFF363C4A), lit)!
            : tintWarm
                ? Color.lerp(const Color(0xFF9F8271), const Color(0xFFD8B8A4), lit)!
                : Color.lerp(const Color(0xFF969DB0), const Color(0xFFD2D8E6), lit)!;
    final Color shColor = isCameraGhost
        ? const Color(0x55757D91)
        : isOperator
            ? const Color(0xFF14161C)
            : tintWarm
                ? const Color(0xFF5E4A40)
                : const Color(0xFF494F60);

    // Volumetric tapered 3D capsule limb with cylindrical 3-stop shading
    void addTaperedLimb(
      _Vec3 a,
      _Vec3 b,
      double startRadius,
      double endRadius, {
      bool dimSide = false,
    }) {
      final _Projected pa = view.project(a);
      final _Projected pb = view.project(b);
      final double depth = (pa.depth + pb.depth) * 0.5;
      final double rA = (startRadius * pa.scale).clamp(2.2, 34.0);
      final double rB = (endRadius * pb.scale).clamp(2.0, 28.0);
      final Color hi = dimSide ? Color.lerp(midColor, hiColor, 0.55)! : hiColor;
      final Color mid = dimSide ? Color.lerp(shColor, midColor, 0.68)! : midColor;

      queue.add(
        _DrawItem(depth, (canvas) {
          final Offset seg = pb.offset - pa.offset;
          final double segLen = seg.distance;
          if (segLen < 0.5) {
            canvas.drawCircle(
              pa.offset,
              rA,
              Paint()
                ..color = mid
                ..blendMode = mode,
            );
            return;
          }
          final Offset unit = seg / segLen;
          final Offset perp = Offset(-unit.dy, unit.dx);
          final Offset p1 = pa.offset + perp * rA;
          final Offset p2 = pa.offset - perp * rA;
          final Offset p3 = pb.offset - perp * rB;
          final Offset p4 = pb.offset + perp * rB;

          final Path hull = Path()
            ..moveTo(p1.dx, p1.dy)
            ..lineTo(p4.dx, p4.dy)
            ..lineTo(p3.dx, p3.dy)
            ..lineTo(p2.dx, p2.dy)
            ..close();

          final Paint fillPaint = Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[hi, mid, shColor],
              stops: const <double>[0.0, 0.52, 1.0],
            ).createShader(Rect.fromPoints(pa.offset - perp * rA, pb.offset + perp * rB))
            ..blendMode = mode;

          canvas.drawPath(hull, fillPaint);
          // Spherical joint caps for seamless clay/mannequin articulation
          canvas.drawCircle(pa.offset, rA, Paint()..color = hi..blendMode = mode);
          canvas.drawCircle(pb.offset, rB, Paint()..color = mid..blendMode = mode);
          // Crisp subtle rim highlight along upper edge
          canvas.drawLine(
            p1,
            p4,
            Paint()
              ..color = (isOperator
                      ? CinemaColors.cinemaAmber
                      : CinemaColors.crispOffWhite)
                  .withValues(alpha: isOperator ? 0.24 : 0.30)
              ..strokeWidth = 1.0,
          );
        }),
      );
    }

    // Legs (sculpted thighs + tapered calves)
    addTaperedLimb(lHp, lKn, 0.088, 0.068, dimSide: true);
    addTaperedLimb(lKn, lFt, 0.066, 0.048, dimSide: true);
    addTaperedLimb(rHp, rKn, 0.088, 0.068);
    addTaperedLimb(rKn, rFt, 0.066, 0.048);

    // Arms (sculpted shoulders + tapered forearms)
    addTaperedLimb(lSh, lEl, 0.064, 0.050, dimSide: true);
    addTaperedLimb(lEl, lHn, 0.049, 0.036, dimSide: true);
    addTaperedLimb(rSh, rEl, 0.064, 0.050);
    addTaperedLimb(rEl, rHn, 0.049, 0.036);

    // Contoured 3D jacket/torso with rounded shoulders & waist taper
    final _Projected pLSh = view.project(lSh);
    final _Projected pRSh = view.project(rSh);
    final _Projected pLHp = view.project(lHp);
    final _Projected pRHp = view.project(rHp);
    final _Projected pChest = view.project(chest);
    final double torsoDepth =
        (pLSh.depth + pRSh.depth + pLHp.depth + pRHp.depth) * 0.25;
    queue.add(
      _DrawItem(torsoDepth, (canvas) {
        final Offset waistL = Offset.lerp(pLSh.offset, pLHp.offset, 0.62)! +
            Offset((pRHp.offset.dx - pLHp.offset.dx) * 0.06, 0);
        final Offset waistR = Offset.lerp(pRSh.offset, pRHp.offset, 0.62)! -
            Offset((pRHp.offset.dx - pLHp.offset.dx) * 0.06, 0);
        final Path torso = Path()
          ..moveTo(pLSh.offset.dx, pLSh.offset.dy)
          ..quadraticBezierTo(
            pChest.offset.dx,
            pChest.offset.dy - (pRSh.offset - pLSh.offset).distance * 0.24,
            pRSh.offset.dx,
            pRSh.offset.dy,
          )
          ..quadraticBezierTo(
            waistR.dx,
            waistR.dy,
            pRHp.offset.dx,
            pRHp.offset.dy,
          )
          ..lineTo(pLHp.offset.dx, pLHp.offset.dy)
          ..quadraticBezierTo(
            waistL.dx,
            waistL.dy,
            pLSh.offset.dx,
            pLSh.offset.dy,
          )
          ..close();

        final Rect bounds = torso.getBounds();
        canvas.drawPath(
          torso,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[hiColor, midColor, shColor],
              stops: const <double>[0.0, 0.48, 1.0],
            ).createShader(bounds)
            ..blendMode = mode,
        );
        canvas.drawPath(
          torso,
          Paint()
            ..color = isOperator
                ? CinemaColors.cinemaAmber.withValues(alpha: 0.48)
                : CinemaColors.crispOffWhite.withValues(alpha: 0.34)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }),
    );

    // Sculpted neck + lit 3D head + soft translucent volumetric gaze cone
    addTaperedLimb(chest, neck, 0.062, 0.056);
    final _Projected pHead = view.project(head);
    final _Projected pGazeL = view.project(head + fwd * 0.85 - right * 0.26);
    final _Projected pGazeR = view.project(head + fwd * 0.85 + right * 0.26);
    final _Projected pGazeEnd = view.project(head + fwd * 0.85);
    final double headR = (0.172 * pHead.scale).clamp(8.5, 64.0);
    queue.add(
      _DrawItem(pHead.depth - 0.04, (canvas) {
        if (!isOperator) {
          final Path gazeCone = Path()
            ..moveTo(pHead.offset.dx, pHead.offset.dy)
            ..lineTo(pGazeL.offset.dx, pGazeL.offset.dy)
            ..lineTo(pGazeR.offset.dx, pGazeR.offset.dy)
            ..close();
          canvas.drawPath(
            gazeCone,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[
                  CinemaColors.cinemaAmber.withValues(alpha: isCameraGhost ? 0.20 : 0.30),
                  const Color(0x00F5A623),
                ],
              ).createShader(Rect.fromPoints(pHead.offset, pGazeEnd.offset))
              ..blendMode = mode,
          );
        }

        final Rect r = Rect.fromCircle(center: pHead.offset, radius: headR);
        canvas.drawCircle(
          pHead.offset,
          headR,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.34, -0.38),
              radius: 0.96,
              colors: isOperator
                  ? const <Color>[Color(0xFF70778C), Color(0xFF2B303C), Color(0xFF14161D)]
                  : isCameraGhost
                      ? const <Color>[Color(0xFFFFFFFF), Color(0xCCF5C878), Color(0x55F5A623)]
                      : const <Color>[
                          Color(0xFFFFFFFF),
                          Color(0xFFDCE1EC),
                          Color(0xFF5D6477),
                        ],
              stops: const <double>[0.0, 0.56, 1.0],
            ).createShader(r)
            ..blendMode = mode,
        );
        // Subtle studio specular highlight dot
        canvas.drawCircle(
          pHead.offset + Offset(-headR * 0.32, -headR * 0.34),
          headR * 0.16,
          Paint()..color = const Color(0x77FFFFFF),
        );
        if (!isOperator) {
          final _Projected pNose = view.project(head + fwd * 0.17);
          canvas.drawCircle(
            pNose.offset,
            headR * 0.22,
            Paint()..color = CinemaColors.cinemaAmber,
          );
        }
      }),
    );

    // Subtle ankle/shoe caps
    final _Projected pLFt = view.project(lFt);
    final _Projected pRFt = view.project(rFt);
    queue.add(
      _DrawItem(pLFt.depth, (canvas) {
        canvas.drawCircle(
          pLFt.offset,
          (0.08 * pLFt.scale).clamp(2.5, 16),
          Paint()
            ..color = isOperator
                ? CinemaColors.cinemaAmber.withValues(alpha: 0.6)
                : shColor,
        );
      }),
    );
    queue.add(
      _DrawItem(pRFt.depth, (canvas) {
        canvas.drawCircle(
          pRFt.offset,
          (0.08 * pRFt.scale).clamp(2.5, 16),
          Paint()
            ..color = isOperator
                ? CinemaColors.cinemaAmber.withValues(alpha: 0.6)
                : midColor,
        );
      }),
    );
  }

  void _enqueueSportsCar(
    List<_DrawItem> queue,
    _ViewCamera view,
    _Vec3 center,
    _Vec3 lookAt,
  ) {
    final double heading = math.atan2(lookAt.x - center.x, lookAt.z - center.z);
    final _Vec3 r = _Vec3(math.cos(heading), 0, -math.sin(heading));
    final _Vec3 f = _Vec3(math.sin(heading), 0, math.cos(heading));
    _Vec3 p(double x, double y, double z) =>
        center + r * x + _Vec3(0, y, 0) + f * z;

    final _Vec3 fl = p(-0.62, 0.28, 1.25);
    final _Vec3 fr = p(0.62, 0.28, 1.25);
    final _Vec3 rl = p(-0.64, 0.34, -1.25);
    final _Vec3 rr = p(0.64, 0.34, -1.25);
    final _Vec3 cfl = p(-0.48, 0.78, 0.26);
    final _Vec3 cfr = p(0.48, 0.78, 0.26);
    final _Vec3 crl = p(-0.48, 0.76, -0.68);
    final _Vec3 crr = p(0.48, 0.76, -0.68);

    final double depth = view.project(center).depth;
    queue.add(
      _DrawItem(depth, (canvas) {
        void drawQuad(_Vec3 a, _Vec3 b, _Vec3 c, _Vec3 d, Color fill, Color stroke) {
          final Path path = Path()
            ..moveTo(view.project(a).offset.dx, view.project(a).offset.dy)
            ..lineTo(view.project(b).offset.dx, view.project(b).offset.dy)
            ..lineTo(view.project(c).offset.dx, view.project(c).offset.dy)
            ..lineTo(view.project(d).offset.dx, view.project(d).offset.dy)
            ..close();
          canvas.drawPath(path, Paint()..color = fill);
          canvas.drawPath(
            path,
            Paint()
              ..color = stroke
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.1,
          );
        }

        // Sleek sculpted metallic coupe silhouette with glossy glass sheen
        drawQuad(fl, fr, rr, rl, const Color(0xFF282E3A), const Color(0x55FFFFFF));
        drawQuad(cfl, cfr, crr, crl, const Color(0xFF475063), const Color(0x66FFFFFF));
        drawQuad(fl, fr, cfr, cfl, const Color(0xFF1A2838), const Color(0x88CBE8FF));
        drawQuad(rl, rr, crr, crl, const Color(0xFF222732), const Color(0x44FFFFFF));

        // Glowing crimson LED taillight strip
        final _Projected tl = view.project(p(-0.46, 0.34, -1.26));
        final _Projected tr = view.project(p(0.46, 0.34, -1.26));
        canvas.drawLine(
          tl.offset,
          tr.offset,
          Paint()
            ..color = const Color(0x66E53935)
            ..strokeWidth = 7.0
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          tl.offset,
          tr.offset,
          Paint()
            ..color = const Color(0xFFFF5252)
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );

        // Volumetric LED headlight floor beams
        for (final double side in const <double>[-0.44, 0.44]) {
          final _Vec3 lamp = p(side, 0.30, 1.28);
          final _Projected lp = view.project(lamp);
          final _Projected bl = view.project(p(side - 0.16, 0.02, 2.35));
          final _Projected br = view.project(p(side + 0.16, 0.02, 2.35));
          final Path beam = Path()
            ..moveTo(lp.offset.dx, lp.offset.dy)
            ..lineTo(bl.offset.dx, bl.offset.dy)
            ..lineTo(br.offset.dx, br.offset.dy)
            ..close();
          canvas.drawPath(
            beam,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  CinemaColors.cinemaAmber.withValues(alpha: 0.32),
                  const Color(0x00F5A623),
                ],
              ).createShader(beam.getBounds()),
          );
          final double lr = (0.09 * lp.scale).clamp(3.0, 22.0);
          canvas.drawCircle(
            lp.offset,
            lr * 2.2,
            Paint()..color = CinemaColors.cinemaAmber.withValues(alpha: 0.28),
          );
          canvas.drawCircle(
            lp.offset,
            lr * 0.72,
            Paint()..color = const Color(0xFFFFF4D6),
          );
        }
      }),
    );
  }

  void _enqueueCafeTable(List<_DrawItem> queue, _ViewCamera view, _Vec3 center) {
    final _Projected top = view.project(center + const _Vec3(0, 0.72, 0));
    final _Projected base = view.project(center);
    final double rx = (0.42 * top.scale).clamp(16.0, 88.0);
    final double t = playbackAnimation.value;
    queue.add(
      _DrawItem(top.depth, (canvas) {
        canvas.drawLine(
          base.offset,
          top.offset,
          Paint()
            ..color = const Color(0xFF565B6B)
            ..strokeWidth = 4.5
            ..strokeCap = StrokeCap.round,
        );
        final Rect tableRect =
            Rect.fromCenter(center: top.offset, width: rx * 2, height: rx * 0.74);
        canvas.drawOval(
          tableRect,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.25, -0.35),
              colors: <Color>[Color(0xFF473C33), Color(0xFF1E1A17)],
            ).createShader(tableRect),
        );
        canvas.drawOval(
          tableRect,
          Paint()
            ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.42)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        // Sculpted ceramic cup
        final Offset cupCenter = top.offset + Offset(0, -rx * 0.08);
        final double cupR = (rx * 0.16).clamp(3.8, 12.0);
        canvas.drawCircle(cupCenter, cupR, Paint()..color = CinemaColors.crispOffWhite);
        canvas.drawCircle(
          cupCenter,
          cupR * 0.66,
          Paint()..color = const Color(0xFF4B2E1E),
        );
        // Animated rising steam wisps
        for (int s = 0; s < 2; s++) {
          final double phase = (t + s * 0.5) % 1.0;
          final double rise = phase * cupR * 3.4;
          final double alpha = (math.sin(phase * math.pi) * 0.42).clamp(0.0, 0.42);
          final double sway = math.sin(phase * math.pi * 2 + s) * cupR * 0.55;
          canvas.drawCircle(
            cupCenter + Offset(sway, -cupR - rise),
            cupR * (0.45 + phase * 0.45),
            Paint()..color = Color.fromARGB((alpha * 255).round(), 255, 245, 232),
          );
        }
      }),
    );
  }

  void _enqueueCinemaRig(
    List<_DrawItem> queue,
    _ViewCamera view,
    _Vec3 camPos,
    _Vec3 aimPos,
  ) {
    final _Vec3 dir = (aimPos - camPos).normalized();
    final _Vec3 right = const _Vec3(0, 1, 0).cross(dir).normalized();
    final _Vec3 up = dir.cross(right).normalized();

    const double frustumLen = 1.05;
    const double halfW = 0.40;
    const double halfH = 0.24;
    final _Vec3 farCenter = camPos + dir * frustumLen;

    final List<_Projected> corners = <_Projected>[
      view.project(farCenter - right * halfW + up * halfH),
      view.project(farCenter + right * halfW + up * halfH),
      view.project(farCenter + right * halfW - up * halfH),
      view.project(farCenter - right * halfW - up * halfH),
    ];
    final _Projected pCam = view.project(camPos);

    queue.add(
      _DrawItem(pCam.depth - 0.06, (canvas) {
        final Paint coneFill = Paint()
          ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.11);
        final Paint edgePaint = Paint()
          ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.62)
          ..strokeWidth = 1.1;

        for (int i = 0; i < 4; i++) {
          final a = corners[i];
          final b = corners[(i + 1) % 4];
          final Path tri = Path()
            ..moveTo(pCam.offset.dx, pCam.offset.dy)
            ..lineTo(a.offset.dx, a.offset.dy)
            ..lineTo(b.offset.dx, b.offset.dy)
            ..close();
          canvas.drawPath(tri, coneFill);
          canvas.drawLine(pCam.offset, a.offset, edgePaint);
          canvas.drawLine(a.offset, b.offset, edgePaint);
        }

        // Extruded cinema camera body + matte box hood + glowing tally LED
        final double w = (0.30 * pCam.scale).clamp(15.0, 36.0);
        final double h = w * 0.68;
        final Rect bodyRect =
            Rect.fromCenter(center: pCam.offset, width: w, height: h);
        canvas.drawRRect(
          RRect.fromRectAndRadius(bodyRect, const Radius.circular(4.5)),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFFFFCF70), CinemaColors.cinemaAmber, Color(0xFFC47A0A)],
            ).createShader(bodyRect),
        );
        // Matte-box lens hood collar
        final Offset hoodCenter = pCam.offset + Offset(-w * 0.08, 0);
        canvas.drawCircle(
          hoodCenter,
          (h * 0.36).clamp(4.0, 10.5),
          Paint()..color = const Color(0xFF1A1D24),
        );
        canvas.drawCircle(
          hoodCenter,
          (h * 0.24).clamp(2.8, 7.5),
          Paint()
            ..color = const Color(0xFF7CD4FF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        // Tally red micro-LED with soft bloom
        final Offset tally = pCam.offset + Offset(w * 0.30, -h * 0.22);
        canvas.drawCircle(
          tally,
          (w * 0.18).clamp(3.2, 7.0),
          Paint()..color = CinemaColors.tallyRed.withValues(alpha: 0.32),
        );
        canvas.drawCircle(
          tally,
          (w * 0.09).clamp(1.8, 4.0),
          Paint()..color = CinemaColors.tallyRed,
        );
      }),
    );
  }

  @override
  bool shouldRepaint(covariant _Volumetric3DPainter oldDelegate) {
    return oldDelegate.shot != shot ||
        oldDelegate.kinematics != kinematics ||
        oldDelegate.preset != preset ||
        oldDelegate.isCameraGhost != isCameraGhost ||
        oldDelegate.screenGlow != screenGlow;
  }
}
