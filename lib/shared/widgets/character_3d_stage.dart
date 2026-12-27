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

/// Complete articulated joint pose for a **realistic faceless anatomical 3D
/// mannequin** (*Magic Poser* / *Set.a.light 3D* aesthetic — zero face, zero
/// nose dot, zero gaze cone).
class _MannequinRig {
  const _MannequinRig({
    required this.pelvis,
    required this.waist,
    required this.chest,
    required this.neck,
    required this.head,
    required this.lSh,
    required this.rSh,
    required this.lEl,
    required this.rEl,
    required this.lHn,
    required this.rHn,
    required this.lHp,
    required this.rHp,
    required this.lKn,
    required this.rKn,
    required this.lFt,
    required this.rFt,
    required this.fwd,
    required this.right,
    this.headTilt = 0.0,
    this.hasGradCap = false,
    this.floatingCapPos,
    this.diplomaInRight = false,
    this.phonePos,
    this.cupPos,
  });

  final _Vec3 pelvis;
  final _Vec3 waist;
  final _Vec3 chest;
  final _Vec3 neck;
  final _Vec3 head;
  final _Vec3 lSh;
  final _Vec3 rSh;
  final _Vec3 lEl;
  final _Vec3 rEl;
  final _Vec3 lHn;
  final _Vec3 rHn;
  final _Vec3 lHp;
  final _Vec3 rHp;
  final _Vec3 lKn;
  final _Vec3 rKn;
  final _Vec3 lFt;
  final _Vec3 rFt;
  final _Vec3 fwd;
  final _Vec3 right;
  final double headTilt;
  final bool hasGradCap;
  final _Vec3? floatingCapPos;
  final bool diplomaInRight;
  final _Vec3? phonePos;
  final _Vec3? cupPos;
}

/// Volumetric Depth-Sorted **3D Character Studio** for cinema video blocking.
/// - Realistic **faceless anatomical 3D mannequins** (sculpted pelvis, 2-part
///   tapered torso, deltoids, elbows, knees, wedge feet, sculpted jaw/cranium
///   with ZERO eyes/nose/mouth).
/// - **Zero random walking:** feet stay 100% planted unless the subject or
///   camera operator actually travels across the studio floor, with leg stride
///   phase locked directly to cumulative floor distance traveled.
/// - **Video-studied choreography:** couples embrace, candle toast raises
///   glasses, café/matcha lifts ceramic cup, concert sways, canyon moto renders
///   a sculpted 3D sport motorcycle + leaning rider!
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
    (yaw: 0.54, pitch: 0.30, dist: 4.35),
  );
  double _baseDist = 4.35;

  @override
  void didUpdateWidget(covariant Character3DStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preset != widget.preset) {
      if (widget.preset == Stage3DViewPreset.top) {
        _orbitNotifier.value = (yaw: 0.0, pitch: 1.32, dist: 5.0);
      } else if (widget.preset == Stage3DViewPreset.orbit) {
        _orbitNotifier.value = (yaw: 0.54, pitch: 0.30, dist: 4.35);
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
    final double nextDist = (_baseDist / details.scale).clamp(2.4, 7.6);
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

/// Live camera **Blurred Faceless 3D Lens-POV Ghost Overlay** for Video Mode.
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

/// Displays a **faceless anatomical 3D pose mannequin** inside the Pose Gallery
/// on a dark studio cyclorama. Drag horizontally to orbit when [interactive] is true.
class Pose3DCardPreview extends StatefulWidget {
  const Pose3DCardPreview({
    super.key,
    required this.pose,
    this.interactive = false,
    this.showBackdrop = true,
  });

  final PhotoPose pose;
  final bool interactive;
  final bool showBackdrop;

  @override
  State<Pose3DCardPreview> createState() => _Pose3DCardPreviewState();
}

class _Pose3DCardPreviewState extends State<Pose3DCardPreview> {
  final ValueNotifier<double> _yaw = ValueNotifier<double>(0.24);

  @override
  void dispose() {
    _yaw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget paint = RepaintBoundary(
      child: CustomPaint(
        painter: _Pose3DMannequinPainter(
          preset: widget.pose.pose3d,
          yawNotifier: _yaw,
          showBackdrop: widget.showBackdrop,
          isCameraGhost: false,
        ),
        child: const SizedBox.expand(),
      ),
    );

    if (!widget.interactive) return paint;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (d) => _yaw.value += d.delta.dx * 0.014,
      child: paint,
    );
  }
}

/// Full-screen **transparent faceless 3D Pose Model Ghost** overlay for the live
/// camera in Pose mode — zero circular cutout, zero background fill, clean 0–100%
/// opacity and optional blur.
class Pose3DCameraGhostOverlay extends StatelessWidget {
  const Pose3DCameraGhostOverlay({
    super.key,
    required this.pose,
    required this.opacity,
    required this.blurSigma,
    this.screenGlow = false,
  });

  final PhotoPose pose;
  final double opacity;
  final double blurSigma;
  final bool screenGlow;

  @override
  Widget build(BuildContext context) {
    if (opacity <= 0.01) return const SizedBox.shrink();

    Widget painter = CustomPaint(
      painter: _Pose3DMannequinPainter(
        preset: pose.pose3d,
        yawNotifier: null,
        showBackdrop: false,
        isCameraGhost: true,
        screenGlow: screenGlow,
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

// ── Shared Faceless Anatomical 3D Rendering Primitives ───────────────────────

void _drawStudioCyclorama(Canvas canvas, Size size) {
  final Rect full = Offset.zero & size;
  canvas.drawRect(
    full,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFF1F232E),
          Color(0xFF11141B),
          Color(0xFF07080B),
        ],
        stops: <double>[0.0, 0.56, 1.0],
      ).createShader(full),
  );

  final Offset keyGlow = Offset(size.width * 0.24, size.height * 0.16);
  canvas.drawCircle(
    keyGlow,
    size.width * 0.60,
    Paint()
      ..shader = const RadialGradient(
        colors: <Color>[Color(0x28F5A623), Color(0x00000000)],
      ).createShader(
        Rect.fromCircle(center: keyGlow, radius: size.width * 0.60),
      ),
  );
  final Offset rimGlow = Offset(size.width * 0.84, size.height * 0.28);
  canvas.drawCircle(
    rimGlow,
    size.width * 0.50,
    Paint()
      ..shader = const RadialGradient(
        colors: <Color>[Color(0x225EB0D4), Color(0x00000000)],
      ).createShader(
        Rect.fromCircle(center: rimGlow, radius: size.width * 0.50),
      ),
  );
}

void _drawSoftGroundShadow(
  Canvas canvas,
  _ViewCamera view,
  _Vec3 world,
  double radius,
  double alpha,
) {
  final _Projected s = view.project(_Vec3(world.x, 0.01, world.z));
  final double rx = (radius * s.scale).clamp(12.0, 150.0);
  final double ry = rx * 0.40;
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

const _Vec3 _kKeyLight = _Vec3(-0.56, 0.71, -0.43);

void _enqueueFacelessMannequin(
  List<_DrawItem> queue,
  _ViewCamera view,
  _MannequinRig rig, {
  required bool isOperator,
  required bool isCameraGhost,
  required bool screenGlow,
  bool tintWarm = false,
}) {
  final BlendMode mode =
      (isCameraGhost && screenGlow) ? BlendMode.screen : BlendMode.srcOver;

  final double lit = (rig.fwd.dot(_kKeyLight.normalized()) * 0.5 + 0.5).clamp(0.0, 1.0);
  final Color hiColor = isCameraGhost
      ? (screenGlow ? const Color(0xE8FFF4DA) : const Color(0xE0F5F7FC))
      : isOperator
          ? Color.lerp(const Color(0xFF424857), const Color(0xFF666F85), lit)!
          : tintWarm
              ? Color.lerp(const Color(0xFFDFC1AE), const Color(0xFFFFF2E8), lit)!
              : Color.lerp(const Color(0xFFDCE1EC), const Color(0xFFFFFFFF), lit)!;
  final Color midColor = isCameraGhost
      ? (screenGlow ? const Color(0xB8F5C878) : const Color(0xB5CFD4E0))
      : isOperator
          ? Color.lerp(const Color(0xFF232731), const Color(0xFF39404F), lit)!
          : tintWarm
              ? Color.lerp(const Color(0xFFA28371), const Color(0xFFD8B7A2), lit)!
              : Color.lerp(const Color(0xFF949CB0), const Color(0xFFD2D8E6), lit)!;
  final Color shColor = isCameraGhost
      ? const Color(0x667B8399)
      : isOperator
          ? const Color(0xFF14161D)
          : tintWarm
              ? const Color(0xFF5D483D)
              : const Color(0xFF454C5E);

  void addTaperedSegment(
    _Vec3 a,
    _Vec3 b,
    double startR,
    double endR, {
    bool dimSide = false,
    bool capStart = true,
    bool capEnd = true,
  }) {
    final _Projected pa = view.project(a);
    final _Projected pb = view.project(b);
    final double depth = (pa.depth + pb.depth) * 0.5;
    final double rA = (startR * pa.scale).clamp(2.0, 40.0);
    final double rB = (endR * pb.scale).clamp(1.8, 34.0);
    final Color hi = dimSide ? Color.lerp(midColor, hiColor, 0.58)! : hiColor;
    final Color mid = dimSide ? Color.lerp(shColor, midColor, 0.68)! : midColor;

    queue.add(
      _DrawItem(depth, (canvas) {
        final Offset seg = pb.offset - pa.offset;
        final double segLen = seg.distance;
        if (segLen < 0.5) {
          canvas.drawCircle(pa.offset, rA, Paint()..color = mid..blendMode = mode);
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

        canvas.drawPath(
          hull,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[hi, mid, shColor],
              stops: const <double>[0.0, 0.50, 1.0],
            ).createShader(
              Rect.fromPoints(pa.offset - perp * rA, pb.offset + perp * rB),
            )
            ..blendMode = mode,
        );
        if (capStart) {
          canvas.drawCircle(pa.offset, rA, Paint()..color = hi..blendMode = mode);
        }
        if (capEnd) {
          canvas.drawCircle(pb.offset, rB, Paint()..color = mid..blendMode = mode);
        }
        canvas.drawLine(
          p1,
          p4,
          Paint()
            ..color = (isOperator
                    ? CinemaColors.cinemaAmber
                    : CinemaColors.crispOffWhite)
                .withValues(alpha: isOperator ? 0.22 : 0.30)
            ..strokeWidth = 0.9,
        );
      }),
    );
  }

  void addWedgeFoot(_Vec3 ankle, bool dimSide) {
    final _Vec3 toe = ankle + rig.fwd * 0.16 + const _Vec3(0, -0.02, 0);
    final _Vec3 heel = ankle - rig.fwd * 0.05;
    addTaperedSegment(heel, toe, 0.044, 0.036, dimSide: dimSide);
  }

  // Legs (quad taper + kneecap + calf taper + sculpted wedge foot)
  addTaperedSegment(rig.lHp, rig.lKn, 0.092, 0.068, dimSide: true);
  addTaperedSegment(rig.lKn, rig.lFt, 0.066, 0.044, dimSide: true);
  addWedgeFoot(rig.lFt, true);

  addTaperedSegment(rig.rHp, rig.rKn, 0.092, 0.068);
  addTaperedSegment(rig.rKn, rig.rFt, 0.066, 0.044);
  addWedgeFoot(rig.rFt, false);

  // Sculpted 3D Pelvis / Hip Bridge Capsule
  addTaperedSegment(rig.lHp, rig.rHp, 0.094, 0.094);

  // Arms (deltoid taper + elbow + forearm taper to slim wrist + palm mitt)
  addTaperedSegment(rig.lSh, rig.lEl, 0.066, 0.050, dimSide: true);
  addTaperedSegment(rig.lEl, rig.lHn, 0.048, 0.034, dimSide: true);
  addTaperedSegment(rig.rSh, rig.rEl, 0.066, 0.050);
  addTaperedSegment(rig.rEl, rig.rHn, 0.048, 0.034);

  // Articulated 2-part Anatomical Torso (pelvis -> waist -> sculpted ribcage)
  final _Projected pLSh = view.project(rig.lSh);
  final _Projected pRSh = view.project(rig.rSh);
  final _Projected pLHp = view.project(rig.lHp);
  final _Projected pRHp = view.project(rig.rHp);
  final _Projected pWaist = view.project(rig.waist);
  final _Projected pChest = view.project(rig.chest);
  final double torsoDepth =
      (pLSh.depth + pRSh.depth + pLHp.depth + pRHp.depth + pWaist.depth) / 5.0;

  queue.add(
    _DrawItem(torsoDepth, (canvas) {
      final double waistHalf = (pRSh.offset - pLSh.offset).distance * 0.34;
      final Offset shDir = (pRSh.offset - pLSh.offset);
      final double shLen = shDir.distance;
      final Offset shUnit = shLen > 0.5 ? shDir / shLen : const Offset(1, 0);
      final Offset waistL = pWaist.offset - shUnit * waistHalf;
      final Offset waistR = pWaist.offset + shUnit * waistHalf;

      final Path torso = Path()
        ..moveTo(pLSh.offset.dx, pLSh.offset.dy)
        ..quadraticBezierTo(
          pChest.offset.dx,
          pChest.offset.dy - shLen * 0.24,
          pRSh.offset.dx,
          pRSh.offset.dy,
        )
        ..quadraticBezierTo(waistR.dx, waistR.dy, pRHp.offset.dx, pRHp.offset.dy)
        ..lineTo(pLHp.offset.dx, pLHp.offset.dy)
        ..quadraticBezierTo(waistL.dx, waistL.dy, pLSh.offset.dx, pLSh.offset.dy)
        ..close();

      canvas.drawPath(
        torso,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[hiColor, midColor, shColor],
            stops: const <double>[0.0, 0.48, 1.0],
          ).createShader(torso.getBounds())
          ..blendMode = mode,
      );
      canvas.drawPath(
        torso,
        Paint()
          ..color = isOperator
              ? CinemaColors.cinemaAmber.withValues(alpha: 0.44)
              : CinemaColors.crispOffWhite.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      // Subtle sculpted clavicle seam line
      canvas.drawLine(
        Offset.lerp(pLSh.offset, pRSh.offset, 0.22)!,
        Offset.lerp(pLSh.offset, pRSh.offset, 0.78)!,
        Paint()
          ..color = shColor.withValues(alpha: 0.28)
          ..strokeWidth = 1.0,
      );
    }),
  );

  // Cylindrical neck + **100% FACELESS sculpted anatomical 3D head**
  // (smooth cranium -> tapered jawline/chin; ZERO eyes, ZERO nose dot, ZERO gaze cone!)
  addTaperedSegment(rig.chest, rig.neck, 0.060, 0.052);
  final _Projected pHead = view.project(rig.head);
  final double headW = (0.140 * pHead.scale).clamp(7.5, 52.0);
  final double headH = headW * 1.26;
  queue.add(
    _DrawItem(pHead.depth - 0.04, (canvas) {
      canvas.save();
      canvas.translate(pHead.offset.dx, pHead.offset.dy);
      canvas.rotate(rig.headTilt);

      final Rect oval = Rect.fromCenter(
        center: Offset.zero,
        width: headW * 2.0,
        height: headH * 2.0,
      );
      final Path headShape = Path()
        ..moveTo(0, -headH)
        ..cubicTo(headW * 0.98, -headH, headW * 1.04, -headH * 0.10, headW * 0.80, headH * 0.48)
        ..quadraticBezierTo(headW * 0.36, headH * 1.02, 0, headH * 1.02)
        ..quadraticBezierTo(-headW * 0.36, headH * 1.02, -headW * 0.80, headH * 0.48)
        ..cubicTo(-headW * 1.04, -headH * 0.10, -headW * 0.98, -headH, 0, -headH)
        ..close();

      canvas.drawPath(
        headShape,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.32, -0.40),
            radius: 0.98,
            colors: isOperator
                ? const <Color>[Color(0xFF727A90), Color(0xFF2B303C), Color(0xFF13151C)]
                : isCameraGhost
                    ? const <Color>[Color(0xFFFFFFFF), Color(0xCCF5D49B), Color(0x667C859C)]
                    : const <Color>[
                        Color(0xFFFFFFFF),
                        Color(0xFFDCE1EC),
                        Color(0xFF565E72),
                      ],
            stops: const <double>[0.0, 0.56, 1.0],
          ).createShader(oval)
          ..blendMode = mode,
      );
      // Soft cranial specular sheen — completely smooth & faceless
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-headW * 0.30, -headH * 0.38),
          width: headW * 0.46,
          height: headH * 0.28,
        ),
        Paint()..color = const Color(0x55FFFFFF),
      );
      canvas.restore();

      // Graduation mortarboard cap attached cleanly atop the head
      if (rig.hasGradCap) {
        _drawGradCap(
          canvas,
          view,
          rig.head + const _Vec3(0, 0.15, 0),
          rig.right,
          rig.fwd,
          isCameraGhost: isCameraGhost,
        );
      }
    }),
  );

  // Floating graduation cap for Cap Toss pose
  if (rig.floatingCapPos != null) {
    final _Vec3 capPos = rig.floatingCapPos!;
    final double d = view.project(capPos).depth;
    queue.add(
      _DrawItem(d, (canvas) {
        _drawGradCap(
          canvas,
          view,
          capPos,
          rig.right * 0.95 + const _Vec3(0, 0.18, 0),
          rig.fwd,
          isCameraGhost: isCameraGhost,
        );
      }),
    );
  }

  // Rolled graduation diploma scroll
  if (rig.diplomaInRight) {
    addTaperedSegment(
      rig.rHn - rig.right * 0.04,
      rig.rHn + rig.right * 0.26 + const _Vec3(0, 0.12, 0),
      0.032,
      0.032,
    );
  }

  // Sleek 3D smartphone prop for Selfie / Mirror Selfie poses
  if (rig.phonePos != null) {
    final _Projected pp = view.project(rig.phonePos!);
    final double pw = (0.095 * pp.scale).clamp(6.0, 26.0);
    final double ph = pw * 1.95;
    queue.add(
      _DrawItem(pp.depth - 0.05, (canvas) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pp.offset, width: pw, height: ph),
            const Radius.circular(3.0),
          ),
          Paint()..color = isCameraGhost ? CinemaColors.cinemaAmber.withValues(alpha: 0.72) : const Color(0xFF1A1D24),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pp.offset, width: pw, height: ph),
            const Radius.circular(3.0),
          ),
          Paint()
            ..color = CinemaColors.cinemaAmber
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }),
    );
  }

  // Handheld ceramic cup prop for Café Cup pose
  if (rig.cupPos != null) {
    final _Projected cp = view.project(rig.cupPos!);
    final double cr = (0.052 * cp.scale).clamp(3.8, 15.0);
    queue.add(
      _DrawItem(cp.depth - 0.04, (canvas) {
        canvas.drawCircle(
          cp.offset,
          cr,
          Paint()..color = isCameraGhost ? const Color(0xCCF5E6D0) : CinemaColors.crispOffWhite,
        );
      }),
    );
  }
}

void _drawGradCap(
  Canvas canvas,
  _ViewCamera view,
  _Vec3 center,
  _Vec3 right,
  _Vec3 fwd, {
  required bool isCameraGhost,
}) {
  final _Vec3 a = center - right * 0.25 - fwd * 0.22;
  final _Vec3 b = center + right * 0.25 - fwd * 0.22;
  final _Vec3 c = center + right * 0.25 + fwd * 0.22;
  final _Vec3 d = center - right * 0.25 + fwd * 0.22;
  final Path board = Path()
    ..moveTo(view.project(a).offset.dx, view.project(a).offset.dy)
    ..lineTo(view.project(b).offset.dx, view.project(b).offset.dy)
    ..lineTo(view.project(c).offset.dx, view.project(c).offset.dy)
    ..lineTo(view.project(d).offset.dx, view.project(d).offset.dy)
    ..close();
  canvas.drawPath(
    board,
    Paint()..color = isCameraGhost ? const Color(0xAA1A1C24) : const Color(0xFF1A1C24),
  );
  canvas.drawPath(
    board,
    Paint()
      ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1,
  );
  final Offset tasselStart = view.project(c).offset;
  final Offset tasselEnd = view.project(c + const _Vec3(0, -0.18, 0)).offset;
  canvas.drawLine(
    tasselStart,
    tasselEnd,
    Paint()
      ..color = CinemaColors.cinemaAmber
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round,
  );
}

// ── Cinema Video Blocking 3D Painter ─────────────────────────────────────────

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

  _Vec3 _toWorld(BlueprintPoint top, BlueprintPoint side) {
    final double x = (top.x - 0.5) * 3.0;
    final double z = (top.y - 0.45) * 3.2;
    final double y = (side.y - 0.08).clamp(0.0, 1.0) * 1.95;
    return _Vec3(x, y, z);
  }

  /// Computes total horizontal distance traveled along a top-down Bezier curve
  /// AND cumulative distance up to [t], preventing ANY random walking when a
  /// character or camera operator is supposed to stand still!
  ({double total, double atT}) _measureFloorTravel(
    CubicBezier2D topPath,
    double t,
  ) {
    const int steps = 24;
    double total = 0.0;
    double atT = 0.0;
    const BlueprintPoint ground = (x: 0.5, y: 0.08);
    _Vec3 prev = _toWorld(topPath.evaluate(0.0), ground);
    for (int i = 1; i <= steps; i++) {
      final double u = i / steps;
      final _Vec3 cur = _toWorld(topPath.evaluate(u), ground);
      final double dx = cur.x - prev.x;
      final double dz = cur.z - prev.z;
      final double d = math.sqrt(dx * dx + dz * dz);
      total += d;
      if (u <= t) atT = total;
      prev = cur;
    }
    return (total: total, atT: atT);
  }

  _ViewCamera _buildViewCamera(Size size, _Vec3 camPos, _Vec3 aimPos) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.53);
    final double baseFocal = math.min(size.width, size.height) * 0.96;

    if (preset == Stage3DViewPreset.lensPov) {
      final _Vec3 origin = isCameraGhost
          ? _Vec3(camPos.x, math.max(0.55, camPos.y), camPos.z + 0.72)
          : camPos;
      final _Vec3 target = _Vec3(aimPos.x, math.max(0.68, aimPos.y), aimPos.z);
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
        focal: baseFocal * (isCameraGhost ? 0.98 : 1.08),
        screenCenter: isCameraGhost
            ? Offset(size.width * 0.5, size.height * 0.56)
            : center,
      );
    }

    final double yaw = orbitNotifier?.value.yaw ?? 0.54;
    final double pitch = orbitNotifier?.value.pitch ?? 0.30;
    final double dist = orbitNotifier?.value.dist ?? 4.35;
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

  _MannequinRig _buildBlockingRig({
    required _Vec3 basePos,
    required _Vec3 lookAt,
    required bool isOperator,
    required bool isWalking,
    required double walkPhase,
    required double t,
    required double crouchFactor,
    bool raiseCup = false,
    bool raiseToast = false,
    bool concertSway = false,
    bool seated = false,
  }) {
    final double heading = math.atan2(lookAt.x - basePos.x, lookAt.z - basePos.z);
    final _Vec3 right = _Vec3(math.cos(heading), 0, -math.sin(heading));
    final _Vec3 fwd = _Vec3(math.sin(heading), 0, math.cos(heading));

    // Only stride when actually traveling along the floor!
    final double swing = isWalking ? math.sin(walkPhase) * 0.24 : 0.0;
    final double bob = isWalking ? math.sin(walkPhase).abs() * 0.032 : 0.0;
    final double sway = concertSway ? math.sin(t * math.pi * 2) * 0.06 : 0.0;
    final double drop = crouchFactor * 0.34 + (seated ? 0.30 : 0.0);

    _Vec3 loc(double r, double h, double f) =>
        basePos +
        right * (r + (h > 0.9 ? sway : 0.0)) +
        _Vec3(0, math.max(0.03, h + bob - drop * (h / 1.4)), 0) +
        fwd * f;

    final _Vec3 pelvis = loc(0, 0.88, 0);
    final _Vec3 waist = loc(0, 1.08, 0);
    final _Vec3 chest = loc(0, 1.32, isOperator ? 0.05 : 0.0);
    final _Vec3 neck = loc(0, 1.46, isOperator ? 0.07 : 0.0);
    final _Vec3 head = loc(0, 1.65, isOperator ? 0.09 : 0.0);

    final _Vec3 lSh = loc(-0.21, 1.35, 0);
    final _Vec3 rSh = loc(0.21, 1.35, 0);

    // Expressive studied arm actions per video category (zero robotic stiffness)
    final double cupLift = raiseCup ? (math.sin(t * math.pi).clamp(0.0, 1.0) * 0.16) : 0.0;
    final double toastLift = raiseToast ? (math.sin(t * math.pi).clamp(0.0, 1.0) * 0.22) : 0.0;

    final _Vec3 lEl = isOperator
        ? loc(-0.21, 1.15, 0.24)
        : concertSway
            ? loc(-0.28, 1.10, 0.12)
            : loc(-0.26, 1.05, -swing * 0.65);
    final _Vec3 rEl = isOperator
        ? loc(0.21, 1.15, 0.24)
        : (raiseCup || raiseToast)
            ? loc(0.28, 1.12, 0.20)
            : concertSway
                ? loc(0.32, 1.38, 0.10)
                : loc(0.26, 1.05, swing * 0.65);
    final _Vec3 lHn = isOperator
        ? loc(-0.14, 1.24, 0.44)
        : concertSway
            ? loc(-0.22, 0.90, 0.20)
            : loc(-0.24, 0.78, -swing * 1.05);
    final _Vec3 rHn = isOperator
        ? loc(0.14, 1.24, 0.44)
        : raiseCup
            ? loc(0.14, 1.24 + cupLift, 0.34)
            : raiseToast
                ? loc(0.16, 1.30 + toastLift, 0.40)
                : concertSway
                    ? loc(0.34, 1.72, 0.16)
                    : loc(0.24, 0.78, swing * 1.05);

    // Contrapposto planted feet when stationary (zero marching in place!)
    final _Vec3 lHp = loc(-0.105, 0.86, 0);
    final _Vec3 rHp = loc(0.105, 0.86, 0);
    final _Vec3 lKn = seated
        ? loc(-0.12, 0.56, 0.36)
        : isWalking
            ? loc(-0.115, 0.45, swing * 0.85 + crouchFactor * 0.18)
            : loc(-0.125, 0.45, 0.04 + crouchFactor * 0.20);
    final _Vec3 rKn = seated
        ? loc(0.12, 0.56, 0.36)
        : isWalking
            ? loc(0.115, 0.45, -swing * 0.85 + crouchFactor * 0.18)
            : loc(0.125, 0.45, -0.02 + crouchFactor * 0.20);

    final _Vec3 lFt = seated
        ? basePos - right * 0.12 + fwd * 0.38 + const _Vec3(0, 0.04, 0)
        : isWalking
            ? _Vec3(
                basePos.x - right.x * 0.12 + fwd.x * (swing * 1.08),
                0.04,
                basePos.z - right.z * 0.12 + fwd.z * (swing * 1.08),
              )
            : basePos - right * 0.13 + fwd * 0.04 + const _Vec3(0, 0.04, 0);
    final _Vec3 rFt = seated
        ? basePos + right * 0.12 + fwd * 0.38 + const _Vec3(0, 0.04, 0)
        : isWalking
            ? _Vec3(
                basePos.x + right.x * 0.12 - fwd.x * (swing * 1.08),
                0.04,
                basePos.z + right.z * 0.12 - fwd.z * (swing * 1.08),
              )
            : basePos + right * 0.13 - fwd * 0.04 + const _Vec3(0, 0.04, 0);

    return _MannequinRig(
      pelvis: pelvis,
      waist: waist,
      chest: chest,
      neck: neck,
      head: head,
      lSh: lSh,
      rSh: rSh,
      lEl: lEl,
      rEl: rEl,
      lHn: lHn,
      rHn: rHn,
      lHp: lHp,
      rHp: rHp,
      lKn: lKn,
      rKn: rKn,
      lFt: lFt,
      rFt: rFt,
      fwd: fwd,
      right: right,
      cupPos: (raiseCup || raiseToast) ? rHn + const _Vec3(0, 0.06, 0) : null,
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

    final subjTravel = _measureFloorTravel(kinematics.subjectTopPath, t);
    final camTravel = _measureFloorTravel(kinematics.cameraTopPath, t);

    // Strictly velocity-driven walking: zero marching when stationary!
    final bool subjWalks = subjTravel.total > 0.24;
    final bool camWalks = camTravel.total > 0.24;

    final _ViewCamera view = _buildViewCamera(size, camPos, aimPos);

    if (!isCameraGhost) {
      _drawStudioCyclorama(canvas, size);
      _drawStudioFloor(canvas, view, subjPos, camPos);
      _drawFloorTrajectoryRibbon(canvas, view, t);
    }

    final List<_DrawItem> queue = <_DrawItem>[];

    final bool isCouples = shot.occasion == OccasionCategory.couplesPortraits;
    final bool isCafe = shot.occasion == OccasionCategory.coffeeFoodAesthetics ||
        shot.id.startsWith('vdt_');
    final bool isToast = shot.id.startsWith('cto_');
    final bool isConcert = shot.id.startsWith('apm_') || shot.id.startsWith('sbl_');
    final bool isMoto = shot.id.startsWith('cmo_');
    final bool isCar = shot.occasion == OccasionCategory.carBikeRollers && !isMoto;

    if (isCar) {
      _enqueueSportsCar(queue, view, subjPos, gazePt);
    } else if (isMoto) {
      _enqueueMotorcycle(queue, view, subjPos, gazePt);
    } else {
      if (isCafe || isToast) {
        _enqueueCafeTable(queue, view, subjPos + const _Vec3(0, 0, 0.56), t);
      }
      _enqueueFacelessMannequin(
        queue,
        view,
        _buildBlockingRig(
          basePos: subjPos,
          lookAt: gazePt,
          isOperator: false,
          isWalking: subjWalks && !isCafe && !isToast,
          walkPhase: subjTravel.atT * 4.4,
          t: t,
          crouchFactor: 0.0,
          raiseCup: isCafe,
          raiseToast: isToast,
          concertSway: isConcert,
          seated: isCafe && !subjWalks,
        ),
        isOperator: false,
        isCameraGhost: isCameraGhost,
        screenGlow: screenGlow,
      );
      if (isCouples || isToast) {
        _enqueueFacelessMannequin(
          queue,
          view,
          _buildBlockingRig(
            basePos: subjPos + const _Vec3(0.56, 0.0, -0.08),
            lookAt: subjPos,
            isOperator: false,
            isWalking: subjWalks && !isToast,
            walkPhase: (subjTravel.atT * 4.4) + 1.2,
            t: t,
            crouchFactor: 0.0,
            raiseToast: isToast,
          ),
          isOperator: false,
          isCameraGhost: isCameraGhost,
          screenGlow: screenGlow,
          tintWarm: true,
        );
      }
    }

    // 3D Camera Operator + Extruded Cinema Rig in Orbit & Top modes
    if (!isCameraGhost && preset != Stage3DViewPreset.lensPov) {
      final _Vec3 camDir = (aimPos - camPos).normalized();
      final _Vec3 opPos = _Vec3(
        camPos.x - camDir.x * 0.62,
        0.0,
        camPos.z - camDir.z * 0.62,
      );
      final double crouch = ((0.95 - camPos.y) / 0.72).clamp(0.0, 0.85);
      _enqueueFacelessMannequin(
        queue,
        view,
        _buildBlockingRig(
          basePos: opPos,
          lookAt: aimPos,
          isOperator: true,
          isWalking: camWalks,
          walkPhase: camTravel.atT * 4.2,
          t: t,
          crouchFactor: crouch,
        ),
        isOperator: true,
        isCameraGhost: false,
        screenGlow: false,
      );
      _enqueueCinemaRig(queue, view, camPos, aimPos);
    }

    queue.sort((a, b) => b.depth.compareTo(a.depth));
    for (final _DrawItem item in queue) {
      item.paintFn(canvas);
    }
  }

  void _drawStudioFloor(
    Canvas canvas,
    _ViewCamera view,
    _Vec3 subjPos,
    _Vec3 camPos,
  ) {
    final _Projected floorCenter = view.project(const _Vec3(0, 0.0, 0));
    final double poolR = (2.6 * floorCenter.scale).clamp(120.0, 520.0);
    final Rect floorPool = Rect.fromCenter(
      center: floorCenter.offset,
      width: poolR * 2.2,
      height: poolR * 1.15,
    );
    canvas.drawOval(
      floorPool,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0x283A4152), Color(0x12222732), Color(0x00000000)],
          stops: <double>[0.0, 0.55, 1.0],
        ).createShader(floorPool),
    );

    final Paint gridPaint = Paint()
      ..color = const Color(0x0DFFFFFF)
      ..strokeWidth = 0.65;
    for (double i = -2; i <= 2; i += 1.0) {
      canvas.drawLine(
        view.project(_Vec3(i, 0, -2.6)).offset,
        view.project(_Vec3(i, 0, 2.6)).offset,
        gridPaint,
      );
      canvas.drawLine(
        view.project(_Vec3(-2.6, 0, i)).offset,
        view.project(_Vec3(2.6, 0, i)).offset,
        gridPaint,
      );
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

    _drawSoftGroundShadow(
      canvas,
      view,
      subjPos,
      shot.occasion == OccasionCategory.carBikeRollers ? 1.15 : 0.44,
      0.78,
    );
    if (preset != Stage3DViewPreset.lensPov) {
      _drawSoftGroundShadow(canvas, view, camPos, 0.36, 0.52);
    }
  }

  void _drawFloorTrajectoryRibbon(Canvas canvas, _ViewCamera view, double t) {
    const int samples = 40;
    final Path ghost = Path();
    final Path active = Path();

    for (int i = 0; i <= samples; i++) {
      final double u = i / samples;
      final Offset s = view
          .project(
            _toWorld(
              kinematics.cameraTopPath.evaluate(u),
              kinematics.cameraSidePath.evaluate(u),
            ),
          )
          .offset;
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
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      active,
      Paint()
        ..color = CinemaColors.cinemaAmber.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      active,
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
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

    queue.add(
      _DrawItem(view.project(center).depth, (canvas) {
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

        drawQuad(fl, fr, rr, rl, const Color(0xFF282E3A), const Color(0x55FFFFFF));
        drawQuad(cfl, cfr, crr, crl, const Color(0xFF475063), const Color(0x66FFFFFF));
        drawQuad(fl, fr, cfr, cfl, const Color(0xFF1A2838), const Color(0x88CBE8FF));
        drawQuad(rl, rr, crr, crl, const Color(0xFF222732), const Color(0x44FFFFFF));

        final _Projected tl = view.project(p(-0.46, 0.34, -1.26));
        final _Projected tr = view.project(p(0.46, 0.34, -1.26));
        canvas.drawLine(
          tl.offset,
          tr.offset,
          Paint()
            ..color = const Color(0xFFFF5252)
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
        for (final double side in const <double>[-0.44, 0.44]) {
          final _Projected lp = view.project(p(side, 0.30, 1.28));
          final double lr = (0.09 * lp.scale).clamp(3.0, 22.0);
          canvas.drawCircle(
            lp.offset,
            lr * 2.1,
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

  void _enqueueMotorcycle(
    List<_DrawItem> queue,
    _ViewCamera view,
    _Vec3 center,
    _Vec3 lookAt,
  ) {
    final double heading = math.atan2(lookAt.x - center.x, lookAt.z - center.z);
    final _Vec3 f = _Vec3(math.sin(heading), 0, math.cos(heading));
    final _Projected fw = view.project(center + f * 0.78 + const _Vec3(0, 0.32, 0));
    final _Projected rw = view.project(center - f * 0.78 + const _Vec3(0, 0.32, 0));
    final _Projected tank = view.project(center + const _Vec3(0, 0.68, 0));
    queue.add(
      _DrawItem(view.project(center).depth, (canvas) {
        final double wr = (0.28 * fw.scale).clamp(10.0, 42.0);
        final Paint tire = Paint()
          ..color = const Color(0xFF1D2028)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (wr * 0.32).clamp(4.0, 12.0);
        canvas.drawCircle(fw.offset, wr, tire);
        canvas.drawCircle(rw.offset, wr, tire);
        canvas.drawLine(
          rw.offset,
          tank.offset,
          Paint()
            ..color = const Color(0xFF3A4252)
            ..strokeWidth = (wr * 0.55).clamp(8.0, 22.0)
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          tank.offset,
          fw.offset,
          Paint()
            ..color = CinemaColors.cinemaAmber
            ..strokeWidth = (wr * 0.38).clamp(6.0, 14.0)
            ..strokeCap = StrokeCap.round,
        );
      }),
    );
  }

  void _enqueueCafeTable(
    List<_DrawItem> queue,
    _ViewCamera view,
    _Vec3 center,
    double t,
  ) {
    final _Projected top = view.project(center + const _Vec3(0, 0.72, 0));
    final _Projected base = view.project(center);
    final double rx = (0.42 * top.scale).clamp(16.0, 88.0);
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
        canvas.drawCircle(
          pCam.offset + Offset(w * 0.30, -h * 0.22),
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

// ── Faceless 3D Photo Pose Mannequin Painter (15 Articulated Rigs) ───────────

class _Pose3DMannequinPainter extends CustomPainter {
  _Pose3DMannequinPainter({
    required this.preset,
    required this.yawNotifier,
    required this.showBackdrop,
    required this.isCameraGhost,
    this.screenGlow = false,
  }) : super(repaint: yawNotifier);

  final Pose3DPreset preset;
  final ValueNotifier<double>? yawNotifier;
  final bool showBackdrop;
  final bool isCameraGhost;
  final bool screenGlow;

  _MannequinRig _solvePose(Pose3DPreset p, {_Vec3 offset = const _Vec3(0, 0, 0)}) {
    const _Vec3 fwd = _Vec3(0, 0, 1);
    const _Vec3 right = _Vec3(1, 0, 0);

    _Vec3 v(double x, double y, double z) => offset + _Vec3(x, y, z);

    return switch (p) {
      Pose3DPreset.standingContrapposto => _MannequinRig(
          pelvis: v(0.03, 0.90, 0),
          waist: v(0.01, 1.12, 0),
          chest: v(-0.01, 1.36, 0),
          neck: v(-0.01, 1.50, 0),
          head: v(-0.02, 1.69, 0.02),
          lSh: v(-0.22, 1.37, 0),
          rSh: v(0.20, 1.35, 0),
          lEl: v(-0.28, 1.08, 0.04),
          rEl: v(0.27, 1.06, -0.02),
          lHn: v(-0.24, 0.80, 0.08),
          rHn: v(0.25, 0.78, 0.02),
          lHp: v(-0.08, 0.88, 0),
          rHp: v(0.14, 0.86, 0),
          lKn: v(-0.10, 0.46, 0.02),
          rKn: v(0.18, 0.46, 0.14),
          lFt: v(-0.10, 0.04, 0.0),
          rFt: v(0.21, 0.04, 0.16),
          fwd: fwd,
          right: right,
          headTilt: -0.06,
        ),
      Pose3DPreset.standingPockets => _MannequinRig(
          pelvis: v(0, 0.90, 0),
          waist: v(0, 1.12, 0),
          chest: v(0, 1.36, 0),
          neck: v(0, 1.50, 0),
          head: v(0, 1.69, 0.02),
          lSh: v(-0.22, 1.36, 0),
          rSh: v(0.22, 1.36, 0),
          lEl: v(-0.30, 1.12, -0.04),
          rEl: v(0.30, 1.12, -0.04),
          lHn: v(-0.14, 0.88, 0.06),
          rHn: v(0.14, 0.88, 0.06),
          lHp: v(-0.11, 0.88, 0),
          rHp: v(0.11, 0.88, 0),
          lKn: v(-0.13, 0.46, 0.02),
          rKn: v(0.13, 0.46, 0.02),
          lFt: v(-0.15, 0.04, 0.03),
          rFt: v(0.15, 0.04, -0.02),
          fwd: fwd,
          right: right,
        ),
      Pose3DPreset.standingArmsCrossed => _MannequinRig(
          pelvis: v(0, 0.90, 0),
          waist: v(0, 1.12, 0),
          chest: v(0, 1.36, 0),
          neck: v(0, 1.50, 0),
          head: v(0, 1.69, 0.03),
          lSh: v(-0.22, 1.36, 0),
          rSh: v(0.22, 1.36, 0),
          lEl: v(-0.27, 1.11, 0.14),
          rEl: v(0.27, 1.11, 0.14),
          lHn: v(0.10, 1.16, 0.24),
          rHn: v(-0.10, 1.13, 0.26),
          lHp: v(-0.11, 0.88, 0),
          rHp: v(0.11, 0.88, 0),
          lKn: v(-0.14, 0.46, 0),
          rKn: v(0.14, 0.46, 0),
          lFt: v(-0.16, 0.04, 0.02),
          rFt: v(0.16, 0.04, 0.02),
          fwd: fwd,
          right: right,
        ),
      Pose3DPreset.overShoulder => _MannequinRig(
          pelvis: v(0, 0.90, 0),
          waist: v(0, 1.12, 0),
          chest: v(-0.02, 1.36, -0.02),
          neck: v(0, 1.50, 0),
          head: v(0.06, 1.68, 0.04),
          lSh: v(-0.18, 1.36, -0.10),
          rSh: v(0.18, 1.36, 0.10),
          lEl: v(-0.24, 1.08, -0.08),
          rEl: v(0.24, 1.10, 0.18),
          lHn: v(-0.22, 0.82, -0.04),
          rHn: v(0.16, 0.86, 0.20),
          lHp: v(-0.10, 0.88, -0.04),
          rHp: v(0.10, 0.88, 0.04),
          lKn: v(-0.12, 0.46, -0.02),
          rKn: v(0.12, 0.46, 0.06),
          lFt: v(-0.14, 0.04, -0.04),
          rFt: v(0.14, 0.04, 0.08),
          fwd: fwd,
          right: right,
          headTilt: 0.12,
        ),
      Pose3DPreset.wallLean => _MannequinRig(
          pelvis: v(0.06, 0.88, -0.12),
          waist: v(0.02, 1.10, -0.10),
          chest: v(-0.02, 1.34, -0.08),
          neck: v(-0.02, 1.48, -0.06),
          head: v(-0.01, 1.67, -0.02),
          lSh: v(-0.22, 1.35, -0.08),
          rSh: v(0.20, 1.34, -0.08),
          lEl: v(-0.28, 1.08, -0.02),
          rEl: v(0.28, 1.08, 0.0),
          lHn: v(-0.14, 0.88, 0.0),
          rHn: v(0.14, 0.88, 0.02),
          lHp: v(-0.06, 0.86, -0.12),
          rHp: v(0.16, 0.86, -0.10),
          lKn: v(-0.08, 0.46, 0.02),
          rKn: v(0.20, 0.50, 0.24),
          lFt: v(-0.08, 0.04, 0.08),
          rFt: v(0.16, 0.20, -0.06),
          fwd: fwd,
          right: right,
          headTilt: 0.08,
        ),
      Pose3DPreset.walkingStride => _MannequinRig(
          pelvis: v(0, 0.89, 0),
          waist: v(0, 1.11, 0.03),
          chest: v(0, 1.35, 0.06),
          neck: v(0, 1.49, 0.07),
          head: v(0, 1.68, 0.09),
          lSh: v(-0.21, 1.35, 0.04),
          rSh: v(0.21, 1.35, 0.08),
          lEl: v(-0.26, 1.08, -0.18),
          rEl: v(0.26, 1.08, 0.26),
          lHn: v(-0.24, 0.84, -0.34),
          rHn: v(0.22, 0.90, 0.44),
          lHp: v(-0.11, 0.87, -0.02),
          rHp: v(0.11, 0.87, 0.04),
          lKn: v(-0.12, 0.48, -0.22),
          rKn: v(0.12, 0.48, 0.30),
          lFt: v(-0.12, 0.08, -0.44),
          rFt: v(0.12, 0.04, 0.42),
          fwd: fwd,
          right: right,
        ),
      Pose3DPreset.seatedSteps => _MannequinRig(
          pelvis: v(0, 0.56, -0.12),
          waist: v(0, 0.78, -0.06),
          chest: v(0, 1.00, 0.04),
          neck: v(0, 1.14, 0.08),
          head: v(0, 1.32, 0.14),
          lSh: v(-0.22, 1.00, 0.04),
          rSh: v(0.22, 1.00, 0.04),
          lEl: v(-0.24, 0.74, 0.32),
          rEl: v(0.24, 0.74, 0.32),
          lHn: v(-0.08, 0.74, 0.48),
          rHn: v(0.08, 0.74, 0.48),
          lHp: v(-0.12, 0.54, -0.10),
          rHp: v(0.12, 0.54, -0.10),
          lKn: v(-0.18, 0.54, 0.34),
          rKn: v(0.18, 0.54, 0.34),
          lFt: v(-0.16, 0.04, 0.38),
          rFt: v(0.16, 0.04, 0.46),
          fwd: fwd,
          right: right,
        ),
      Pose3DPreset.seatedChairCross => _MannequinRig(
          pelvis: v(0, 0.60, -0.12),
          waist: v(0, 0.82, -0.10),
          chest: v(0, 1.06, -0.08),
          neck: v(0, 1.20, -0.06),
          head: v(0.02, 1.39, -0.02),
          lSh: v(-0.21, 1.06, -0.08),
          rSh: v(0.21, 1.06, -0.08),
          lEl: v(-0.26, 0.80, 0.08),
          rEl: v(0.28, 0.82, 0.06),
          lHn: v(-0.10, 0.64, 0.24),
          rHn: v(0.14, 0.66, 0.20),
          lHp: v(-0.12, 0.58, -0.10),
          rHp: v(0.12, 0.58, -0.10),
          lKn: v(-0.10, 0.54, 0.36),
          rKn: v(-0.02, 0.60, 0.38),
          lFt: v(-0.12, 0.04, 0.36),
          rFt: v(-0.20, 0.14, 0.48),
          fwd: fwd,
          right: right,
          headTilt: -0.05,
        ),
      Pose3DPreset.cafeCup => _MannequinRig(
          pelvis: v(0, 0.62, -0.10),
          waist: v(0, 0.84, -0.06),
          chest: v(0, 1.08, 0.0),
          neck: v(0, 1.22, 0.02),
          head: v(0.02, 1.40, 0.06),
          lSh: v(-0.21, 1.08, 0.0),
          rSh: v(0.21, 1.08, 0.0),
          lEl: v(-0.26, 0.84, 0.22),
          rEl: v(0.24, 0.94, 0.22),
          lHn: v(-0.06, 0.80, 0.38),
          rHn: v(0.08, 1.22, 0.28),
          lHp: v(-0.12, 0.60, -0.08),
          rHp: v(0.12, 0.60, -0.08),
          lKn: v(-0.14, 0.54, 0.34),
          rKn: v(0.14, 0.54, 0.34),
          lFt: v(-0.14, 0.04, 0.36),
          rFt: v(0.14, 0.04, 0.36),
          fwd: fwd,
          right: right,
          cupPos: v(0.08, 1.28, 0.30),
        ),
      Pose3DPreset.selfieHighAngle => _MannequinRig(
          pelvis: v(0.02, 0.90, 0),
          waist: v(0.01, 1.12, 0),
          chest: v(0, 1.36, 0.02),
          neck: v(0, 1.50, 0.04),
          head: v(-0.03, 1.68, 0.06),
          lSh: v(-0.21, 1.35, 0),
          rSh: v(0.21, 1.36, 0.04),
          lEl: v(-0.26, 1.06, 0.06),
          rEl: v(0.24, 1.56, 0.26),
          lHn: v(-0.18, 0.86, 0.14),
          rHn: v(0.08, 1.88, 0.50),
          lHp: v(-0.10, 0.88, 0),
          rHp: v(0.12, 0.88, 0),
          lKn: v(-0.12, 0.46, 0.04),
          rKn: v(0.14, 0.46, 0.08),
          lFt: v(-0.14, 0.04, 0.0),
          rFt: v(0.16, 0.04, 0.08),
          fwd: fwd,
          right: right,
          headTilt: -0.10,
          phonePos: v(0.06, 1.92, 0.54),
        ),
      Pose3DPreset.mirrorSelfie => _MannequinRig(
          pelvis: v(-0.04, 0.90, 0),
          waist: v(-0.02, 1.12, 0),
          chest: v(0.0, 1.36, 0),
          neck: v(0.0, 1.50, 0),
          head: v(0.02, 1.69, 0.02),
          lSh: v(-0.22, 1.36, 0),
          rSh: v(0.22, 1.36, 0),
          lEl: v(-0.28, 1.08, 0.04),
          rEl: v(0.26, 1.18, 0.22),
          lHn: v(-0.16, 0.88, 0.06),
          rHn: v(0.08, 1.38, 0.34),
          lHp: v(-0.12, 0.88, 0),
          rHp: v(0.10, 0.88, 0),
          lKn: v(-0.14, 0.46, 0.04),
          rKn: v(0.12, 0.46, 0.12),
          lFt: v(-0.14, 0.04, 0.02),
          rFt: v(0.16, 0.04, 0.12),
          fwd: fwd,
          right: right,
          headTilt: 0.07,
          phonePos: v(0.07, 1.44, 0.38),
        ),
      Pose3DPreset.graduationProud => _MannequinRig(
          pelvis: v(0, 0.90, 0),
          waist: v(0, 1.12, 0),
          chest: v(0, 1.37, 0),
          neck: v(0, 1.51, 0),
          head: v(0, 1.70, 0.02),
          lSh: v(-0.22, 1.37, 0),
          rSh: v(0.22, 1.37, 0),
          lEl: v(-0.28, 1.10, 0.06),
          rEl: v(0.28, 1.12, 0.18),
          lHn: v(-0.16, 0.92, 0.12),
          rHn: v(0.14, 1.06, 0.28),
          lHp: v(-0.11, 0.88, 0),
          rHp: v(0.11, 0.88, 0),
          lKn: v(-0.12, 0.46, 0.02),
          rKn: v(0.13, 0.46, 0.06),
          lFt: v(-0.12, 0.04, 0.0),
          rFt: v(0.15, 0.04, 0.08),
          fwd: fwd,
          right: right,
          hasGradCap: true,
          diplomaInRight: true,
        ),
      Pose3DPreset.graduationToss => _MannequinRig(
          pelvis: v(0, 0.90, 0),
          waist: v(0, 1.12, 0),
          chest: v(0, 1.37, 0),
          neck: v(0, 1.51, 0),
          head: v(0, 1.70, -0.02),
          lSh: v(-0.22, 1.37, 0),
          rSh: v(0.22, 1.39, 0),
          lEl: v(-0.34, 1.58, 0.06),
          rEl: v(0.34, 1.66, 0.06),
          lHn: v(-0.38, 1.92, 0.12),
          rHn: v(0.34, 2.02, 0.14),
          lHp: v(-0.11, 0.88, 0),
          rHp: v(0.11, 0.88, 0),
          lKn: v(-0.15, 0.46, 0.04),
          rKn: v(0.15, 0.46, 0.04),
          lFt: v(-0.18, 0.04, 0.02),
          rFt: v(0.18, 0.04, 0.02),
          fwd: fwd,
          right: right,
          floatingCapPos: v(0.14, 2.28, 0.18),
        ),
      Pose3DPreset.coupleEmbrace => _MannequinRig(
          pelvis: v(-0.22, 0.90, 0),
          waist: v(-0.20, 1.12, 0),
          chest: v(-0.16, 1.36, 0),
          neck: v(-0.14, 1.50, 0),
          head: v(-0.10, 1.68, 0.02),
          lSh: v(-0.36, 1.36, -0.04),
          rSh: v(0.02, 1.36, 0.04),
          lEl: v(-0.34, 1.10, 0.16),
          rEl: v(0.18, 1.16, 0.16),
          lHn: v(-0.10, 1.06, 0.24),
          rHn: v(0.28, 1.24, 0.18),
          lHp: v(-0.32, 0.88, 0),
          rHp: v(-0.12, 0.88, 0),
          lKn: v(-0.32, 0.46, 0.02),
          rKn: v(-0.12, 0.46, 0.04),
          lFt: v(-0.32, 0.04, 0.0),
          rFt: v(-0.12, 0.04, 0.04),
          fwd: fwd,
          right: right,
          headTilt: 0.10,
        ),
      Pose3DPreset.carLean => _MannequinRig(
          pelvis: v(-0.04, 0.86, 0),
          waist: v(-0.01, 1.08, 0),
          chest: v(0.02, 1.32, 0),
          neck: v(0.02, 1.46, 0),
          head: v(0.02, 1.65, 0.04),
          lSh: v(-0.19, 1.33, 0),
          rSh: v(0.22, 1.31, 0),
          lEl: v(-0.28, 1.08, 0.04),
          rEl: v(0.28, 1.06, 0.04),
          lHn: v(-0.14, 0.88, 0.08),
          rHn: v(0.16, 0.88, 0.08),
          lHp: v(-0.14, 0.84, 0),
          rHp: v(0.08, 0.84, 0),
          lKn: v(-0.14, 0.46, 0.06),
          rKn: v(0.04, 0.48, 0.20),
          lFt: v(-0.14, 0.04, 0.04),
          rFt: v(-0.08, 0.04, 0.22),
          fwd: fwd,
          right: right,
        ),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    if (showBackdrop) {
      _drawStudioCyclorama(canvas, size);
    }

    final double yaw = yawNotifier?.value ?? (isCameraGhost ? 0.0 : 0.24);
    final double pitch = isCameraGhost ? 0.06 : 0.14;
    final double dist = isCameraGhost ? 3.55 : 3.25;
    final _Vec3 target = _Vec3(
      0,
      preset == Pose3DPreset.seatedSteps || preset == Pose3DPreset.seatedChairCross
          ? 0.72
          : preset == Pose3DPreset.graduationToss
              ? 1.10
              : 0.96,
      0,
    );

    final _Vec3 origin = _Vec3(
      target.x + dist * math.cos(pitch) * math.sin(yaw),
      target.y + dist * math.sin(pitch),
      target.z + dist * math.cos(pitch) * math.cos(yaw),
    );
    final _Vec3 fwd = (target - origin).normalized();
    final _Vec3 right = const _Vec3(0, 1, 0).cross(fwd).normalized();
    final _Vec3 up = fwd.cross(right).normalized();

    final double focal = math.min(size.width, size.height) *
        (isCameraGhost ? 1.18 : 1.05);
    final _ViewCamera view = _ViewCamera(
      origin: origin,
      right: right,
      up: up,
      forward: fwd,
      focal: focal,
      screenCenter: Offset(size.width * 0.5, size.height * (isCameraGhost ? 0.52 : 0.50)),
    );

    if (showBackdrop) {
      _drawSoftGroundShadow(canvas, view, const _Vec3(0, 0, 0), 0.52, 0.72);
    }

    final List<_DrawItem> queue = <_DrawItem>[];
    _enqueueFacelessMannequin(
      queue,
      view,
      _solvePose(preset),
      isOperator: false,
      isCameraGhost: isCameraGhost,
      screenGlow: screenGlow,
    );

    // Second partner mannequin for Couples pose
    if (preset == Pose3DPreset.coupleEmbrace) {
      _enqueueFacelessMannequin(
        queue,
        view,
        _MannequinRig(
          pelvis: const _Vec3(0.24, 0.90, 0.04),
          waist: const _Vec3(0.21, 1.12, 0.04),
          chest: const _Vec3(0.17, 1.36, 0.04),
          neck: const _Vec3(0.15, 1.50, 0.04),
          head: const _Vec3(0.10, 1.67, 0.06),
          lSh: const _Vec3(0.0, 1.36, 0.02),
          rSh: const _Vec3(0.36, 1.36, 0.06),
          lEl: const _Vec3(-0.14, 1.18, 0.14),
          rEl: const _Vec3(0.36, 1.10, 0.16),
          lHn: const _Vec3(-0.20, 1.28, 0.16),
          rHn: const _Vec3(0.14, 1.04, 0.22),
          lHp: const _Vec3(0.14, 0.88, 0.04),
          rHp: const _Vec3(0.34, 0.88, 0.04),
          lKn: const _Vec3(0.14, 0.46, 0.06),
          rKn: const _Vec3(0.34, 0.46, 0.02),
          lFt: const _Vec3(0.14, 0.04, 0.06),
          rFt: const _Vec3(0.34, 0.04, 0.02),
          fwd: const _Vec3(0, 0, 1),
          right: const _Vec3(1, 0, 0),
          headTilt: -0.10,
        ),
        isOperator: false,
        isCameraGhost: isCameraGhost,
        screenGlow: screenGlow,
        tintWarm: true,
      );
    }

    // Minimal studio stool/step block for seated poses
    if (preset == Pose3DPreset.seatedSteps || preset == Pose3DPreset.seatedChairCross) {
      final _Projected seat = view.project(const _Vec3(0, 0.50, -0.14));
      final double sw = (0.36 * seat.scale).clamp(16.0, 72.0);
      queue.add(
        _DrawItem(seat.depth + 0.2, (canvas) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: seat.offset, width: sw * 2, height: sw * 0.45),
              const Radius.circular(6),
            ),
            Paint()
              ..color = isCameraGhost
                  ? const Color(0x33FFFFFF)
                  : const Color(0xFF282C36),
          );
        }),
      );
    }

    queue.sort((a, b) => b.depth.compareTo(a.depth));
    for (final _DrawItem item in queue) {
      item.paintFn(canvas);
    }
  }

  @override
  bool shouldRepaint(covariant _Pose3DMannequinPainter oldDelegate) {
    return oldDelegate.preset != preset ||
        oldDelegate.showBackdrop != showBackdrop ||
        oldDelegate.isCameraGhost != isCameraGhost ||
        oldDelegate.screenGlow != screenGlow;
  }
}
