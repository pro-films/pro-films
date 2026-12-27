import 'dart:io';

import 'package:cineguide/core/models/models.dart';
import 'package:cineguide/data/cinema_library.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CinemaLibrary integrity', () {
    test('covers all 6 occasion categories with at least 1 template each', () {
      expect(CinemaLibrary.occasions.length, 6);
      for (final occasion in CinemaLibrary.occasions) {
        final list = CinemaLibrary.templatesByOccasion(occasion);
        expect(
          list.length,
          greaterThanOrEqualTo(1),
          reason: '${occasion.label} must have >= 1 template',
        );
      }
    });

    test('contains 10 curated templates with 3 distinct working clips each (30 unique shots)', () {
      expect(CinemaLibrary.templates.length, 10);
      expect(CinemaLibrary.allShots.length, 30);

      final seenShotIds = <String>{};
      final seenShotVideos = <String>{};
      final seenShotThumbs = <String>{};
      for (final template in CinemaLibrary.templates) {
        expect(
          template.shots.length,
          3,
          reason: '${template.title} must contain 3 distinct clips',
        );
        expect(template.totalDurationSeconds, greaterThan(0));
        expect(CinemaLibrary.moodById(template.primaryMoodId).id, template.primaryMoodId);

        for (final shot in template.shots) {
          expect(
            seenShotIds.add(shot.id),
            isTrue,
            reason: 'Duplicate shot ID found: ${shot.id}',
          );
          expect(shot.previewVideoUrl, startsWith('https://assets.mixkit.co/videos/'));
          expect(shot.previewVideoUrl, endsWith('.mp4'));
          expect(
            seenShotVideos.add(shot.previewVideoUrl),
            isTrue,
            reason: 'Duplicate clip video URL found: ${shot.previewVideoUrl}',
          );
          expect(shot.thumbnailUrl, isNotNull);
          expect(shot.thumbnailUrl, startsWith('https://assets.mixkit.co/videos/'));
          expect(
            seenShotThumbs.add(shot.thumbnailUrl!),
            isTrue,
            reason: 'Duplicate clip thumbnail URL found: ${shot.thumbnailUrl}',
          );
        }
      }

      expect(CinemaLibrary.featuredTemplate.isFeaturedHero, isTrue);
    });

    test('defines all 10 movements with valid normalized Bezier kinematics', () {
      expect(CinemaLibrary.movements.length, MovementType.values.length);
      expect(CinemaLibrary.movements.length, 10);

      for (final type in MovementType.values) {
        final spec = CinemaLibrary.movementByType(type);
        final kin = spec.defaultKinematics;

        for (final t in <double>[0.0, 0.5, 1.0]) {
          for (final point in <BlueprintPoint>[
            kin.cameraTopPath.evaluate(t),
            kin.aimTopPath.evaluate(t),
            kin.subjectTopPath.evaluate(t),
            kin.subjectGazeTopPath.evaluate(t),
            kin.cameraSidePath.evaluate(t),
            kin.aimSidePath.evaluate(t),
            kin.subjectSidePath.evaluate(t),
          ]) {
            expect(point.x, inInclusiveRange(0.0, 1.0));
            expect(point.y, inInclusiveRange(0.0, 1.0));
          }
        }

        // Exhaustive check on sealed HUD guide spec.
        final String label = switch (spec.hudGuide) {
          DirectionalVectorGuide(:final paceLabel) => paceLabel,
          DepthBracketGuide(:final paceLabel) => paceLabel,
          VerticalPitchGuide(:final paceLabel) => paceLabel,
          HorizonLockGuide(:final paceLabel) => paceLabel,
        };
        expect(label, isNotEmpty);
      }
    });

    test('defines 12 valid 20-element ColorFilter LUT matrices', () {
      expect(CinemaLibrary.colorMoods.length, 12);

      for (final mood in CinemaLibrary.colorMoods) {
        expect(mood.matrix.length, 20, reason: '${mood.name} must have 20 values');
        expect(mood.matrix[18], 1.0, reason: '${mood.name} must keep alpha=1.0');
        expect(mood.swatchColors.length, 3);
      }
    });

    test('every shot has complete operator/subject guides and sorted cues', () {
      for (final shot in CinemaLibrary.allShots) {
        expect(shot.operatorGuide.stanceAndGrip, isNotEmpty);
        expect(shot.operatorGuide.startPosition, isNotEmpty);
        expect(shot.operatorGuide.movementPath, isNotEmpty);
        expect(shot.operatorGuide.endFrame, isNotEmpty);
        expect(shot.operatorGuide.quickChecklist, isNotEmpty);
        expect(shot.proTip, isNotEmpty);

        expect(shot.subjectGuide.talentCueCardSteps.length, 3);
        expect(shot.subjectGuide.timedCues.length, greaterThanOrEqualTo(2));

        double previous = -0.1;
        for (final cue in shot.subjectGuide.timedCues) {
          expect(cue.timestampSeconds, greaterThan(previous));
          expect(cue.timestampSeconds, lessThanOrEqualTo(shot.durationSeconds));
          expect(cue.action, isNotEmpty);
          expect(cue.hudBanner, isNotEmpty);
          previous = cue.timestampSeconds;
        }

        if (shot.movementType == MovementType.dutchTiltLock) {
          expect(
            shot.targetRollDegrees,
            isNot(0.0),
            reason: '${shot.id} is Dutch Tilt Lock so needs non-zero targetRollDegrees',
          );
        }
      }
    });

    test('filtering and Shot Idea Dice return valid results', () {
      final nightOrbits = CinemaLibrary.filterShots(
        occasion: OccasionCategory.streetUrbanNight,
        movement: MovementType.parallaxOrbit180,
      );
      expect(nightOrbits, isNotEmpty);

      final random = CinemaLibrary.rollRandomShot(
        occasion: OccasionCategory.coffeeFoodAesthetics,
        excludeShotId: 'gcr_01',
      );
      expect(random.occasion, OccasionCategory.coffeeFoodAesthetics);
      expect(random.id, isNot('gcr_01'));
    });

    test('every template has a unique HD MP4 URL and all 1,070+ photo poses are unique and valid', () {
      final seenVideoUrls = <String>{};
      for (final template in CinemaLibrary.templates) {
        expect(template.coverAsset, startsWith('assets/images/scenes/'));
        expect(template.coverAsset, endsWith('.jpg'));
        expect(
          template.previewVideoUrl,
          startsWith('https://assets.mixkit.co/videos/'),
        );
        expect(template.previewVideoUrl, endsWith('.mp4'));
        expect(
          seenVideoUrls.add(template.previewVideoUrl),
          isTrue,
          reason: 'Duplicate video URL: ${template.previewVideoUrl}',
        );
      }

      expect(CinemaLibrary.poses.length, greaterThanOrEqualTo(1070));
      final seenPoseIds = <String>{};
      final seenKeys = <String>{};
      int localCount = 0;
      int networkCount = 0;
      for (final pose in CinemaLibrary.poses) {
        expect(seenPoseIds.add(pose.id), isTrue, reason: 'Dup id ${pose.id}');
        expect(seenKeys.add(pose.uniqueImageKey), isTrue,
            reason: 'Dup image ${pose.uniqueImageKey}');
        expect(pose.cueHint, isNotEmpty);
        if (pose.isNetwork) {
          expect(pose.imageUrl, startsWith('https://images.pexels.com/'));
          networkCount++;
        } else {
          expect(pose.imageAsset, startsWith('assets/images/poses/'));
          expect(pose.imageAsset, endsWith('.jpg'));
          final file = File(pose.imageAsset);
          expect(file.existsSync(), isTrue, reason: 'Missing file ${pose.imageAsset}');
          expect(file.lengthSync(), greaterThan(15000),
              reason: 'Corrupt/tiny file ${pose.imageAsset}');
          localCount++;
        }
      }
      expect(localCount, 70);
      expect(networkCount, greaterThanOrEqualTo(1000));

      expect(PoseCategory.values.length, 12);
      for (final category in PoseCategory.values) {
        expect(
          CinemaLibrary.posesByCategory(category).length,
          greaterThanOrEqualTo(50),
          reason: '${category.label} must have >= 50 poses',
        );
      }
    });
  });
}
