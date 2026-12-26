import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import 'composition_frame_overlay.dart';

/// Top-edge Cinema Amber recording pacing rail + subtle Tally Red active-gate
/// outline driven directly by [takeAnimation] inside a [RepaintBoundary].
class TopPacingRailOverlay extends StatelessWidget {
  const TopPacingRailOverlay({
    super.key,
    required this.shot,
    required this.activeAspect,
    required this.takeAnimation,
    required this.isRecording,
  });

  final ShotSpec shot;
  final CinemaAspectRatio activeAspect;
  final Animation<double> takeAnimation;
  final bool isRecording;

  @override
  Widget build(BuildContext context) {
    if (!isRecording) return const SizedBox.shrink();

    final List<double> cueFractions = shot.durationSeconds > 0
        ? shot.subjectGuide.timedCues
            .map((c) => (c.timestampSeconds / shot.durationSeconds).clamp(0.0, 1.0))
            .toList(growable: false)
        : const <double>[];

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _TopPacingRailPainter(
            activeAspect: activeAspect,
            cueFractions: cueFractions,
            takeAnimation: takeAnimation,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _TopPacingRailPainter extends CustomPainter {
  _TopPacingRailPainter({
    required this.activeAspect,
    required this.cueFractions,
    required this.takeAnimation,
  }) : super(repaint: takeAnimation);

  final CinemaAspectRatio activeAspect;
  final List<double> cueFractions;
  final Animation<double> takeAnimation;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double t = takeAnimation.value.clamp(0.0, 1.0);
    final Rect gate =
        CompositionFrameOverlay.computeCinemaGate(size, activeAspect);

    // Subtle Tally Red active recording border framing the live gate.
    canvas.drawRect(
      gate,
      Paint()
        ..color = CinemaColors.tallyRed.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15,
    );

    // Top-edge dark track spanning the viewfinder width.
    const double railY = 1.75;
    const double railHeight = 3.5;
    canvas.drawLine(
      const Offset(0, railY),
      Offset(size.width, railY),
      Paint()
        ..color = CinemaColors.oledBlack.withValues(alpha: 0.7)
        ..strokeWidth = railHeight,
    );

    // Active Cinema Amber progress trace.
    if (t > 0.002) {
      canvas.drawLine(
        const Offset(0, railY),
        Offset(size.width * t, railY),
        Paint()
          ..color = CinemaColors.cinemaAmber
          ..strokeWidth = railHeight,
      );
    }

    // Subject cue tick notches along the rail.
    for (final double cf in cueFractions) {
      if (cf <= 0.02 || cf >= 0.99) continue;
      final double x = size.width * cf;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, 8),
        Paint()
          ..color = t >= cf
              ? CinemaColors.cinemaAmber
              : CinemaColors.crispOffWhite.withValues(alpha: 0.65)
          ..strokeWidth = 1.35,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TopPacingRailPainter oldDelegate) {
    return oldDelegate.activeAspect != activeAspect ||
        oldDelegate.cueFractions != cueFractions;
  }
}

/// Center 3-2-1 pre-roll countdown reticle driven solely by [countdownAnimation].
class CountdownReticleOverlay extends StatelessWidget {
  const CountdownReticleOverlay({
    super.key,
    required this.countdownAnimation,
  });

  final Animation<double> countdownAnimation;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: AnimatedBuilder(
          animation: countdownAnimation,
          builder: (context, _) {
            final double progress = countdownAnimation.value.clamp(0.0, 0.999);
            final int digit = 3 - (progress * 3).floor();
            final double arcFraction = 1.0 - ((progress * 3) % 1.0);

            return Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: CinemaColors.oledBlack.withValues(alpha: 0.80),
                shape: BoxShape.circle,
                border: Border.all(
                  color: CinemaColors.hairlineBorder,
                  width: 1.0,
                ),
              ),
              child: CustomPaint(
                painter: _CountdownArcPainter(fraction: arcFraction),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$digit',
                      style: CinemaTypography.monoStatValue.copyWith(
                        fontSize: 40,
                        color: CinemaColors.cinemaAmber,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ROLLING IN',
                      style: CinemaTypography.monoCode.copyWith(
                        fontSize: 8.5,
                        color: CinemaColors.mutedTitanium,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CountdownArcPainter extends CustomPainter {
  const _CountdownArcPainter({required this.fraction});

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect arcRect = Offset.zero & size;
    canvas.drawArc(
      arcRect.deflate(3.5),
      -math.pi * 0.5,
      math.pi * 2 * fraction,
      false,
      Paint()
        ..color = CinemaColors.cinemaAmber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CountdownArcPainter oldDelegate) {
    return oldDelegate.fraction != fraction;
  }
}

/// Non-intrusive timed Subject Cue flash banner driven purely by [takeAnimation]
/// (zero orphan `Timer` or `Future.delayed` instances).
class SubjectCueFlashOverlay extends StatelessWidget {
  const SubjectCueFlashOverlay({
    super.key,
    required this.shot,
    required this.takeAnimation,
  });

  final ShotSpec shot;
  final Animation<double> takeAnimation;

  static const double _displayWindowSeconds = 1.65;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: takeAnimation,
        builder: (context, _) {
          final double elapsed = takeAnimation.value * shot.durationSeconds;
          TimedSubjectCue? activeCue;
          double cueAge = 0.0;

          for (final TimedSubjectCue cue in shot.subjectGuide.timedCues) {
            final double age = elapsed - cue.timestampSeconds;
            if (age >= 0.0 && age <= _displayWindowSeconds) {
              activeCue = cue;
              cueAge = age;
            }
          }

          if (activeCue == null) return const SizedBox.shrink();

          double opacity = 1.0;
          if (cueAge < 0.14) {
            opacity = (cueAge / 0.14).clamp(0.0, 1.0);
          } else if (cueAge > _displayWindowSeconds - 0.28) {
            opacity = ((_displayWindowSeconds - cueAge) / 0.28).clamp(0.0, 1.0);
          }

          return Opacity(
            opacity: opacity,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: CinemaColors.oledBlack.withValues(alpha: 0.88),
                  borderRadius: CinemaSpacing.radius4,
                  border: Border.all(
                    color: CinemaColors.cinemaAmber,
                    width: CinemaSpacing.activeBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: CinemaColors.cinemaAmber,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      activeCue.formattedTimestamp,
                      style: CinemaTypography.monoCueTimestamp.copyWith(
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        activeCue.hudBanner,
                        style: CinemaTypography.monoSpec.copyWith(
                          color: CinemaColors.crispOffWhite,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
