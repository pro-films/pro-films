/// Category grouping for the visual Photo Pose Studio & blurred camera guide.
enum PoseCategory {
  portrait('Portrait'),
  street('Street'),
  seated('Seated'),
  mirror('Mirror'),
  cafe('Café'),
  couples('Couples'),
  night('Night'),
  automotive('Cars');

  const PoseCategory(this.label);
  final String label;
}

/// Curated real-photo pose reference that opens directly into the live camera
/// softly blurred so users can align their subject into the exact frame.
class PhotoPose {
  const PhotoPose({
    required this.id,
    required this.title,
    required this.category,
    required this.imageAsset,
    required this.cueHint,
    required this.focalHint,
    required this.lightingHint,
  });

  final String id;
  final String title;
  final PoseCategory category;
  final String imageAsset;

  /// Ultra-short 3–5 word pose instruction (zero clutter).
  final String cueHint;
  final String focalHint;
  final String lightingHint;
}
