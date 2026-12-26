import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';

/// Animates a real cinema still (`imageAsset`) with physically motivated camera
/// motion matching the selected [MovementType] — dolly push, pull-back, 3D
/// parallax orbit, low-angle tracking, foreground wipe, jib tilt-up, whip pan,
/// Dutch lock, overhead glide, or organic handheld breath.
///
/// Zero `setState()` calls: driven purely by an internal or external [Animation].
class AnimatedFootagePreview extends StatefulWidget {
  const AnimatedFootagePreview({
    super.key,
    required this.imageAsset,
    required this.movementType,
    this.externalAnimation,
    this.duration = const Duration(milliseconds: 5600),
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.colorFilter,
    this.animate = true,
  });

  final String imageAsset;
  final MovementType movementType;
  final Animation<double>? externalAnimation;
  final Duration duration;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final ColorFilter? colorFilter;
  final bool animate;

  @override
  State<AnimatedFootagePreview> createState() => _AnimatedFootagePreviewState();
}

class _AnimatedFootagePreviewState extends State<AnimatedFootagePreview>
    with SingleTickerProviderStateMixin {
  AnimationController? _internalController;

  Animation<double> get _animation =>
      widget.externalAnimation ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.externalAnimation == null) {
      _internalController = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
      if (widget.animate) {
        _internalController!.repeat(reverse: true);
      }
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedFootagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalAnimation == null && _internalController == null) {
      _internalController = AnimationController(
        vsync: this,
        duration: widget.duration,
      );
      if (widget.animate) _internalController!.repeat(reverse: true);
    } else if (widget.externalAnimation != null && _internalController != null) {
      _internalController!.dispose();
      _internalController = null;
    } else if (_internalController != null) {
      if (oldWidget.duration != widget.duration) {
        _internalController!.duration = widget.duration;
      }
      if (widget.animate && !_internalController!.isAnimating) {
        _internalController!.repeat(reverse: true);
      } else if (!widget.animate && _internalController!.isAnimating) {
        _internalController!.stop();
      }
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = Image.asset(
      widget.imageAsset,
      fit: widget.fit,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: CinemaColors.surfaceElevated,
      ),
    );

    final Widget filteredImage = widget.colorFilter != null
        ? ColorFiltered(colorFilter: widget.colorFilter!, child: imageWidget)
        : imageWidget;

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double w = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 320.0;
            final double h = constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : 240.0;

            return AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                final double raw = _animation.value.clamp(0.0, 1.0);
                final double eased = Curves.easeInOutSine.transform(raw);

                double scale = 1.12;
                double tx = 0.0;
                double ty = 0.0;
                double rotZ = 0.0;
                double rotY = 0.0;
                double wipeEdge = -1.0;

                switch (widget.movementType) {
                  case MovementType.dollyPushIn:
                    scale = 1.04 + eased * 0.22;
                    ty = -eased * 8.0;
                  case MovementType.slowPullBackReveal:
                    scale = 1.28 - eased * 0.22;
                    ty = (1.0 - eased) * -8.0;
                  case MovementType.parallaxOrbit180:
                    scale = 1.22;
                    tx = (eased - 0.5) * w * 0.14;
                    rotY = (eased - 0.5) * 0.18;
                  case MovementType.lowAngleTracking:
                    scale = 1.20;
                    tx = (eased - 0.5) * w * 0.16;
                    ty = 6.0 + math.sin(eased * math.pi * 2) * 3.0;
                  case MovementType.foregroundWipeReveal:
                    scale = 1.16;
                    tx = (eased - 0.5) * w * 0.08;
                    wipeEdge = (1.0 - (raw / 0.52).clamp(0.0, 1.0));
                  case MovementType.craneJibTiltUp:
                    scale = 1.22;
                    ty = (0.5 - eased) * h * 0.14;
                  case MovementType.whipPanTransition:
                    final double whip = raw < 0.58
                        ? raw * 0.08
                        : 0.046 +
                            Curves.easeInExpo
                                    .transform(((raw - 0.58) / 0.42).clamp(0.0, 1.0)) *
                                0.954;
                    scale = 1.24;
                    tx = (0.5 - whip) * w * 0.22;
                  case MovementType.dutchTiltLock:
                    scale = 1.24;
                    rotZ = 0.14 + math.sin(eased * math.pi) * 0.025;
                  case MovementType.overheadFlatLayGlide:
                    scale = 1.18;
                    tx = (eased - 0.5) * w * 0.12;
                    ty = (0.5 - eased) * h * 0.05;
                  case MovementType.handheldStaticBreath:
                    scale = 1.12 + math.sin(raw * math.pi * 2) * 0.015;
                    tx = math.sin(raw * math.pi * 2) * 5.0;
                    ty = math.cos(raw * math.pi * 2) * 4.0;
                    rotZ = math.sin(raw * math.pi * 2) * 0.008;
                }

                final Matrix4 matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.0011)
                  ..translateByDouble(tx, ty, 0.0, 1.0)
                  ..rotateY(rotY)
                  ..rotateZ(rotZ)
                  ..scaleByDouble(scale, scale, 1.0, 1.0);

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform(
                      alignment: Alignment.center,
                      transform: matrix,
                      child: child,
                    ),
                    if (wipeEdge > 0.02)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: wipeEdge * 0.58,
                          heightFactor: 1.0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: <Color>[
                                  CinemaColors.oledBlack.withValues(alpha: 0.92),
                                  CinemaColors.oledBlack.withValues(alpha: 0.55),
                                  const Color(0x00000000),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
              child: filteredImage,
            );
          },
        ),
      ),
    );
  }
}
