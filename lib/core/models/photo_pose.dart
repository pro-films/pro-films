/// Category grouping for the visual Photo Pose Studio & blurred camera guide.
enum PoseCategory {
  selfie('Selfie'),
  standing('Standing'),
  walking('Walking'),
  graduation('Graduation'),
  seated('Seated'),
  portrait('Portrait'),
  street('Street'),
  mirror('Mirror'),
  cafe('Café'),
  couples('Couples'),
  night('Night'),
  automotive('Cars');

  const PoseCategory(this.label);
  final String label;
}

/// Articulated faceless 3D mannequin pose presets paired with real photos so
/// every pose can be previewed and aligned in 3D inside the camera viewfinder.
enum Pose3DPreset {
  standingContrapposto,
  standingPockets,
  standingArmsCrossed,
  overShoulder,
  wallLean,
  walkingStride,
  seatedSteps,
  seatedChairCross,
  cafeCup,
  selfieHighAngle,
  mirrorSelfie,
  graduationProud,
  graduationToss,
  coupleEmbrace,
  carLean,
}

/// Curated real-photo pose reference that opens directly into the live camera
/// softly blurred — or as a faceless anatomical 3D mannequin — so users can
/// align their subject into the exact frame.
class PhotoPose {
  const PhotoPose({
    required this.id,
    required this.title,
    required this.category,
    required this.imageAsset,
    required this.cueHint,
    required this.focalHint,
    required this.lightingHint,
    this.pose3d = Pose3DPreset.standingContrapposto,
  });

  final String id;
  final String title;
  final PoseCategory category;
  final String imageAsset;

  /// Ultra-short 3–5 word pose instruction (zero clutter).
  final String cueHint;
  final String focalHint;
  final String lightingHint;

  /// Matching articulated faceless 3D mannequin rig.
  final Pose3DPreset pose3d;
}
