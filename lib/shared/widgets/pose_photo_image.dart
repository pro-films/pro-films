import 'package:flutter/material.dart';

import '../../core/models/photo_pose.dart';
import '../../core/theme/theme.dart';

/// Displays either a bundled offline pose asset or a fast memory-cached Pexels
/// pose image, cleanly falling back in headless widget tests or when offline.
class PosePhotoImage extends StatelessWidget {
  const PosePhotoImage({
    super.key,
    required this.pose,
    this.fit = BoxFit.cover,
    this.cacheWidth = 640,
  });

  final PhotoPose pose;
  final BoxFit fit;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final bool isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');

    if (pose.isNetwork && !isTest) {
      return Image.network(
        pose.imageUrl!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        headers: const <String, String>{'User-Agent': 'Mozilla/5.0'},
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) return child;
          return const ColoredBox(color: CinemaColors.surfaceElevated);
        },
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    if (pose.imageAsset.isNotEmpty) {
      return Image.asset(
        pose.imageAsset,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: CinemaColors.surfaceElevated,
        ),
      );
    }
    return const ColoredBox(color: CinemaColors.surfaceElevated);
  }
}
