/// Category grouping for the visual Photo Pose Guide.
enum PoseCategory {
  selfie('Selfie'),
  standing('Standing'),
  walking('Walking'),
  seated('Seated'),
  graduation('Graduation'),
  friends('Friends'),
  couples('Couples'),
  portrait('Portrait'),
  cafe('Café'),
  mirror('Mirror'),
  street('Street'),
  automotive('Cars');

  const PoseCategory(this.label);
  final String label;
}

/// Curated real-photo pose reference that opens directly inside the live
/// camera so users can match the exact angle and posture.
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

  /// Friendly 4–6 word pose tip accurately matching the photo.
  final String cueHint;
  final String focalHint;
  final String lightingHint;
}
