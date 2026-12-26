import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';

/// Immutable snapshot of the camera hardware or simulated fallback session.
class CameraSessionState {
  const CameraSessionState({
    required this.isInitializing,
    required this.isLiveCameraReady,
    required this.isSimulatedFallback,
    required this.lensDirection,
    required this.activeFocal,
    required this.canFlipCamera,
    this.fallbackReason,
  });

  const CameraSessionState.initial({
    required FocalLengthHint initialFocal,
  }) : this(
          isInitializing: true,
          isLiveCameraReady: false,
          isSimulatedFallback: false,
          lensDirection: CameraLensDirection.back,
          activeFocal: initialFocal,
          canFlipCamera: true,
        );

  final bool isInitializing;
  final bool isLiveCameraReady;
  final bool isSimulatedFallback;
  final CameraLensDirection lensDirection;
  final FocalLengthHint activeFocal;
  final bool canFlipCamera;
  final String? fallbackReason;

  CameraSessionState copyWith({
    bool? isInitializing,
    bool? isLiveCameraReady,
    bool? isSimulatedFallback,
    CameraLensDirection? lensDirection,
    FocalLengthHint? activeFocal,
    bool? canFlipCamera,
    String? fallbackReason,
  }) {
    return CameraSessionState(
      isInitializing: isInitializing ?? this.isInitializing,
      isLiveCameraReady: isLiveCameraReady ?? this.isLiveCameraReady,
      isSimulatedFallback: isSimulatedFallback ?? this.isSimulatedFallback,
      lensDirection: lensDirection ?? this.lensDirection,
      activeFocal: activeFocal ?? this.activeFocal,
      canFlipCamera: canFlipCamera ?? this.canFlipCamera,
      fallbackReason: fallbackReason ?? this.fallbackReason,
    );
  }
}

/// Manages physical `camera` lifecycle, lens switching, zoom mapping, and
/// graceful fallback to **Simulated Cinema Viewfinder Mode** when permissions
/// are denied or running on an emulator/desktop/headless test environment.
class CameraSessionController {
  CameraSessionController({
    required FocalLengthHint initialFocal,
  }) : stateNotifier = ValueNotifier<CameraSessionState>(
          CameraSessionState.initial(initialFocal: initialFocal),
        );

  final ValueNotifier<CameraSessionState> stateNotifier;

  List<CameraDescription> _cameras = const <CameraDescription>[];
  CameraController? _controller;
  Timer? _discoveryTimeoutTimer;
  double _minZoom = 1.0;
  double _maxZoom = 4.0;
  bool _disposed = false;
  bool _isBusy = false;

  Future<List<CameraDescription>> _discoverCamerasWithCancelableTimeout() {
    final Completer<List<CameraDescription>> completer =
        Completer<List<CameraDescription>>();
    _discoveryTimeoutTimer?.cancel();
    _discoveryTimeoutTimer = Timer(
      const Duration(milliseconds: 1800),
      () {
        if (!completer.isCompleted) {
          completer.complete(const <CameraDescription>[]);
        }
      },
    );

    availableCameras().then(
      (cameras) {
        _discoveryTimeoutTimer?.cancel();
        _discoveryTimeoutTimer = null;
        if (!completer.isCompleted) {
          completer.complete(cameras);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        _discoveryTimeoutTimer?.cancel();
        _discoveryTimeoutTimer = null;
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      },
    );

    return completer.future;
  }

  CameraController? get cameraController => _controller;

  Future<void> initialize({
    required FocalLengthHint initialFocal,
    CameraLensDirection preferredDirection = CameraLensDirection.back,
    bool enableHardwareCamera = true,
  }) async {
    if (_disposed || _isBusy) return;
    _isBusy = true;

    stateNotifier.value = stateNotifier.value.copyWith(
      isInitializing: true,
      activeFocal: initialFocal,
      lensDirection: preferredDirection,
    );

    if (!enableHardwareCamera) {
      _enterFallback('SIMULATED OPTICAL STAGE', preferredDirection);
      _isBusy = false;
      return;
    }

    try {
      if (_cameras.isEmpty) {
        _cameras = await _discoverCamerasWithCancelableTimeout();
      }
      if (_disposed) return;

      if (_cameras.isEmpty) {
        _enterFallback('SIMULATED OPTICAL STAGE', preferredDirection);
        return;
      }

      final CameraDescription selected = _cameras.firstWhere(
        (c) => c.lensDirection == preferredDirection,
        orElse: () => _cameras.first,
      );

      final bool hasFront =
          _cameras.any((c) => c.lensDirection == CameraLensDirection.front);
      final bool hasBack =
          _cameras.any((c) => c.lensDirection == CameraLensDirection.back);

      final CameraController? previous = _controller;
      _controller = null;
      await previous?.dispose();

      final CameraController next = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: true,
      );
      await next.initialize();

      if (_disposed) {
        await next.dispose();
        return;
      }

      try {
        _minZoom = await next.getMinZoomLevel();
        _maxZoom = await next.getMaxZoomLevel();
        final double clampedZoom =
            initialFocal.zoomMultiplier.clamp(_minZoom, _maxZoom);
        await next.setZoomLevel(clampedZoom);
      } catch (_) {
        // Zoom range query unsupported on some devices/simulators.
      }

      _controller = next;
      stateNotifier.value = CameraSessionState(
        isInitializing: false,
        isLiveCameraReady: true,
        isSimulatedFallback: false,
        lensDirection: selected.lensDirection,
        activeFocal: initialFocal,
        canFlipCamera: hasFront && hasBack,
      );
    } on CameraException catch (e) {
      final String reason = e.code.toLowerCase().contains('access') ||
              e.code.toLowerCase().contains('permission')
          ? 'CAMERA PERMISSION DENIED'
          : 'SIMULATED OPTICAL STAGE';
      _enterFallback(reason, preferredDirection);
    } on MissingPluginException {
      _enterFallback('SIMULATED OPTICAL STAGE', preferredDirection);
    } on PlatformException {
      _enterFallback('SIMULATED OPTICAL STAGE', preferredDirection);
    } catch (_) {
      _enterFallback('SIMULATED OPTICAL STAGE', preferredDirection);
    } finally {
      _isBusy = false;
    }
  }

  void _enterFallback(String reason, CameraLensDirection direction) {
    if (_disposed) return;
    stateNotifier.value = CameraSessionState(
      isInitializing: false,
      isLiveCameraReady: false,
      isSimulatedFallback: true,
      lensDirection: direction,
      activeFocal: stateNotifier.value.activeFocal,
      canFlipCamera: true,
      fallbackReason: reason,
    );
  }

  Future<void> setFocalHint(FocalLengthHint hint) async {
    if (_disposed) return;
    CinemaHaptics.tick();
    stateNotifier.value = stateNotifier.value.copyWith(activeFocal: hint);

    final CameraController? active = _controller;
    if (active != null && active.value.isInitialized) {
      try {
        final double clampedZoom = hint.zoomMultiplier.clamp(_minZoom, _maxZoom);
        await active.setZoomLevel(clampedZoom);
      } catch (_) {
        // Silently ignore unsupported focal zoom jumps.
      }
    }
  }

  Future<void> flipCamera() async {
    if (_disposed) return;
    CinemaHaptics.latch();

    final CameraSessionState current = stateNotifier.value;
    final CameraLensDirection nextDirection =
        current.lensDirection == CameraLensDirection.back
            ? CameraLensDirection.front
            : CameraLensDirection.back;

    if (current.isSimulatedFallback) {
      stateNotifier.value = current.copyWith(lensDirection: nextDirection);
      return;
    }

    await initialize(
      initialFocal: current.activeFocal,
      preferredDirection: nextDirection,
    );
  }

  Future<void> handleAppLifecycleState(AppLifecycleState state) async {
    if (_disposed) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      final CameraController? active = _controller;
      _controller = null;
      await active?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      final CameraSessionState current = stateNotifier.value;
      if (!current.isSimulatedFallback) {
        await initialize(
          initialFocal: current.activeFocal,
          preferredDirection: current.lensDirection,
        );
      }
    }
  }

  /// Starts native video recording when a live camera feed is active.
  /// Safe no-op in Simulated Optical Stage fallback mode.
  Future<void> startVideoTake() async {
    if (_disposed) return;
    final CameraController? active = _controller;
    if (!stateNotifier.value.isLiveCameraReady ||
        active == null ||
        !active.value.isInitialized ||
        active.value.isRecordingVideo) {
      return;
    }
    try {
      await active.startVideoRecording();
    } catch (_) {
      // Gracefully keep simulated pacing running if recording fails.
    }
  }

  /// Stops native video recording and returns the recorded clip, if any.
  Future<XFile?> stopVideoTake() async {
    if (_disposed) return null;
    final CameraController? active = _controller;
    if (active == null ||
        !active.value.isInitialized ||
        !active.value.isRecordingVideo) {
      return null;
    }
    try {
      return await active.stopVideoRecording();
    } catch (_) {
      return null;
    }
  }

  /// Captures a high-resolution still photo when a live camera feed is active.
  /// Returns `null` cleanly in Simulated Fallback Mode.
  Future<XFile?> takePhoto() async {
    if (_disposed) return null;
    final CameraController? active = _controller;
    if (!stateNotifier.value.isLiveCameraReady ||
        active == null ||
        !active.value.isInitialized ||
        active.value.isTakingPicture) {
      return null;
    }
    try {
      return await active.takePicture();
    } catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _discoveryTimeoutTimer?.cancel();
    _discoveryTimeoutTimer = null;
    final CameraController? active = _controller;
    _controller = null;
    await active?.dispose();
    stateNotifier.dispose();
  }
}
