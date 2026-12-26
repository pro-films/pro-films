import '../core/models/models.dart';

/// Ten signature camera movements with mathematically defined Top-Down and
/// Side-Profile cubic Bezier trajectories plus exhaustive HUD guide specs.
const List<CameraMovementSpec> kCameraMovements = <CameraMovementSpec>[
  // 01. Dolly Push-In
  CameraMovementSpec(
    type: MovementType.dollyPushIn,
    summary:
        'Forward linear glide closing distance into the subject to compress emotional tension.',
    physicsNote:
        'Constant slow forward velocity with zero vertical bob; lock shoulders and roll heel-to-toe.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.50, y: 0.88),
        p1: (x: 0.50, y: 0.74),
        p2: (x: 0.50, y: 0.60),
        p3: (x: 0.50, y: 0.46),
      ),
      aimTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.24)),
      subjectTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.24)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.34, y: 0.28),
        p1: (x: 0.36, y: 0.38),
        p2: (x: 0.42, y: 0.44),
        p3: (x: 0.50, y: 0.46),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.14, y: 0.48),
        p1: (x: 0.28, y: 0.48),
        p2: (x: 0.42, y: 0.49),
        p3: (x: 0.54, y: 0.50),
      ),
      aimSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.52)),
      subjectSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.08)),
      subjectHeightNormalized: 0.56,
      fovDegrees: 46,
    ),
    hudGuide: DepthBracketGuide(
      isPushIn: true,
      scaleDelta: 0.24,
      paceLabel: 'PUSH IN • STEADY GLIDE',
    ),
  ),

  // 02. Slow Pull-Back Reveal
  CameraMovementSpec(
    type: MovementType.slowPullBackReveal,
    summary:
        'Controlled backward retreat opening from an intimate detail into environmental scale.',
    physicsNote:
        'Rearward ninja walk; keep core centered over hips and pre-clear obstacles behind you.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.50, y: 0.40),
        p1: (x: 0.50, y: 0.54),
        p2: (x: 0.50, y: 0.70),
        p3: (x: 0.50, y: 0.88),
      ),
      aimTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.22)),
      subjectTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.22)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.50, y: 0.34),
        p1: (x: 0.58, y: 0.28),
        p2: (x: 0.66, y: 0.20),
        p3: (x: 0.72, y: 0.14),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.58, y: 0.48),
        p1: (x: 0.44, y: 0.50),
        p2: (x: 0.28, y: 0.54),
        p3: (x: 0.12, y: 0.58),
      ),
      aimSidePath: CubicBezier2D.stationary((x: 0.76, y: 0.46)),
      subjectSidePath: CubicBezier2D.stationary((x: 0.76, y: 0.08)),
      subjectHeightNormalized: 0.52,
      fovDegrees: 58,
    ),
    hudGuide: DepthBracketGuide(
      isPushIn: false,
      scaleDelta: 0.26,
      paceLabel: 'PULL BACK • OPEN SPACE',
    ),
  ),

  // 03. 180° Parallax Orbit
  CameraMovementSpec(
    type: MovementType.parallaxOrbit180,
    summary:
        'Semicircular arc around a pinned subject so background depth shifts dramatically.',
    physicsNote:
        'Keep the subject centered on the middle crosshair while stepping laterally around a fixed radius.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.16, y: 0.52),
        p1: (x: 0.16, y: 0.90),
        p2: (x: 0.84, y: 0.90),
        p3: (x: 0.84, y: 0.52),
      ),
      aimTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.44)),
      subjectTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.44)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.36, y: 0.44),
        p1: (x: 0.44, y: 0.58),
        p2: (x: 0.56, y: 0.58),
        p3: (x: 0.64, y: 0.44),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.22, y: 0.50),
        p1: (x: 0.36, y: 0.54),
        p2: (x: 0.52, y: 0.54),
        p3: (x: 0.72, y: 0.50),
      ),
      aimSidePath: CubicBezier2D.stationary((x: 0.50, y: 0.50)),
      subjectSidePath: CubicBezier2D.stationary((x: 0.50, y: 0.08)),
      subjectHeightNormalized: 0.58,
      fovDegrees: 50,
    ),
    hudGuide: DirectionalVectorGuide(
      dx: 1.0,
      dy: 0.0,
      isCurvedOrbit: true,
      paceLabel: 'ORBIT 180° • LOCK CENTER',
    ),
  ),

  // 04. Low-Angle Tracking
  CameraMovementSpec(
    type: MovementType.lowAngleTracking,
    summary:
        'Knee-height parallel glide pacing a moving subject to amplify stature and momentum.',
    physicsNote:
        'Hold phone inverted near knee level with elbows locked; match the subject cadence stride-for-stride.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.16, y: 0.78),
        p1: (x: 0.38, y: 0.76),
        p2: (x: 0.62, y: 0.74),
        p3: (x: 0.84, y: 0.72),
      ),
      aimTopPath: CubicBezier2D(
        p0: (x: 0.24, y: 0.36),
        p1: (x: 0.44, y: 0.36),
        p2: (x: 0.64, y: 0.36),
        p3: (x: 0.82, y: 0.36),
      ),
      subjectTopPath: CubicBezier2D(
        p0: (x: 0.24, y: 0.36),
        p1: (x: 0.44, y: 0.36),
        p2: (x: 0.64, y: 0.36),
        p3: (x: 0.82, y: 0.36),
      ),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.42, y: 0.36),
        p1: (x: 0.62, y: 0.36),
        p2: (x: 0.78, y: 0.36),
        p3: (x: 0.94, y: 0.36),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.14, y: 0.18),
        p1: (x: 0.36, y: 0.18),
        p2: (x: 0.58, y: 0.18),
        p3: (x: 0.80, y: 0.18),
      ),
      aimSidePath: CubicBezier2D(
        p0: (x: 0.30, y: 0.44),
        p1: (x: 0.50, y: 0.44),
        p2: (x: 0.70, y: 0.44),
        p3: (x: 0.90, y: 0.44),
      ),
      subjectSidePath: CubicBezier2D(
        p0: (x: 0.22, y: 0.08),
        p1: (x: 0.42, y: 0.08),
        p2: (x: 0.62, y: 0.08),
        p3: (x: 0.82, y: 0.08),
      ),
      subjectHeightNormalized: 0.60,
      fovDegrees: 62,
    ),
    hudGuide: DirectionalVectorGuide(
      dx: 1.0,
      dy: 0.0,
      paceLabel: 'LOW TRACK • MATCH STRIDE',
    ),
  ),

  // 05. Foreground Wipe Reveal
  CameraMovementSpec(
    type: MovementType.foregroundWipeReveal,
    summary:
        'Lateral slide emerging cleanly past a dark pillar, doorway, or fender to unveil the subject.',
    physicsNote:
        'Start 20cm behind the foreground obstruction so the out-of-focus edge sweeps smoothly off-frame.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.18, y: 0.84),
        p1: (x: 0.36, y: 0.80),
        p2: (x: 0.58, y: 0.76),
        p3: (x: 0.80, y: 0.72),
      ),
      aimTopPath: CubicBezier2D(
        p0: (x: 0.32, y: 0.52),
        p1: (x: 0.46, y: 0.40),
        p2: (x: 0.56, y: 0.32),
        p3: (x: 0.58, y: 0.26),
      ),
      subjectTopPath: CubicBezier2D.stationary((x: 0.58, y: 0.26)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.46, y: 0.30),
        p1: (x: 0.52, y: 0.36),
        p2: (x: 0.58, y: 0.42),
        p3: (x: 0.64, y: 0.48),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.16, y: 0.44),
        p1: (x: 0.28, y: 0.44),
        p2: (x: 0.40, y: 0.44),
        p3: (x: 0.52, y: 0.44),
      ),
      aimSidePath: CubicBezier2D.stationary((x: 0.78, y: 0.48)),
      subjectSidePath: CubicBezier2D.stationary((x: 0.78, y: 0.08)),
      subjectHeightNormalized: 0.56,
      fovDegrees: 52,
    ),
    hudGuide: DirectionalVectorGuide(
      dx: 1.0,
      dy: 0.0,
      hasForegroundWipeEdge: true,
      paceLabel: 'SLIDE RIGHT • CLEAR EDGE',
    ),
  ),

  // 06. Crane / Jib Tilt-Up
  CameraMovementSpec(
    type: MovementType.craneJibTiltUp,
    summary:
        'Fluid vertical boom from ground level upward while tilting up to crown the subject against sky or architecture.',
    physicsNote:
        'Begin in a deep squat and stand steadily using your legs while gently pitching the top edge back.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.50, y: 0.80),
        p1: (x: 0.50, y: 0.76),
        p2: (x: 0.50, y: 0.70),
        p3: (x: 0.50, y: 0.66),
      ),
      aimTopPath: CubicBezier2D(
        p0: (x: 0.50, y: 0.34),
        p1: (x: 0.50, y: 0.28),
        p2: (x: 0.50, y: 0.22),
        p3: (x: 0.50, y: 0.16),
      ),
      subjectTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.28)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.50, y: 0.38),
        p1: (x: 0.50, y: 0.42),
        p2: (x: 0.50, y: 0.48),
        p3: (x: 0.50, y: 0.54),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.22, y: 0.14),
        p1: (x: 0.24, y: 0.36),
        p2: (x: 0.26, y: 0.60),
        p3: (x: 0.28, y: 0.82),
      ),
      aimSidePath: CubicBezier2D(
        p0: (x: 0.74, y: 0.16),
        p1: (x: 0.74, y: 0.36),
        p2: (x: 0.76, y: 0.58),
        p3: (x: 0.78, y: 0.80),
      ),
      subjectSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.08)),
      subjectHeightNormalized: 0.56,
      fovDegrees: 54,
    ),
    hudGuide: VerticalPitchGuide(
      isTiltUp: true,
      startPitchDeg: -22.0,
      endPitchDeg: 18.0,
      paceLabel: 'RISE & TILT UP • STEADY BOOM',
    ),
  ),

  // 07. Whip Pan Transition
  CameraMovementSpec(
    type: MovementType.whipPanTransition,
    summary:
        'Controlled lock-on hold broken by a crisp rotational snap that creates seamless motion-blur edit points.',
    physicsNote:
        'Pivot strictly from your waist like a tripod fluid head—hold clean for 1s before snapping fast.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.74)),
      aimTopPath: CubicBezier2D(
        p0: (x: 0.20, y: 0.28),
        p1: (x: 0.24, y: 0.24),
        p2: (x: 0.76, y: 0.24),
        p3: (x: 0.84, y: 0.28),
      ),
      subjectTopPath: CubicBezier2D(
        p0: (x: 0.24, y: 0.28),
        p1: (x: 0.26, y: 0.28),
        p2: (x: 0.32, y: 0.28),
        p3: (x: 0.36, y: 0.28),
      ),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.38, y: 0.30),
        p1: (x: 0.48, y: 0.30),
        p2: (x: 0.62, y: 0.30),
        p3: (x: 0.74, y: 0.30),
      ),
      cameraSidePath: CubicBezier2D.stationary((x: 0.24, y: 0.50)),
      aimSidePath: CubicBezier2D(
        p0: (x: 0.68, y: 0.50),
        p1: (x: 0.74, y: 0.50),
        p2: (x: 0.80, y: 0.50),
        p3: (x: 0.84, y: 0.50),
      ),
      subjectSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.08)),
      subjectHeightNormalized: 0.54,
      fovDegrees: 54,
    ),
    hudGuide: DirectionalVectorGuide(
      dx: 1.0,
      dy: 0.0,
      isWhipRamp: true,
      paceLabel: 'HOLD -> SNAP WHIP RIGHT',
    ),
  ),

  // 08. Dutch Tilt Lock
  CameraMovementSpec(
    type: MovementType.dutchTiltLock,
    summary:
        'Deliberately canted horizon lock injecting unease, kinetic attitude, or architectural tension.',
    physicsNote:
        'Dial roll until the center leveler snaps amber at the target Dutch degree, then breathe slowly.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.38, y: 0.82),
        p1: (x: 0.42, y: 0.72),
        p2: (x: 0.46, y: 0.64),
        p3: (x: 0.50, y: 0.56),
      ),
      aimTopPath: CubicBezier2D.stationary((x: 0.54, y: 0.28)),
      subjectTopPath: CubicBezier2D.stationary((x: 0.54, y: 0.28)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.66, y: 0.30),
        p1: (x: 0.60, y: 0.42),
        p2: (x: 0.54, y: 0.50),
        p3: (x: 0.50, y: 0.56),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.18, y: 0.30),
        p1: (x: 0.28, y: 0.32),
        p2: (x: 0.38, y: 0.34),
        p3: (x: 0.46, y: 0.36),
      ),
      aimSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.52)),
      subjectSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.08)),
      subjectHeightNormalized: 0.58,
      fovDegrees: 56,
    ),
    hudGuide: HorizonLockGuide(
      targetRollDegrees: 14.0,
      organicBreathRadius: 0.02,
      paceLabel: 'LOCK DUTCH +14° HORIZON',
    ),
  ),

  // 09. Overhead Flat-Lay Glide
  CameraMovementSpec(
    type: MovementType.overheadFlatLayGlide,
    summary:
        'True 90° nadir bird’s-eye sweep sliding across tabletop craft, coffee ritual, or geometry.',
    physicsNote:
        'Lock phone parallel to the table surface; glide strictly from shoulder rotation without twisting wrists.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.22, y: 0.50),
        p1: (x: 0.40, y: 0.48),
        p2: (x: 0.60, y: 0.52),
        p3: (x: 0.78, y: 0.50),
      ),
      aimTopPath: CubicBezier2D(
        p0: (x: 0.24, y: 0.50),
        p1: (x: 0.42, y: 0.50),
        p2: (x: 0.60, y: 0.50),
        p3: (x: 0.78, y: 0.50),
      ),
      subjectTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.50)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.34, y: 0.72),
        p1: (x: 0.44, y: 0.60),
        p2: (x: 0.50, y: 0.52),
        p3: (x: 0.54, y: 0.46),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.24, y: 0.88),
        p1: (x: 0.42, y: 0.88),
        p2: (x: 0.60, y: 0.88),
        p3: (x: 0.78, y: 0.88),
      ),
      aimSidePath: CubicBezier2D(
        p0: (x: 0.24, y: 0.28),
        p1: (x: 0.42, y: 0.28),
        p2: (x: 0.60, y: 0.28),
        p3: (x: 0.78, y: 0.28),
      ),
      subjectSidePath: CubicBezier2D.stationary((x: 0.50, y: 0.28)),
      subjectHeightNormalized: 0.14,
      fovDegrees: 48,
      topFloorLabel: 'NADIR 90° / TABLETOP PLANE',
      sideElevationLabel: 'SIDE PROFILE / OVERHEAD RIG',
    ),
    hudGuide: DirectionalVectorGuide(
      dx: 1.0,
      dy: 0.0,
      paceLabel: 'GLIDE 90° FLAT • LEVEL LENS',
    ),
  ),

  // 10. Handheld Static Breath
  CameraMovementSpec(
    type: MovementType.handheldStaticBreath,
    summary:
        'Anchored cinema verité frame carrying micro-organic human breathing rather than sterile lock-off.',
    physicsNote:
        'Tuck elbows into ribs, brace camera strap/grip with both hands, and exhale evenly through the take.',
    defaultKinematics: ShotBlockingKinematics(
      cameraTopPath: CubicBezier2D(
        p0: (x: 0.49, y: 0.76),
        p1: (x: 0.51, y: 0.75),
        p2: (x: 0.49, y: 0.74),
        p3: (x: 0.50, y: 0.75),
      ),
      aimTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.28)),
      subjectTopPath: CubicBezier2D.stationary((x: 0.50, y: 0.28)),
      subjectGazeTopPath: CubicBezier2D(
        p0: (x: 0.68, y: 0.28),
        p1: (x: 0.62, y: 0.40),
        p2: (x: 0.56, y: 0.48),
        p3: (x: 0.50, y: 0.52),
      ),
      cameraSidePath: CubicBezier2D(
        p0: (x: 0.22, y: 0.50),
        p1: (x: 0.22, y: 0.52),
        p2: (x: 0.22, y: 0.49),
        p3: (x: 0.22, y: 0.50),
      ),
      aimSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.52)),
      subjectSidePath: CubicBezier2D.stationary((x: 0.74, y: 0.08)),
      subjectHeightNormalized: 0.56,
      fovDegrees: 42,
    ),
    hudGuide: HorizonLockGuide(
      targetRollDegrees: 0.0,
      organicBreathRadius: 0.035,
      paceLabel: 'HOLD STILL • ORGANIC BREATH',
    ),
  ),
];
