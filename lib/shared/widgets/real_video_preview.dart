import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';

/// Streams a real muted looping HD MP4 preview (`videoUrl`) with smooth crossfade
/// over a clean still [posterAsset] frame (never a fake sliding image animation).
///
/// - Uses [ValueListenableBuilder] directly on [VideoPlayerController] so Android
///   ExoPlayer surface dimensions and readiness trigger an immediate rebuild.
/// - Gracefully shows the still poster if offline, if the stream fails, or under
///   headless widget tests (`TestWidgetsFlutterBinding`).
/// - Supports live [isPlaying] pause/resume and [playbackSpeed] (`0.5x` / `1x`).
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
      ctrl
          .setPlaybackSpeed(widget.playbackSpeed.clamp(0.25, 2.0))
          .catchError((_) {});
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

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Clean still poster underneath while buffering (never a sliding photo hack)
          Image.asset(
            widget.posterAsset,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: CinemaColors.surfaceElevated,
            ),
          ),

          // Live hardware-decoded HD MP4 video driven directly by ExoPlayer value updates
          if (ctrl != null)
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: ctrl,
              builder: (context, val, _) {
                final bool ready = val.isInitialized && !val.hasError;
                final double vw = val.size.width > 0 ? val.size.width : 1280.0;
                final double vh = val.size.height > 0 ? val.size.height : 720.0;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedOpacity(
                      opacity: ready ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 340),
                      curve: Curves.easeOutCubic,
                      child: ready
                          ? FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: vw,
                                height: vh,
                                child: VideoPlayer(ctrl),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (widget.showLiveBadge && ready)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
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
                );
              },
            ),
        ],
      ),
    );
  }
}
