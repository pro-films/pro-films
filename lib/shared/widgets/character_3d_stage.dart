import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';

/// Compact immutable 3D vector for the pure-Dart perspective projection engine.
class _Vec3 {
  const _Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  _Vec3 operator +(_Vec3 o) => _Vec3(x + o.x, y + o.y, z + o.z);
  _Vec3 operator -(_Vec3 o) => _Vec3(x - o.x, y - o.y, z - o.z);
  _Vec3 operator *(double s) => _Vec3(x * s, y * s, z * s);

  double get length => math.sqrt(x * x + y * y + z * z);

  _Vec3 normalized() {
    final double l = length;
    return l < 1e-6 ? const _Vec3(0, 1, 0) : _Vec3(x / l, y / l, z / l);
  }
}

class _Projected {
  const _Projected(this.offset, this.depth, this.scale);
  final Offset offset;
  final double depth;
  final double scale;
}

/// Interactive **3D Character & Camera Blocking Studio** with true perspective
/// projection, volumetric lit articulated 3D human figure, gliding 3D cinema
/// camera rig + frustum pyramid, and **drag-to-orbit 360°** touch controls.
///
/// Zero `setState` calls: driven purely by `playbackAnimation` + orbit `ValueNotifier`.
class Character3DStage extends StatefulWidget {
  const Character3DStage({
    super.key,
    required this.shot,
    required this.playbackAnimation,
    this.interactive = true,
  });

  final ShotSpec shot;
  final Animation<double> playbackAnimation;
  final bool interactive;

  @override
  State<Character3DStage> createState() => _Character3DStageState();
}

class _Character3DStageState extends State<Character3DStage> {
  final ValueNotifier<({double yaw, double pitch})> _orbitNotifier =
      ValueNotifier<({double yaw, double pitch})>((yaw: 0.42, pitch: 0.34));

  @override
  void dispose() {
    _orbitNotifier.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final current = _orbitNotifier.value;
    _orbitNotifier.value = (
      yaw: current.yaw + details.delta.dx * 0.011,
      pitch: (current.pitch + details.delta.dy * 0.008).clamp(0.08, 1.15),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ShotBlockingKinematics kinematics = widget.shot.customKinematics ??
        CinemaLibrary.movementByType(widget.shot.movementType).defaultKinematics;

    final Widget canvas = RepaintBoundary(
      child: CustomPaint(
        painter: _Character3DPainter(
          kinematics: kinematics,
          movementType: widget.shot.movementType,
          playbackAnimation: widget.playbackAnimation,
          orbitNotifier: _orbitNotifier,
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
      onPanUpdate: _onPanUpdate,
      child: canvas,
    );
  }
}

/// Softly blurred **3D Motion Guide Ghost** overlaid directly onto the live
/// camera viewfinder so operators feel exactly how the subject and camera move
/// in 3D space — never bare wireframe lines.
class Blurred3DCameraGhostOverlay extends StatelessWidget {
  const Blurred3DCameraGhostOverlay({
    super.key,
    required this.shot,
    required this.animation,
    required this.opacity,
    required this.blurSigma,
  });

  final ShotSpec shot;
  final Animation<double> animation;
  final double opacity;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    if (opacity <= 0.01) return const SizedBox.shrink();

    final ShotBlockingKinematics kinematics = shot.customKinematics ??
        CinemaLibrary.movementByType(shot.movementType).defaultKinematics;

    return IgnorePointer(
      child: RepaintBoundary(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: blurSigma.clamp(0.0, 18.0),
              sigmaY: blurSigma.clamp(0.0, 18.0),
              tileMode: TileMode.decal,
            ),
            child: CustomPaint(
              painter: _Character3DPainter(
                kinematics: kinematics,
                movementType: shot.movementType,
                playbackAnimation: animation,
                orbitNotifier: null,
                isCameraGhost: true,
                repaintListenable: animation,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _Character3DPainter extends CustomPainter {
  _Character3DPainter({
    required this.kinematics,
    required this.movementType,
    required this.playbackAnimation,
    required this.orbitNotifier,
    required this.isCameraGhost,
    required Listenable repaintListenable,
  }) : super(repaint: repaintListenable);

  final ShotBlockingKinematics kinematics;
  final MovementType movementType;
  final Animation<double> playbackAnimation;
  final ValueNotifier<({double yaw, double pitch})>? orbitNotifier;
  final bool isCameraGhost;

  _Vec3 _toWorld(BlueprintPoint top, BlueprintPoint side) {
    // Center studio coordinates around origin (X: left/right, Y: height, Z: depth)
    final double x = (top.x - 0.5) * 2.9;
    final double z = (top.y - 0.45) * 3.1;
    final double y = (side.y - 0.08).clamp(0.0, 1.0) * 1.95;
    return _Vec3(x, y, z);
  }

  _Projected _project(
    _Vec3 world,
    Size size,
    double yaw,
    double pitch,
    double cameraDist,
  ) {
    // Rotate around Y (yaw)
    final double cy = math.cos(yaw);
    final double sy = math.sin(yaw);
    final double x1 = world.x * cy - world.z * sy;
    final double z1 = world.x * sy + world.z * cy;
    final double y1 = world.y - 0.82;

    // Rotate around X (pitch)
    final double cp = math.cos(pitch);
    final double sp = math.sin(pitch);
    final double y2 = y1 * cp - z1 * sp;
    final double z2 = y1 * sp + z1 * cp + cameraDist;

    final double safeZ = math.max(0.6, z2);
    final double focal = math.min(size.width, size.height) * 0.92;
    final double scale = focal / safeZ;
    final Offset offset = Offset(
      size.width * 0.5 + x1 * scale,
      size.height * (isCameraGhost ? 0.56 : 0.54) - y2 * scale,
    );
    return _Projected(offset, safeZ, scale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double t = playbackAnimation.value.clamp(0.0, 1.0);
    final double yaw = orbitNotifier != null
        ? orbitNotifier!.value.yaw
        : _ghostYawForMovement(t);
    final double pitch = orbitNotifier != null ? orbitNotifier!.value.pitch : 0.14;
    final double dist = isCameraGhost ? 3.55 : 4.35;

    if (!isCameraGhost) {
      _drawStudioBackdrop(canvas, size);
      _drawStudioFloor(canvas, size, yaw, pitch, dist);
    }

    final _Vec3 subjPos = _toWorld(
      kinematics.subjectTopPath.evaluate(t),
      kinematics.subjectSidePath.evaluate(t),
    );
    final _Vec3 gazeTarget = _toWorld(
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

    // Draw smooth glowing 3D trajectory ribbon
    _draw3DTrajectoryRibbon(canvas, size, yaw, pitch, dist, t);

    // Draw soft floor contact shadow underneath 3D character
    if (!isCameraGhost) {
      _drawContactShadow(canvas, size, yaw, pitch, dist, subjPos);
    }

    // Depth-sort character vs camera rig for realistic overlap
    final double subjDepth = _project(subjPos, size, yaw, pitch, dist).depth;
    final double camDepth = _project(camPos, size, yaw, pitch, dist).depth;

    if (camDepth > subjDepth) {
      if (!isCameraGhost) {
        _draw3DCameraAndFrustum(canvas, size, yaw, pitch, dist, camPos, aimPos);
      }
      _draw3DCharacter(canvas, size, yaw, pitch, dist, subjPos, gazeTarget, t);
    } else {
      _draw3DCharacter(canvas, size, yaw, pitch, dist, subjPos, gazeTarget, t);
      if (!isCameraGhost) {
        _draw3DCameraAndFrustum(canvas, size, yaw, pitch, dist, camPos, aimPos);
      }
    }
  }

  double _ghostYawForMovement(double t) {
    final double eased = Curves.easeInOutSine.transform(t);
    return switch (movementType) {
      MovementType.parallaxOrbit180 => (eased - 0.5) * 1.45,
      MovementType.lowAngleTracking => -0.45 + eased * 0.90,
      MovementType.foregroundWipeReveal => -0.35 + eased * 0.70,
      MovementType.whipPanTransition => (eased - 0.5) * 1.25,
      MovementType.overheadFlatLayGlide => (eased - 0.5) * 0.55,
      _ => math.sin(eased * math.pi * 2) * 0.22,
    };
  }

  void _drawStudioBackdrop(Canvas canvas, Size size) {
    final Rect full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.0, -0.25),
          radius: 1.05,
          colors: <Color>[
            Color(0xFF1E2028),
            Color(0xFF0E0F14),
            Color(0xFF060608),
          ],
        ).createShader(full),
    );

    // Subtle warm volumetric overhead studio spotlight glow
    final Offset keyPos = Offset(size.width * 0.5, size.height * 0.14);
    canvas.drawCircle(
      keyPos,
      size.width * 0.58,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0x28F5A623),
            Color(0x00000000),
          ],
        ).createShader(Rect.fromCircle(center: keyPos, radius: size.width * 0.58)),
    );
  }

  void _drawStudioFloor(
    Canvas canvas,
    Size size,
    double yaw,
    double pitch,
    double dist,
  ) {
    // Soft radial studio disc stage
    final _Projected center = _project(const _Vec3(0, 0, 0), size, yaw, pitch, dist);
    final Paint ringPaint = Paint()
      ..color = const Color(0x16FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (final double radius in const <double>[0.9, 1.85]) {
      final Path circle = Path();
      for (int i = 0; i <= 40; i++) {
        final double a = (i / 40) * math.pi * 2;
        final _Projected pt = _project(
          _Vec3(math.cos(a) * radius, 0.0, math.sin(a) * radius),
          size,
          yaw,
          pitch,
          dist,
        );
        if (i == 0) {
          circle.moveTo(pt.offset.dx, pt.offset.dy);
        } else {
          circle.lineTo(pt.offset.dx, pt.offset.dy);
        }
      }
      if (radius == 1.85) {
        canvas.drawPath(
          circle,
          Paint()
            ..shader = RadialGradient(
              colors: const <Color>[
                Color(0x22FFFFFF),
                Color(0x09FFFFFF),
                Color(0x00000000),
              ],
            ).createShader(
              Rect.fromCircle(center: center.offset, radius: radius * center.scale),
            ),
        );
      }
      canvas.drawPath(circle, ringPaint);
    }
  }

  void _drawContactShadow(
    Canvas canvas,
    Size size,
    double yaw,
    double pitch,
    double dist,
    _Vec3 subjPos,
  ) {
    final _Projected floorCenter =
        _project(_Vec3(subjPos.x, 0.01, subjPos.z), size, yaw, pitch, dist);
    final double rx = 0.36 * floorCenter.scale;
    final double ry = rx * 0.42;
    canvas.drawOval(
      Rect.fromCenter(center: floorCenter.offset, width: rx * 2, height: ry * 2),
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0xAA000000), Color(0x00000000)],
        ).createShader(
          Rect.fromCenter(center: floorCenter.offset, width: rx * 2, height: ry * 2),
        ),
    );
  }

  void _draw3DTrajectoryRibbon(
    Canvas canvas,
    Size size,
    double yaw,
    double pitch,
    double dist,
    double t,
  ) {
    const int samples = 36;
    final Path fullPath = Path();
    final Path activePath = Path();

    for (int i = 0; i <= samples; i++) {
      final double u = i / samples;
      final _Vec3 p = _toWorld(
        kinematics.cameraTopPath.evaluate(u),
        kinematics.cameraSidePath.evaluate(u),
      );
      final Offset s = _project(p, size, yaw, pitch, dist).offset;
      if (i == 0) {
        fullPath.moveTo(s.dx, s.dy);
        activePath.moveTo(s.dx, s.dy);
      } else {
        fullPath.lineTo(s.dx, s.dy);
        if (u <= t) activePath.lineTo(s.dx, s.dy);
      }
    }

    // Soft translucent base ribbon
    canvas.drawPath(
      fullPath,
      Paint()
        ..color = isCameraGhost
            ? CinemaColors.cinemaAmber.withValues(alpha: 0.22)
            : const Color(0x28FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCameraGhost ? 6.0 : 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Glowing Cinema Amber active ribbon
    canvas.drawPath(
      activePath,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(
          alpha: isCameraGhost ? 0.65 : 0.92,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCameraGhost ? 7.5 : 3.6
        ..strokeCap = StrokeCap.round,
    );
  }

  void _draw3DCharacter(
    Canvas canvas,
    Size size,
    double yaw,
    double pitch,
    double dist,
    _Vec3 basePos,
    _Vec3 gazeTarget,
    double t,
  ) {
    final bool isWalking = movementType == MovementType.lowAngleTracking ||
        movementType == MovementType.dollyPushIn ||
        movementType == MovementType.slowPullBackReveal;
    final double stridePhase = t * math.pi * 4.0;
    final double swing = isWalking ? math.sin(stridePhase) * 0.24 : 0.04;
    final double bob = isWalking ? (math.sin(stridePhase).abs() * 0.04) : math.sin(t * math.pi * 2) * 0.015;

    final double heading = math.atan2(
      gazeTarget.x - basePos.x,
      gazeTarget.z - basePos.z,
    );
    final _Vec3 right = _Vec3(math.cos(heading), 0, -math.sin(heading));
    final _Vec3 forward = _Vec3(math.sin(heading), 0, math.cos(heading));

    _Vec3 local(double r, double h, double f) =>
        basePos + right * r + _Vec3(0, h + bob, 0) + forward * f;

    // Articulated skeletal landmarks (in meters, scaled visually)
    final _Vec3 pelvis = local(0, 0.86, 0);
    final _Vec3 chest = local(0, 1.30, 0);
    final _Vec3 neck = local(0, 1.44, 0);
    final _Vec3 head = local(0, 1.62, 0);

    final _Vec3 lShoulder = local(-0.22, 1.34, 0);
    final _Vec3 rShoulder = local(0.22, 1.34, 0);
    final _Vec3 lElbow = local(-0.26, 1.04, -swing * 0.7);
    final _Vec3 rElbow = local(0.26, 1.04, swing * 0.7);
    final _Vec3 lHand = local(-0.24, 0.78, -swing * 1.1);
    final _Vec3 rHand = local(0.24, 0.78, swing * 1.1);

    final _Vec3 lHip = local(-0.11, 0.84, 0);
    final _Vec3 rHip = local(0.11, 0.84, 0);
    final _Vec3 lKnee = local(-0.12, 0.44, swing * 0.85);
    final _Vec3 rKnee = local(0.12, 0.44, -swing * 0.85);
    final _Vec3 lFoot = local(-0.12, 0.04, swing * 1.25);
    final _Vec3 rFoot = local(0.12, 0.04, -swing * 1.25);

    void drawLimb(_Vec3 a, _Vec3 b, double thickness, Color baseColor) {
      final _Projected pa = _project(a, size, yaw, pitch, dist);
      final _Projected pb = _project(b, size, yaw, pitch, dist);
      final double avgScale = (pa.scale + pb.scale) * 0.5;
      final double strokeW = (thickness * avgScale).clamp(3.0, 64.0);

      // Volumetric shaded capsule via layered stroke (shadow core -> lit highlight -> rim)
      canvas.drawLine(
        pa.offset,
        pb.offset,
        Paint()
          ..color = baseColor
          ..strokeWidth = strokeW
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        pa.offset + Offset(-strokeW * 0.14, -strokeW * 0.08),
        pb.offset + Offset(-strokeW * 0.14, -strokeW * 0.08),
        Paint()
          ..color = CinemaColors.crispOffWhite.withValues(
            alpha: isCameraGhost ? 0.34 : 0.24,
          )
          ..strokeWidth = strokeW * 0.38
          ..strokeCap = StrokeCap.round,
      );
    }

    final Color bodyTone = isCameraGhost
        ? CinemaColors.crispOffWhite.withValues(alpha: 0.58)
        : const Color(0xFFD5D7DF);
    final Color backLimbTone = isCameraGhost
        ? CinemaColors.crispOffWhite.withValues(alpha: 0.42)
        : const Color(0xFF9EA2AF);

    // Legs
    drawLimb(lHip, lKnee, 0.15, backLimbTone);
    drawLimb(lKnee, lFoot, 0.125, backLimbTone);
    drawLimb(rHip, rKnee, 0.15, bodyTone);
    drawLimb(rKnee, rFoot, 0.125, bodyTone);

    // Back arm
    drawLimb(lShoulder, lElbow, 0.115, backLimbTone);
    drawLimb(lElbow, lHand, 0.095, backLimbTone);

    // Sculpted torso volume (pelvis -> chest)
    final _Projected pPelvis = _project(pelvis, size, yaw, pitch, dist);
    final _Projected pChest = _project(chest, size, yaw, pitch, dist);
    final double torsoW = 0.44 * pChest.scale;
    canvas.drawLine(
      pPelvis.offset,
      pChest.offset,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isCameraGhost
              ? const <Color>[Color(0xAAF7F7FA), Color(0x66F5A623)]
              : const <Color>[Color(0xFFF2F3F7), Color(0xFF8C909E)],
        ).createShader(
          Rect.fromPoints(pPelvis.offset, pChest.offset).inflate(torsoW * 0.6),
        )
        ..strokeWidth = torsoW.clamp(12.0, 96.0)
        ..strokeCap = StrokeCap.round,
    );

    // Neck & volumetric 3D head sphere with subtle directional visor
    drawLimb(chest, neck, 0.12, bodyTone);
    final _Projected pHead = _project(head, size, yaw, pitch, dist);
    final double headR = (0.165 * pHead.scale).clamp(8.0, 56.0);
    final Rect headRect = Rect.fromCircle(center: pHead.offset, radius: headR);
    canvas.drawCircle(
      pHead.offset,
      headR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.32, -0.36),
          radius: 0.92,
          colors: isCameraGhost
              ? const <Color>[Color(0xEEFFFFFF), Color(0x99F5A623)]
              : const <Color>[
                  Color(0xFFFFFFFF),
                  Color(0xFFD0D3DC),
                  Color(0xFF6B6E7A),
                ],
        ).createShader(headRect),
    );

    // Subtle Cinema Amber gaze indicator band showing where the character looks
    final _Projected pFace = _project(
      head + forward * 0.14,
      size,
      yaw,
      pitch,
      dist,
    );
    canvas.drawCircle(
      pFace.offset,
      headR * 0.24,
      Paint()..color = CinemaColors.cinemaAmber,
    );

    // Front arm
    drawLimb(rShoulder, rElbow, 0.115, bodyTone);
    drawLimb(rElbow, rHand, 0.095, bodyTone);
  }

  void _draw3DCameraAndFrustum(
    Canvas canvas,
    Size size,
    double yaw,
    double pitch,
    double dist,
    _Vec3 camPos,
    _Vec3 aimPos,
  ) {
    final _Vec3 dir = (aimPos - camPos).normalized();
    final _Vec3 worldUp = const _Vec3(0, 1, 0);
    final _Vec3 right = _Vec3(
      dir.y * worldUp.z - dir.z * worldUp.y,
      dir.z * worldUp.x - dir.x * worldUp.z,
      dir.x * worldUp.y - dir.y * worldUp.x,
    ).normalized();
    final _Vec3 up = _Vec3(
      right.y * dir.z - right.z * dir.y,
      right.z * dir.x - right.x * dir.z,
      right.x * dir.y - right.y * dir.x,
    ).normalized();

    const double frustumLen = 0.95;
    const double halfW = 0.36;
    const double halfH = 0.22;

    final _Vec3 farCenter = camPos + dir * frustumLen;
    final List<_Projected> corners = <_Projected>[
      _project(farCenter - right * halfW + up * halfH, size, yaw, pitch, dist),
      _project(farCenter + right * halfW + up * halfH, size, yaw, pitch, dist),
      _project(farCenter + right * halfW - up * halfH, size, yaw, pitch, dist),
      _project(farCenter - right * halfW - up * halfH, size, yaw, pitch, dist),
    ];
    final _Projected pCam = _project(camPos, size, yaw, pitch, dist);

    // Volumetric frustum glow cone faces
    final Paint coneFill = Paint()
      ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;
    final Paint edgePaint = Paint()
      ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.52)
      ..strokeWidth = 1.0;

    for (int i = 0; i < 4; i++) {
      final _Projected a = corners[i];
      final _Projected b = corners[(i + 1) % 4];
      final Path tri = Path()
        ..moveTo(pCam.offset.dx, pCam.offset.dy)
        ..lineTo(a.offset.dx, a.offset.dy)
        ..lineTo(b.offset.dx, b.offset.dy)
        ..close();
      canvas.drawPath(tri, coneFill);
      canvas.drawLine(pCam.offset, a.offset, edgePaint);
      canvas.drawLine(a.offset, b.offset, edgePaint);
    }

    // 3D Cinema Camera body
    final double bodyR = (0.14 * pCam.scale).clamp(7.0, 20.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: pCam.offset, width: bodyR * 1.9, height: bodyR * 1.3),
        const Radius.circular(4),
      ),
      Paint()..color = CinemaColors.cinemaAmber,
    );
    canvas.drawCircle(
      pCam.offset,
      bodyR * 0.34,
      Paint()..color = CinemaColors.oledBlack,
    );
  }

  @override
  bool shouldRepaint(covariant _Character3DPainter oldDelegate) {
    return oldDelegate.kinematics != kinematics ||
        oldDelegate.movementType != movementType ||
        oldDelegate.isCameraGhost != isCameraGhost;
  }
}
