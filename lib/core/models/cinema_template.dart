import 'cinema_enums.dart';
import 'shot_spec.dart';

/// A curated multi-shot sequence (3–5 shots) that cuts together into a cohesive
/// 15–30 second cinematic edit.
class CinemaTemplate {
  const CinemaTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.coverAsset,
    required this.occasion,
    required this.difficulty,
    required this.aspectRatio,
    required this.primaryMoodId,
    required this.signatureMovement,
    required this.editorialNote,
    required this.shots,
    this.isFeaturedHero = false,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Bundled photorealistic cover still displayed across cards and animated previews.
  final String coverAsset;
  final OccasionCategory occasion;
  final ShotDifficulty difficulty;
  final CinemaAspectRatio aspectRatio;
  final String primaryMoodId;
  final MovementType signatureMovement;
  final String editorialNote;
  final List<ShotSpec> shots;
  final bool isFeaturedHero;

  int get shotCount => shots.length;

  double get totalDurationSeconds =>
      shots.fold<double>(0.0, (sum, shot) => sum + shot.durationSeconds);

  String get formattedTotalDuration {
    final rounded = totalDurationSeconds.round();
    return '${rounded}s';
  }

  /// Crisp card metadata line, e.g. `4 SHOTS • 19s • 2.39:1`.
  String get metadataLine =>
      '$shotCount SHOTS • $formattedTotalDuration • ${aspectRatio.label}';
}
