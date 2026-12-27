import 'dart:math' as math;

import '../core/models/models.dart';
import 'camera_movements_data.dart';
import 'color_moods_data.dart';
import 'photo_poses_data.dart';
import 'templates_portraits_motors_events.dart';
import 'templates_urban_cafe_travel.dart';

export 'camera_movements_data.dart';
export 'color_moods_data.dart';
export 'photo_poses_data.dart';
export 'templates_portraits_motors_events.dart';
export 'templates_urban_cafe_travel.dart';

/// Unified offline cinematography repository for CINEGUIDE.
abstract final class CinemaLibrary {
  static final math.Random _random = math.Random();

  /// All 6 real-world occasion categories in editorial order.
  static const List<OccasionCategory> occasions = OccasionCategory.values;

  /// All 10 signature camera movements with Bezier trajectories & HUD guides.
  static const List<CameraMovementSpec> movements = kCameraMovements;

  /// All 12 calibrated live LUT presets (`ColorFilter.matrix`).
  static const List<ColorMoodPreset> colorMoods = kColorMoodPresets;

  /// All 10 hand-crafted multi-shot templates (3 distinct clips each = 30 unique shots).
  static const List<CinemaTemplate> templates = <CinemaTemplate>[
    ...kUrbanCafeTravelTemplates,
    ...kPortraitsMotorsEventsTemplates,
  ];

  /// Complete curated Photo Pose library (70 offline + 1,000+ categorized online).
  static const List<PhotoPose> poses = kPhotoPoses;

  /// Lookup pose by ID.
  static PhotoPose? poseById(String id) {
    for (final pose in poses) {
      if (pose.id == id) return pose;
    }
    return null;
  }

  /// Filter poses by optional category. Pass `null` for all poses.
  static List<PhotoPose> posesByCategory(PoseCategory? category) {
    if (category == null) return poses;
    return poses.where((p) => p.category == category).toList(growable: false);
  }

  /// Resolve the cover scene still associated with a given [ShotSpec].
  static String coverAssetForShot(ShotSpec shot) {
    for (final tpl in templates) {
      if (tpl.shots.any((s) => s.id == shot.id)) {
        return tpl.coverAsset;
      }
    }
    return featuredTemplate.coverAsset;
  }

  /// Resolve the unique HD looping MP4 preview URL owned by this [ShotSpec].
  static String previewVideoUrlForShot(ShotSpec shot) => shot.previewVideoUrl;

  /// The primary hero template displayed at the top of the Videos tab.
  static CinemaTemplate get featuredTemplate => templates.firstWhere(
        (t) => t.isFeaturedHero,
        orElse: () => templates.first,
      );

  /// Flat list of every standalone shot across all curated templates.
  static final List<ShotSpec> allShots = List<ShotSpec>.unmodifiable(
    templates.expand((template) => template.shots),
  );

  /// Lookup movement kinematics & guide spec by [MovementType].
  static CameraMovementSpec movementByType(MovementType type) {
    return movements.firstWhere((m) => m.type == type);
  }

  /// Lookup live color mood preset by ID, defaulting safely to `RAW Clean`.
  static ColorMoodPreset moodById(String id) {
    return colorMoods.firstWhere(
      (mood) => mood.id == id,
      orElse: () => colorMoods.first,
    );
  }

  /// Lookup template by ID.
  static CinemaTemplate? templateById(String id) {
    for (final template in templates) {
      if (template.id == id) return template;
    }
    return null;
  }

  /// Lookup shot by ID.
  static ShotSpec? shotById(String id) {
    for (final shot in allShots) {
      if (shot.id == id) return shot;
    }
    return null;
  }

  /// Filter templates by optional occasion. Pass `null` for all templates.
  static List<CinemaTemplate> templatesByOccasion(OccasionCategory? occasion) {
    if (occasion == null) return templates;
    return templates
        .where((template) => template.occasion == occasion)
        .toList(growable: false);
  }

  /// Multi-facet filter powering search & filtering.
  static List<ShotSpec> filterShots({
    MovementType? movement,
    AngleCategory? angle,
    LightingCondition? lighting,
    OccasionCategory? occasion,
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    return allShots.where((shot) {
      if (movement != null && shot.movementType != movement) return false;
      if (angle != null && shot.angleCategory != angle) return false;
      if (lighting != null && shot.lightingCondition != lighting) return false;
      if (occasion != null && shot.occasion != occasion) return false;

      if (normalizedQuery.isNotEmpty) {
        final haystack = '${shot.title} ${shot.logline} '
                '${shot.occasion.label} ${shot.movementType.displayName} '
                '${shot.cameraAngle} ${shot.lightingCondition.label}'
            .toLowerCase();
        return haystack.contains(normalizedQuery);
      }

      return true;
    }).toList(growable: false);
  }

  /// Picks a random cinematic shot for the "Shot Idea Dice" feature.
  static ShotSpec rollRandomShot({
    OccasionCategory? occasion,
    String? excludeShotId,
  }) {
    final pool = occasion == null
        ? allShots
        : allShots.where((s) => s.occasion == occasion).toList(growable: false);
    final effectivePool = pool.isEmpty ? allShots : pool;

    if (effectivePool.length == 1) return effectivePool.first;

    final filtered = excludeShotId == null
        ? effectivePool
        : effectivePool
            .where((s) => s.id != excludeShotId)
            .toList(growable: false);
    final drawPool = filtered.isEmpty ? effectivePool : filtered;

    return drawPool[_random.nextInt(drawPool.length)];
  }
}
