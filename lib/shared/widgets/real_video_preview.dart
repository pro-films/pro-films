import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';

/// Streams a real muted looping MP4 preview (`videoUrl`) with smooth crossfade
/// over its own real video-frame [posterUrl] (or bundled [posterAsset] fallback).
///
/// - Sends a standard `User-Agent` header so Mixkit CDN serves streams reliably
///   to Android ExoPlayer.
/// - Shows a compact buffering spinner pill while loading, switching to `LIVE`
///   with an amber dot once hardware playback begins.
/// - Automatically disables network video playback under headless widget tests.
class RealVideoPreview extends StatefulWidget {
  const RealVideoPreview({
    super.key,
    required this.videoUrl,
    required this.posterAsset,
    required this.movementType,
    this.posterUrl,
    this.isPlaying = true,
    this.playbackSpeed = 1.0,
    this.borderRadius = BorderRadius.zero,
    this.showLiveBadge = true,
    this.externalAnimation,
    this.enableVideo,
  });

  final String videoUrl;
  final String posterAsset;
  final String? posterUrl;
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
  bool _hasError = false;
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
        httpHeaders: const <String, String>{'User-Agent': 'Mozilla/5.0'},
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
        _hasError = false;
      });
    } catch (_) {
      await created?.dispose();
      if (mounted && token == _initToken) {
        setState(() {
          _controller = null;
          _isReady = false;
          _hasError = true;
        });
      }
    }
  }

  void _disposeController() {
    _initToken++;
    final VideoPlayerController? old = _controller;
    _controller = null;
    _isReady = false;
    _hasError = false;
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
    final bool useNetworkPoster = _shouldUseVideo &&
        widget.posterUrl != null &&
        widget.posterUrl!.isNotEmpty;

    final Widget localPoster = Image.asset(
      widget.posterAsset,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: CinemaColors.surfaceElevated,
      ),
    );

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Distinct real clip thumbnail poster underneath while buffering
          if (useNetworkPoster)
            Image.network(
              widget.posterUrl!,
              fit: BoxFit.cover,
              headers: const <String, String>{'User-Agent': 'Mozilla/5.0'},
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => localPoster,
            )
          else
            localPoster,

          // Live hardware-decoded MP4 clip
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
                      duration: const Duration(milliseconds: 300),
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
                      const _LiveStatusBadge(isLoading: false),
                  ],
                );
              },
            ),

          if (widget.showLiveBadge && _shouldUseVideo && !_isReady && !_hasError)
            const _LiveStatusBadge(isLoading: true),
        ],
      ),
    );
  }
}

class _LiveStatusBadge extends StatelessWidget {
  const _LiveStatusBadge({required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Positioned(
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
            if (isLoading)
              const SizedBox(
                width: 10,
                height: 10,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: CinemaColors.cinemaAmber,
                ),
              )
            else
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
              isLoading ? 'Loading' : 'LIVE',
              style: CinemaTypography.bodyPrimary.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
