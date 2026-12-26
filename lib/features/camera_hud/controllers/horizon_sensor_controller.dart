import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/theme/theme.dart';

/// Immutable snapshot of the smoothed device horizon & pitch state.
class HorizonTelemetry {
  const HorizonTelemetry({
    required this.rollDegrees,
    required this.pitchDegrees,
    required this.targetRollDegrees,
    required this.isLocked,
    required this.isHardwareActive,
  });

  final double rollDegrees;
  final double pitchDegrees;
  final double targetRollDegrees;
  final bool isLocked;
  final bool isHardwareActive;

  double get deltaDegrees => rollDegrees - targetRollDegrees;

  HorizonTelemetry copyWith({
    double? rollDegrees,
    double? pitchDegrees,
    double? targetRollDegrees,
    bool? isLocked,
    bool? isHardwareActive,
  }) {
    return HorizonTelemetry(
      rollDegrees: rollDegrees ?? this.rollDegrees,
      pitchDegrees: pitchDegrees ?? this.pitchDegrees,
      targetRollDegrees: targetRollDegrees ?? this.targetRollDegrees,
      isLocked: isLocked ?? this.isLocked,
      isHardwareActive: isHardwareActive ?? this.isHardwareActive,
    );
  }
}

/// Fuses `sensors_plus` accelerometer + gyroscope streams into a jitter-free
/// roll/pitch [ValueNotifier] with hysteresis lock-in at `±1.5°` (or target Dutch
/// roll angle) and throttled haptic ticks.
///
/// Zero `setState` calls: pass [telemetryNotifier] directly to `CustomPainter(repaint:)`
/// and leaf `ValueListenableBuilder`s.
class HorizonSensorController {
  HorizonSensorController({
    double targetRollDegrees = 0.0,
    this.enableHardwareStreams = true,
  }) : telemetryNotifier = ValueNotifier<HorizonTelemetry>(
          HorizonTelemetry(
            rollDegrees: targetRollDegrees,
            pitchDegrees: 0.0,
            targetRollDegrees: targetRollDegrees,
            isLocked: true,
            isHardwareActive: false,
          ),
        ) {
    _smoothedRoll = targetRollDegrees;
    _wasLocked = true;
    if (enableHardwareStreams) {
      _startStreams();
    }
  }

  static const double lockThresholdDegrees = 1.5;
  static const double unlockThresholdDegrees = 1.85;
  static const double _lowPassAlpha = 0.20;
  static const Duration _hapticThrottle = Duration(milliseconds: 250);

  final bool enableHardwareStreams;
  final ValueNotifier<HorizonTelemetry> telemetryNotifier;

  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  double _smoothedRoll = 0.0;
  double _smoothedPitch = 0.0;
  double _lastGravityRoll = 0.0;
  bool _hasGravitySample = false;
  bool _wasLocked = true;
  bool _disposed = false;
  DateTime? _lastGyroTimestamp;
  DateTime? _lastHapticTimestamp;

  void _startStreams() {
    try {
      _accelSub = accelerometerEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(
        _onAccelerometer,
        onError: (_) {},
        cancelOnError: false,
      );
    } catch (_) {
      // Desktop / headless fallback — no IMU available.
    }

    try {
      _gyroSub = gyroscopeEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(
        _onGyroscope,
        onError: (_) {},
        cancelOnError: false,
      );
    } catch (_) {
      // Desktop / headless fallback — no gyroscope available.
    }
  }

  void _onAccelerometer(AccelerometerEvent event) {
    if (_disposed) return;

    final double rawRoll =
        (math.atan2(event.x, event.y) * 180.0 / math.pi).clamp(-90.0, 90.0);
    final double horiz = math.sqrt(event.x * event.x + event.y * event.y);
    final double rawPitch =
        (math.atan2(event.z, horiz) * 180.0 / math.pi).clamp(-90.0, 90.0);

    _lastGravityRoll = rawRoll;
    if (!_hasGravitySample) {
      _smoothedRoll = rawRoll;
      _smoothedPitch = rawPitch;
      _hasGravitySample = true;
    } else {
      _smoothedRoll += _lowPassAlpha * (rawRoll - _smoothedRoll);
      _smoothedPitch += _lowPassAlpha * (rawPitch - _smoothedPitch);
    }

    _publish(
      rollDegrees: _smoothedRoll,
      pitchDegrees: _smoothedPitch,
      isHardwareActive: true,
    );
  }

  void _onGyroscope(GyroscopeEvent event) {
    if (_disposed || !_hasGravitySample) return;

    final DateTime now = DateTime.now();
    final DateTime? prev = _lastGyroTimestamp;
    _lastGyroTimestamp = now;
    if (prev == null) return;

    final double dt =
        (now.difference(prev).inMicroseconds / 1000000.0).clamp(0.0, 0.08);
    // Complementary blend: integrate crisp Z-axis rate, decay gently toward gravity.
    final double gyroDeltaDeg = event.z * dt * 180.0 / math.pi;
    _smoothedRoll = ((_smoothedRoll + gyroDeltaDeg) * 0.96 +
            _lastGravityRoll * 0.04)
        .clamp(-90.0, 90.0);

    _publish(
      rollDegrees: _smoothedRoll,
      pitchDegrees: _smoothedPitch,
      isHardwareActive: true,
    );
  }

  /// Manual simulation hook for emulators, desktop previews, and tests.
  void setSimulatedRoll(double degrees) {
    if (_disposed) return;
    _smoothedRoll = degrees.clamp(-90.0, 90.0);
    _publish(
      rollDegrees: _smoothedRoll,
      pitchDegrees: _smoothedPitch,
      isHardwareActive: false,
    );
  }

  /// Immediately snaps the simulated roll back to the active target horizon.
  void snapToTarget() {
    setSimulatedRoll(telemetryNotifier.value.targetRollDegrees);
  }

  /// Updates the target horizon/Dutch angle when switching shots.
  void updateTargetRoll(double newTargetDegrees) {
    if (_disposed) return;
    final current = telemetryNotifier.value;
    final bool locked = _computeLock(current.rollDegrees, newTargetDegrees);
    _wasLocked = locked;
    telemetryNotifier.value = current.copyWith(
      targetRollDegrees: newTargetDegrees,
      isLocked: locked,
    );
  }

  bool _computeLock(double roll, double target) {
    final double absDelta = (roll - target).abs();
    if (_wasLocked) {
      return absDelta <= unlockThresholdDegrees;
    }
    return absDelta <= lockThresholdDegrees;
  }

  void _publish({
    required double rollDegrees,
    required double pitchDegrees,
    required bool isHardwareActive,
  }) {
    final double target = telemetryNotifier.value.targetRollDegrees;
    final bool locked = _computeLock(rollDegrees, target);

    if (locked && !_wasLocked) {
      final DateTime now = DateTime.now();
      if (_lastHapticTimestamp == null ||
          now.difference(_lastHapticTimestamp!) >= _hapticThrottle) {
        _lastHapticTimestamp = now;
        CinemaHaptics.tick();
      }
    }
    _wasLocked = locked;

    telemetryNotifier.value = HorizonTelemetry(
      rollDegrees: rollDegrees,
      pitchDegrees: pitchDegrees,
      targetRollDegrees: target,
      isLocked: locked,
      isHardwareActive: isHardwareActive,
    );
  }

  void dispose() {
    _disposed = true;
    _accelSub?.cancel();
    _gyroSub?.cancel();
    telemetryNotifier.dispose();
  }
}
