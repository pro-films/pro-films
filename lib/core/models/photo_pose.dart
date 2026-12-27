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
///
/// Supports both bundled offline assets ([imageAsset]) and high-volume
/// categorized Pexels photography ([imageUrl]).
class PhotoPose {
  const PhotoPose({
    required this.id,
    required this.title,
    required this.category,
    this.imageAsset = '',
    this.imageUrl,
    required this.cueHint,
    required this.focalHint,
    required this.lightingHint,
  });

  final String id;
  final String title;
  final PoseCategory category;
  final String imageAsset;
  final String? imageUrl;

  /// Friendly pose tip accurately describing the photo.
  final String cueHint;
  final String focalHint;
  final String lightingHint;

  bool get isNetwork => imageUrl != null && imageUrl!.isNotEmpty;

  String get uniqueImageKey => isNetwork ? imageUrl! : imageAsset;
}
