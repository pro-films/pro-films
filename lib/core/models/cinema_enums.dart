/// Six core real-world cinematography occasions for filtering and discovery.
enum OccasionCategory {
  streetUrbanNight(
    code: 'URB-01',
    label: 'Street & Urban Night',
    shortLabel: 'Street Night',
    tagline: 'Sodium vapor, wet asphalt reflections, and lone-figure framing.',
  ),
  coffeeFoodAesthetics(
    code: 'CAF-02',
    label: 'Coffee & Food Aesthetics',
    shortLabel: 'Coffee & Food',
    tagline: 'Tactile steam, raking window light, and deliberate hand choreography.',
  ),
  soloTravelLandscapes(
    code: 'TRV-03',
    label: 'Solo Travel & Landscapes',
    shortLabel: 'Solo Travel',
    tagline: 'Human scale against vast horizons and quiet transit geometry.',
  ),
  couplesPortraits(
    code: 'PRT-04',
    label: 'Couples & Portraits',
    shortLabel: 'Portraits',
    tagline: 'Unforced eyelines, dusk silhouettes, and cinema verité movement.',
  ),
  carBikeRollers(
    code: 'MTR-05',
    label: 'Car & Bike Rollers',
    shortLabel: 'Cars & Bikes',
    tagline: 'Asphalt-skimming speed, parallax bodywork, and exhaust atmosphere.',
  ),
  eventsCelebrations(
    code: 'EVT-06',
    label: 'Events & Celebrations',
    shortLabel: 'Events',
    tagline: 'Candlelit intimacy, rhythmic whip transitions, and raw kinetic energy.',
  );

  const OccasionCategory({
    required this.code,
    required this.label,
    required this.shortLabel,
    required this.tagline,
  });

  final String code;
  final String label;
  final String shortLabel;
  final String tagline;
}

/// Ten signature camera movements with dedicated Bezier kinematics and HUD guides.
enum MovementType {
  dollyPushIn(
    code: 'MOV-01',
    displayName: 'Dolly Push-In',
    shortTag: 'PUSH-IN',
  ),
  slowPullBackReveal(
    code: 'MOV-02',
    displayName: 'Slow Pull-Back Reveal',
    shortTag: 'PULL-BACK',
  ),
  parallaxOrbit180(
    code: 'MOV-03',
    displayName: '180° Parallax Orbit',
    shortTag: '180° ORBIT',
  ),
  lowAngleTracking(
    code: 'MOV-04',
    displayName: 'Low-Angle Tracking',
    shortTag: 'LOW TRACK',
  ),
  foregroundWipeReveal(
    code: 'MOV-05',
    displayName: 'Foreground Wipe Reveal',
    shortTag: 'FG WIPE',
  ),
  craneJibTiltUp(
    code: 'MOV-06',
    displayName: 'Crane / Jib Tilt-Up',
    shortTag: 'JIB TILT',
  ),
  whipPanTransition(
    code: 'MOV-07',
    displayName: 'Whip Pan Transition',
    shortTag: 'WHIP PAN',
  ),
  dutchTiltLock(
    code: 'MOV-08',
    displayName: 'Dutch Tilt Lock',
    shortTag: 'DUTCH LOCK',
  ),
  overheadFlatLayGlide(
    code: 'MOV-09',
    displayName: 'Overhead Flat-Lay Glide',
    shortTag: 'OVERHEAD',
  ),
  handheldStaticBreath(
    code: 'MOV-10',
    displayName: 'Handheld Static Breath',
    shortTag: 'STATIC BREATH',
  );

  const MovementType({
    required this.code,
    required this.displayName,
    required this.shortTag,
  });

  final String code;
  final String displayName;
  final String shortTag;
}

/// Cinema framing ratios used for live viewfinder letterbox masks.
enum CinemaAspectRatio {
  vertical9x16(label: '9:16', ratio: 9 / 16),
  widescreen16x9(label: '16:9', ratio: 16 / 9),
  anamorphic239(label: '2.39:1', ratio: 2.39);

  const CinemaAspectRatio({required this.label, required this.ratio});

  final String label;
  final double ratio;
}

/// Physical velocity profile for camera motion guides and pacing dot speed.
enum MovementSpeed {
  slowGlide(label: 'Slow Glide', velocityFactor: 0.65),
  measuredPace(label: 'Measured Pace', velocityFactor: 1.0),
  dynamicMove(label: 'Dynamic', velocityFactor: 1.35),
  whipFast(label: 'Whip Fast', velocityFactor: 2.0),
  staticBreath(label: 'Static Breath', velocityFactor: 0.35);

  const MovementSpeed({required this.label, required this.velocityFactor});

  final String label;
  final double velocityFactor;
}

/// Lens focal hint mapped to mobile camera zoom presets.
enum FocalLengthHint {
  ultraWide05x(label: '0.5x Wide', focalMm: '13mm', zoomMultiplier: 0.5),
  main1x(label: '1x Main', focalMm: '24mm', zoomMultiplier: 1.0),
  portrait2x(label: '2x Portrait', focalMm: '50mm', zoomMultiplier: 2.0);

  const FocalLengthHint({
    required this.label,
    required this.focalMm,
    required this.zoomMultiplier,
  });

  final String label;
  final String focalMm;
  final double zoomMultiplier;

  String get specLabel => '${zoomMultiplier == 0.5 ? '0.5x' : '${zoomMultiplier.toInt()}x'} / $focalMm';
}

/// Template execution complexity badge.
enum ShotDifficulty {
  essential('ESSENTIAL'),
  intermediate('INTERMEDIATE'),
  advanced('ADVANCED');

  const ShotDifficulty(this.label);
  final String label;
}

/// Searchable lighting condition metadata for the Idea Vault.
enum LightingCondition {
  goldenHour('Golden Hour'),
  neonNight('Neon & Practicals'),
  windowDiffused('Window Diffused'),
  overcastSoft('Overcast Soft'),
  hardBacklight('Hard Backlight'),
  ambientCandle('Warm Practicals');

  const LightingCondition(this.label);
  final String label;
}

/// Normalized camera elevation/roll grouping for Idea Vault filtering.
enum AngleCategory {
  lowAngle('Low Angle'),
  eyeLevel('Eye Level'),
  chestLevel('Chest / Waist'),
  craneVertical('Vertical Rise'),
  overheadNadir('Overhead 90°'),
  dutchRoll('Dutch Roll');

  const AngleCategory(this.label);
  final String label;
}
