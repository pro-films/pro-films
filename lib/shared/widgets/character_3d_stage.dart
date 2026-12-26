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
          sigmaX: blurSigma.clamp(0.0, 18.0),
          sigmaY: blurSigma.clamp(0.0, 18.0),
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
    // Subtle perspective grid lines
    final Paint gridPaint = Paint()
      ..color = const Color(0x11FFFFFF)
      ..strokeWidth = 0.7;

    for (double i = -3; i <= 3; i += 1.0) {
      final _Projected a = view.project(_Vec3(i, 0, -3.2));
      final _Projected b = view.project(_Vec3(i, 0, 3.2));
      canvas.drawLine(a.offset, b.offset, gridPaint);

      final _Projected c = view.project(_Vec3(-3.2, 0, i));
      final _Projected d = view.project(_Vec3(3.2, 0, i));
      canvas.drawLine(c.offset, d.offset, gridPaint);
    }

    // Concentric stage halo disc
    final Path ring = Path();
    for (int i = 0; i <= 44; i++) {
      final double ang = (i / 44) * math.pi * 2;
      final Offset p = view
          .project(_Vec3(math.cos(ang) * 2.1, 0.0, math.sin(ang) * 2.1))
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
        ..color = const Color(0x1BFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Contact shadows under subject & camera rig
    void drawShadow(_Vec3 world, double radius, double alpha) {
      final _Projected s = view.project(_Vec3(world.x, 0.01, world.z));
      final double rx = (radius * s.scale).clamp(10.0, 140.0);
      final double ry = rx * 0.44;
      final Rect oval =
          Rect.fromCenter(center: s.offset, width: rx * 2, height: ry * 2);
      canvas.drawOval(
        oval,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              Color.fromARGB((alpha * 255).round(), 0, 0, 0),
              const Color(0x00000000),
            ],
          ).createShader(oval),
      );
    }

    drawShadow(subjPos, shot.occasion == OccasionCategory.carBikeRollers ? 1.1 : 0.42, 0.72);
    if (preset != Stage3DViewPreset.lensPov) {
      drawShadow(camPos, 0.34, 0.45);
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
        ..color = const Color(0x28FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      active,
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );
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

    final double lit = (fwd.dot(_keyLight) * 0.5 + 0.5).clamp(0.0, 1.0);
    final Color primaryColor = isCameraGhost
        ? (screenGlow ? const Color(0xCCFFE4B0) : const Color(0xB8F2F3F7))
        : isOperator
            ? Color.lerp(const Color(0xFF282B33), const Color(0xFF454957), lit)!
            : tintWarm
                ? Color.lerp(const Color(0xFF9E8272), const Color(0xFFF3DDD0), lit)!
                : Color.lerp(const Color(0xFF8C92A4), const Color(0xFFF4F6FA), lit)!;
    final Color secondaryColor = isCameraGhost
        ? const Color(0x88CFD3DE)
        : isOperator
            ? const Color(0xFF1F2128)
            : tintWarm
                ? const Color(0xFF856B5E)
                : const Color(0xFF6B7182);

    void addLimb(_Vec3 a, _Vec3 b, double thickness, Color col) {
      final _Projected pa = view.project(a);
      final _Projected pb = view.project(b);
      final double depth = (pa.depth + pb.depth) * 0.5;
      final double w = (thickness * (pa.scale + pb.scale) * 0.5).clamp(3.0, 72.0);
      queue.add(
        _DrawItem(depth, (canvas) {
          canvas.drawLine(
            pa.offset,
            pb.offset,
            Paint()
              ..color = col
              ..strokeWidth = w
              ..strokeCap = StrokeCap.round
              ..blendMode = (isCameraGhost && screenGlow)
                  ? BlendMode.screen
                  : BlendMode.srcOver,
          );
          // Warm directional edge specular
          canvas.drawLine(
            pa.offset + Offset(-w * 0.14, -w * 0.08),
            pb.offset + Offset(-w * 0.14, -w * 0.08),
            Paint()
              ..color = (isOperator
                      ? CinemaColors.cinemaAmber
                      : CinemaColors.crispOffWhite)
                  .withValues(alpha: isOperator ? 0.22 : 0.26)
              ..strokeWidth = w * 0.28
              ..strokeCap = StrokeCap.round,
          );
        }),
      );
    }

    // Legs & sneakers
    addLimb(lHp, lKn, 0.155, secondaryColor);
    addLimb(lKn, lFt, 0.125, secondaryColor);
    addLimb(rHp, rKn, 0.155, primaryColor);
    addLimb(rKn, rFt, 0.125, primaryColor);

    // Arms
    addLimb(lSh, lEl, 0.115, secondaryColor);
    addLimb(lEl, lHn, 0.092, secondaryColor);
    addLimb(rSh, rEl, 0.115, primaryColor);
    addLimb(rEl, rHn, 0.092, primaryColor);

    // Anatomical tapered 3D ribcage/torso polygon
    final _Projected pLSh = view.project(lSh);
    final _Projected pRSh = view.project(rSh);
    final _Projected pLHp = view.project(lHp);
    final _Projected pRHp = view.project(rHp);
    final double torsoDepth =
        (pLSh.depth + pRSh.depth + pLHp.depth + pRHp.depth) * 0.25;
    queue.add(
      _DrawItem(torsoDepth, (canvas) {
        final Path torso = Path()
          ..moveTo(pLSh.offset.dx, pLSh.offset.dy)
          ..lineTo(pRSh.offset.dx, pRSh.offset.dy)
          ..lineTo(pRHp.offset.dx, pRHp.offset.dy)
          ..lineTo(pLHp.offset.dx, pLHp.offset.dy)
          ..close();
        canvas.drawPath(
          torso,
          Paint()
            ..color = primaryColor
            ..style = PaintingStyle.fill
            ..blendMode = (isCameraGhost && screenGlow)
                ? BlendMode.screen
                : BlendMode.srcOver,
        );
        canvas.drawPath(
          torso,
          Paint()
            ..color = isOperator
                ? CinemaColors.cinemaAmber.withValues(alpha: 0.40)
                : CinemaColors.crispOffWhite.withValues(alpha: 0.28)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }),
    );

    // Neck + sculpted lit 3D head + gaze cone
    addLimb(chest, neck, 0.125, primaryColor);
    final _Projected pHead = view.project(head);
    final _Projected pGaze = view.project(head + fwd * 0.72);
    final double headR = (0.168 * pHead.scale).clamp(8.0, 62.0);
    queue.add(
      _DrawItem(pHead.depth - 0.04, (canvas) {
        final Rect r = Rect.fromCircle(center: pHead.offset, radius: headR);
        canvas.drawCircle(
          pHead.offset,
          headR,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.32, -0.38),
              radius: 0.95,
              colors: isOperator
                  ? const <Color>[Color(0xFF565B6B), Color(0xFF1E2027)]
                  : isCameraGhost
                      ? const <Color>[Color(0xFFFFFFFF), Color(0xAAF5A623)]
                      : const <Color>[
                          Color(0xFFFFFFFF),
                          Color(0xFFD5D8E2),
                          Color(0xFF6B7080),
                        ],
            ).createShader(r)
            ..blendMode = (isCameraGhost && screenGlow)
                ? BlendMode.screen
                : BlendMode.srcOver,
        );
        if (!isOperator) {
          // Glowing amber gaze dot & subtle eyeline ray
          final _Projected pNose = view.project(head + fwd * 0.16);
          canvas.drawLine(
            pNose.offset,
            pGaze.offset,
            Paint()
              ..color = CinemaColors.cinemaAmber.withValues(
                alpha: isCameraGhost ? 0.35 : 0.48,
              )
              ..strokeWidth = 1.5,
          );
          canvas.drawCircle(
            pNose.offset,
            headR * 0.24,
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
          Paint()..color = isOperator ? CinemaColors.cinemaAmber.withValues(alpha: 0.6) : secondaryColor,
        );
      }),
    );
    queue.add(
      _DrawItem(pRFt.depth, (canvas) {
        canvas.drawCircle(
          pRFt.offset,
          (0.08 * pRFt.scale).clamp(2.5, 16),
          Paint()..color = isOperator ? CinemaColors.cinemaAmber.withValues(alpha: 0.6) : primaryColor,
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

        // Sleek sculpted metallic coupe silhouette
        drawQuad(fl, fr, rr, rl, const Color(0xFF2B303A), const Color(0x44FFFFFF));
        drawQuad(cfl, cfr, crr, crl, const Color(0xFF3E4552), const Color(0x55FFFFFF));
        drawQuad(fl, fr, cfr, cfl, const Color(0xFF1F2A35), const Color(0x66FFFFFF));
        drawQuad(rl, rr, crr, crl, const Color(0xFF242830), const Color(0x44FFFFFF));

        // Glowing LED headlights
        for (final _Vec3 lamp in <double>[-0.44, 0.44].map((x) => p(x, 0.30, 1.28))) {
          final _Projected lp = view.project(lamp);
          final double lr = (0.09 * lp.scale).clamp(3.0, 22.0);
          canvas.drawCircle(
            lp.offset,
            lr * 2.1,
            Paint()..color = CinemaColors.cinemaAmber.withValues(alpha: 0.24),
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
    queue.add(
      _DrawItem(top.depth, (canvas) {
        canvas.drawLine(
          base.offset,
          top.offset,
          Paint()
            ..color = const Color(0xFF4C4E5A)
            ..strokeWidth = 4.0,
        );
        canvas.drawOval(
          Rect.fromCenter(center: top.offset, width: rx * 2, height: rx * 0.72),
          Paint()..color = const Color(0xFF2A2622),
        );
        canvas.drawOval(
          Rect.fromCenter(center: top.offset, width: rx * 2, height: rx * 0.72),
          Paint()
            ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.36)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        // Tiny glowing coffee cup
        canvas.drawCircle(
          top.offset + Offset(0, -rx * 0.08),
          (rx * 0.16).clamp(3.5, 11.0),
          Paint()..color = CinemaColors.crispOffWhite,
        );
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

        final double w = (0.28 * pCam.scale).clamp(14.0, 34.0);
        final double h = w * 0.68;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pCam.offset, width: w, height: h),
            const Radius.circular(4),
          ),
          Paint()..color = CinemaColors.cinemaAmber,
        );
        // Tally red micro-LED
        canvas.drawCircle(
          pCam.offset + Offset(w * 0.28, -h * 0.22),
          (w * 0.09).clamp(1.8, 4.0),
          Paint()..color = CinemaColors.tallyRed,
        );
        // Lens barrel dot
        canvas.drawCircle(
          pCam.offset + Offset(-w * 0.08, 0),
          (h * 0.26).clamp(3.0, 8.0),
          Paint()..color = CinemaColors.oledBlack,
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
