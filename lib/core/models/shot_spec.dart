import 'camera_path.dart';
import 'cinema_enums.dart';
import 'shot_guide.dart';

/// Complete technical and directorial blueprint for a single cinematic shot.
class ShotSpec {
  const ShotSpec({
    required this.id,
    required this.title,
    required this.logline,
    required this.occasion,
    required this.movementType,
    required this.durationSeconds,
    required this.aspectRatio,
    required this.cameraAngle,
    required this.angleCategory,
    required this.lightingCondition,
    required this.speed,
    required this.focalHint,
    required this.recommendedMoodId,
    required this.operatorGuide,
    required this.subjectGuide,
    required this.proTip,
    required this.previewVideoUrl,
    this.thumbnailUrl,
    this.targetRollDegrees = 0.0,
    this.targetPitchDegrees = 0.0,
    this.customKinematics,
  });

  final String id;
  final String title;
  final String logline;
  final OccasionCategory occasion;
  final MovementType movementType;
  final double durationSeconds;
  final CinemaAspectRatio aspectRatio;

  /// Human-readable elevation/tilt label, e.g. `Knee Level / Tilt Up 15°`.
  final String cameraAngle;
  final AngleCategory angleCategory;
  final LightingCondition lightingCondition;
  final double targetRollDegrees;
  final double targetPitchDegrees;
  final MovementSpeed speed;
  final FocalLengthHint focalHint;
  final String recommendedMoodId;
  final OperatorGuide operatorGuide;
  final SubjectGuide subjectGuide;
  final String proTip;

  /// Direct verified MP4 clip URL unique to THIS specific shot.
  final String previewVideoUrl;

  /// Distinct real video-frame thumbnail URL for THIS specific shot.
  final String? thumbnailUrl;

  final ShotBlockingKinematics? customKinematics;

  /// Tabular formatted duration like `04.5s`.
  String get formattedDuration =>
      '${durationSeconds.toStringAsFixed(1).padLeft(4, '0')}s';

  /// Compact timecode string like `00:04.5`.
  String get formattedTimecodeTotal {
    final wholeSeconds = durationSeconds.floor();
    final tenths = ((durationSeconds - wholeSeconds) * 10).round().clamp(0, 9);
    final mins = (wholeSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (wholeSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs.$tenths';
  }
}
