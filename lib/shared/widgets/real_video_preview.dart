import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import 'animated_footage_preview.dart';

/// Streams a real muted looping HD MP4 preview (`videoUrl`) with smooth crossfade
/// over the bundled [posterAsset] fallback (`AnimatedFootagePreview`).
///
/// - Automatically falls back to the animated poster still if offline, if the
///   network clip fails, or inside headless widget tests (`TestWidgetsFlutterBinding`).
/// - Supports live [isPlaying] pause/resume and [playbackSpeed] (`0.5x` / `1x`) sync.
/// - Disposes superseded controllers safely using an initialization token.
class RealVideoPreview extends StatefulWidget {
  const RealVideoPreview({
    super.key,
    required this.videoUrl,
    required this.posterAsset,
    required this.movementType,
    this.isPlaying = true,
    this.playbackSpeed = 1.0,
    this.borderRadius = BorderRadius.zero,
    this.showLiveBadge = true,
    this.externalAnimation,
    this.enableVideo,
  });

  final String videoUrl;
  final String posterAsset;
  final MovementType movementType;
  final bool isPlaying;
  final double playbackSpeed;
  final BorderRadius borderRadius;
  final bool showLiveBadge;
  final Animation<double>? externalAnimation;

  /// Optional override. When `null`, auto-disables only under headless widget tests.
  final bool? enableVideo;

  @override
  State<RealVideoPreview> createState() => _RealVideoPreviewState();
}

class _RealVideoPreviewState extends State<RealVideoPreview> {
  VideoPlayerController? _controller;
  bool _isReady = false;
  int _initToken = 0;

  bool get _shouldUseVideo {
    if (widget.enableVideo != null) return widget.enableVideo!;
    final String bindingName = WidgetsBinding.instance.runtimeType.toString();
    return !bindingName.contains('Test');
  }

  @override
  void initState() {
    super.initState();
    if (_shouldUseVideo && widget.videoUrl.isNotEmpty) {
      _initializeVideo(widget.videoUrl);
    }
  }

  @override
  void didUpdateWidget(covariant RealVideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.videoUrl != widget.videoUrl ||
        oldWidget.enableVideo != widget.enableVideo) {
      _disposeController();
      if (_shouldUseVideo && widget.videoUrl.isNotEmpty) {
        _initializeVideo(widget.videoUrl);
      }
      return;
    }

    final VideoPlayerController? ctrl = _controller;
    if (ctrl == null || !_isReady) return;

    if (oldWidget.playbackSpeed != widget.playbackSpeed) {
      ctrl.setPlaybackSpeed(widget.playbackSpeed.clamp(0.25, 2.0)).catchError((_) {});
    }
    if (oldWidget.isPlaying != widget.isPlaying) {
      if (widget.isPlaying) {
        ctrl.play().catchError((_) {});
      } else {
        ctrl.pause().catchError((_) {});
      }
    }
  }

  Future<void> _initializeVideo(String url) async {
    final int token = ++_initToken;
    VideoPlayerController? created;
    try {
      created = VideoPlayerController.networkUrl(
        Uri.parse(url),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      await created.initialize();
      if (!mounted || token != _initToken) {
        await created.dispose();
        return;
      }
      await created.setLooping(true);
      await created.setVolume(0.0);
      await created.setPlaybackSpeed(widget.playbackSpeed.clamp(0.25, 2.0));
      if (widget.isPlaying) {
        await created.play();
      }
      if (!mounted || token != _initToken) {
        await created.dispose();
        return;
      }
      setState(() {
        _controller = created;
        _isReady = true;
      });
    } catch (_) {
      await created?.dispose();
      if (mounted && token == _initToken) {
        setState(() {
          _controller = null;
          _isReady = false;
        });
      }
    }
  }

  void _disposeController() {
    _initToken++;
    final VideoPlayerController? old = _controller;
    _controller = null;
    _isReady = false;
    old?.dispose();
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VideoPlayerController? ctrl = _controller;
    final Size videoSize =
        (ctrl != null && _isReady) ? ctrl.value.size : Size.zero;
    final bool hasVideoFrame =
        ctrl != null && _isReady && videoSize.width > 0 && videoSize.height > 0;

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Animated poster fallback while buffering or when offline/testing
          AnimatedFootagePreview(
            imageAsset: widget.posterAsset,
            movementType: widget.movementType,
            externalAnimation: widget.externalAnimation,
            animate: widget.isPlaying,
          ),

          // Real HD looping MP4 clip with smooth crossfade
          if (ctrl != null)
            AnimatedOpacity(
              opacity: hasVideoFrame ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              child: hasVideoFrame
                  ? FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: videoSize.width,
                        height: videoSize.height,
                        child: VideoPlayer(ctrl),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

          // Subtle HD indicator pill when live video is active
          if (widget.showLiveBadge && hasVideoFrame)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x99060608),
                  borderRadius: CinemaSpacing.radiusPill,
                  border: Border.all(
                    color: CinemaColors.glassBorder,
                    width: 0.75,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5.5,
                      height: 5.5,
                      decoration: const BoxDecoration(
                        color: CinemaColors.cinemaAmber,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'HD',
                      style: CinemaTypography.bodyPrimary.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
