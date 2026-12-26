import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';

/// Recording state machine phase for **Guided Cinema Viewfinder**.
enum TakePhase { standby, countdown, recording, completed }

/// Tactile machined morphing Record / Stop shutter button.
/// Transitions cleanly between Standby circle (with subtle Tally Red center dot),
/// Countdown cancel state, and Recording rounded Tally Red stop square.
class MorphingShutterButton extends StatelessWidget {
  const MorphingShutterButton({
    super.key,
    required this.phase,
    required this.onTap,
  });

  final TakePhase phase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isRecording = phase == TakePhase.recording;
    final bool isCountdown = phase == TakePhase.countdown;

    final Color ringColor = isRecording
        ? CinemaColors.tallyRed
        : isCountdown
            ? CinemaColors.cinemaAmber
            : CinemaColors.crispOffWhite;

    final double innerSize = isRecording
        ? 26.0
        : isCountdown
            ? 34.0
            : 52.0;

    final BorderRadius innerRadius = isRecording
        ? const BorderRadius.all(Radius.circular(5.0))
        : isCountdown
            ? const BorderRadius.all(Radius.circular(6.0))
            : const BorderRadius.all(Radius.circular(99.0));

    final Color innerColor = isRecording
        ? CinemaColors.tallyRed
        : isCountdown
            ? CinemaColors.cinemaAmberSubtle
            : CinemaColors.crispOffWhite;

    final String semanticsLabel = isRecording
        ? 'Stop Recording'
        : isCountdown
            ? 'Cancel Countdown'
            : 'Start Recording';

    return CinemaTactilePressable(
      onTap: onTap,
      haptic: null, // State machine drives explicit hardware haptics.
      pressedScale: 0.93,
      child: Semantics(
        button: true,
        label: semanticsLabel,
        child: AnimatedContainer(
          duration: CinemaMotion.fast,
          curve: CinemaMotion.expoOut,
          width: 66,
          height: 66,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isRecording
                ? CinemaColors.tallyRedDim
                : const Color(0x00000000),
            border: Border.all(
              color: ringColor,
              width: 2.1,
            ),
          ),
          child: AnimatedContainer(
            duration: CinemaMotion.fast,
            curve: CinemaMotion.expoOut,
            width: innerSize,
            height: innerSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: innerColor,
              borderRadius: innerRadius,
              border: isCountdown
                  ? Border.all(
                      color: CinemaColors.cinemaAmber,
                      width: 1.5,
                    )
                  : null,
            ),
            child: isCountdown
                ? Text(
                    'STOP',
                    style: CinemaTypography.monoCode.copyWith(
                      color: CinemaColors.cinemaAmber,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  )
                : (!isRecording
                    ? Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: CinemaColors.tallyRed,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null),
          ),
        ),
      ),
    );
  }
}
