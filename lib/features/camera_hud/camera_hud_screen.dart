import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/cinema_spec_pill.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import '../../shared/widgets/mood_swatch_strip.dart';
import 'controllers/camera_session_controller.dart';
import 'controllers/horizon_sensor_controller.dart';
import 'widgets/color_mood_dial.dart';
import 'widgets/composition_frame_overlay.dart';
import 'widgets/horizon_leveler_overlay.dart';
import 'widgets/morphing_shutter_button.dart';
import 'widgets/quick_peek_reminder_drawer.dart';
import 'widgets/simulated_viewfinder_canvas.dart';
import 'widgets/top_pacing_rail_overlay.dart';
import 'widgets/viewfinder_motion_guide_overlay.dart';

/// Screen 3 — **Guided Cinema Viewfinder (Complete Live Camera HUD)**.
/// Combines live `camera` preview (with Simulated Optical Stage fallback),
/// real-time `ColorFilter.matrix` LUT dial, true `#000000` letterbox masks,
/// toggleable composition grids, animated `CustomPainter` motion guides for all
/// 10 movements, `sensors_plus` fused gyroscope horizon leveler, optional 3-2-1
/// countdown, top-edge Cinema Amber recording pacing rail, timed Subject Cue HUD
/// flashes + haptics, quick-peek reminder drawer, and in-place next-shot switching.
class CameraHudScreen extends ConsumerStatefulWidget {
  const CameraHudScreen({
    super.key,
    required this.shotId,
    this.templateId,
    this.enableHardwareSensors = true,
    this.enableHardwareCamera = true,
  });

  final String shotId;
  final String? templateId;
  final bool enableHardwareSensors;
  final bool enableHardwareCamera;

  @override
  ConsumerState<CameraHudScreen> createState() => _CameraHudScreenState();
}

class _CameraHudScreenState extends ConsumerState<CameraHudScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final CinemaTemplate? _template;
  late ShotSpec _activeShot;
  late CinemaAspectRatio _activeAspect;

  CompositionGridMode _gridMode = CompositionGridMode.thirds;
  TakePhase _phase = TakePhase.standby;
  bool _useCountdown = true;
  bool _showSimTiltTrim = false;
  bool _showMoodDial = false;

  late final CameraSessionController _cameraController;
  late final HorizonSensorController _horizonController;
  late final AnimationController _guideController;
  late final AnimationController _countdownController;
  late final AnimationController _takeController;
  final ValueNotifier<double> _guideOpacityNotifier = ValueNotifier<double>(1.0);

  int _lastCountdownDigit = 3;
  final Set<int> _firedCueIndices = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _template = widget.templateId != null
        ? CinemaLibrary.templateById(widget.templateId!)
        : null;
    _activeShot =
        CinemaLibrary.shotById(widget.shotId) ?? CinemaLibrary.allShots.first;
    _activeAspect = _activeShot.aspectRatio;

    _cameraController = CameraSessionController(
      initialFocal: _activeShot.focalHint,
    );
    _horizonController = HorizonSensorController(
      targetRollDegrees: _activeShot.targetRollDegrees,
      enableHardwareStreams: widget.enableHardwareSensors,
    );

    _guideController = AnimationController(
      vsync: this,
      duration: _durationForShot(_activeShot),
    )..repeat();

    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )
      ..addListener(_onCountdownTick)
      ..addStatusListener(_onCountdownStatus);

    _takeController = AnimationController(
      vsync: this,
      duration: _durationForShot(_activeShot),
    )
      ..addListener(_onTakeTick)
      ..addStatusListener(_onTakeStatus);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(activeMoodProvider.notifier).selectById(_activeShot.recommendedMoodId);
    });

    _cameraController.initialize(
      initialFocal: _activeShot.focalHint,
      enableHardwareCamera: widget.enableHardwareCamera,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _cameraController.handleAppLifecycleState(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownController.removeListener(_onCountdownTick);
    _countdownController.removeStatusListener(_onCountdownStatus);
    _takeController.removeListener(_onTakeTick);
    _takeController.removeStatusListener(_onTakeStatus);
    _guideController.dispose();
    _countdownController.dispose();
    _takeController.dispose();
    _guideOpacityNotifier.dispose();
    _horizonController.dispose();
    _cameraController.dispose();
    super.dispose();
  }

  Duration _durationForShot(ShotSpec shot) {
    return Duration(
      milliseconds: (shot.durationSeconds * 1000).round().clamp(1800, 15000),
    );
  }

  // ── Take State Machine (Zero setState on ticks) ────────────────────────────

  void _onCountdownTick() {
    final double progress = _countdownController.value.clamp(0.0, 0.999);
    final int digit = 3 - (progress * 3).floor();
    if (digit != _lastCountdownDigit && digit < 3 && digit >= 1) {
      _lastCountdownDigit = digit;
      CinemaHaptics.tick();
    }
  }

  void _onCountdownStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && _phase == TakePhase.countdown) {
      _beginRecording();
    }
  }

  void _onTakeTick() {
    final double elapsed = _takeController.value * _activeShot.durationSeconds;
    final List<TimedSubjectCue> cues = _activeShot.subjectGuide.timedCues;
    for (int i = 0; i < cues.length; i++) {
      if (_firedCueIndices.contains(i)) continue;
      if (elapsed >= cues[i].timestampSeconds) {
        _firedCueIndices.add(i);
        if (cues[i].triggerHaptic || i > 0) {
          CinemaHaptics.actionCue();
        }
      }
    }
  }

  void _onTakeStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && _phase == TakePhase.recording) {
      _finishTake(completedFullDuration: true);
    }
  }

  void _onShutterTap() {
    switch (_phase) {
      case TakePhase.standby:
      case TakePhase.completed:
        if (_useCountdown) {
          CinemaHaptics.tick();
          _lastCountdownDigit = 3;
          setState(() {
            _showMoodDial = false;
            _showSimTiltTrim = false;
            _phase = TakePhase.countdown;
          });
          _countdownController
            ..value = 0.0
            ..forward();
        } else {
          _beginRecording();
        }
      case TakePhase.countdown:
        CinemaHaptics.latch();
        _countdownController.stop();
        _countdownController.value = 0.0;
        setState(() => _phase = TakePhase.standby);
      case TakePhase.recording:
        _finishTake(completedFullDuration: false);
    }
  }

  void _beginRecording() {
    CinemaHaptics.actionCue();
    _firedCueIndices.clear();
    _cameraController.startVideoTake();
    setState(() {
      _showMoodDial = false;
      _showSimTiltTrim = false;
      _phase = TakePhase.recording;
    });
    _guideController.stop();
    _takeController
      ..duration = _durationForShot(_activeShot)
      ..value = 0.0
      ..forward();
  }

  void _finishTake({required bool completedFullDuration}) {
    CinemaHaptics.actionCue();
    _takeController.stop();
    _cameraController.stopVideoTake();

    if (completedFullDuration) {
      ref.read(completedShotsProvider.notifier).markComplete(_activeShot.id);
    }

    setState(() {
      _phase = completedFullDuration ? TakePhase.completed : TakePhase.standby;
    });
    _guideController
      ..value = 0.0
      ..repeat();
  }

  // ── Controls & In-Place Shot Switching ─────────────────────────────────────

  void _advanceToNextShot() {
    final CinemaTemplate? tpl = _template;
    if (tpl == null || tpl.shots.length <= 1) return;

    CinemaHaptics.latch();
    if (_phase == TakePhase.countdown) {
      _countdownController.stop();
      _countdownController.value = 0.0;
    } else if (_phase == TakePhase.recording) {
      _takeController.stop();
      _cameraController.stopVideoTake();
    }

    final int currentIdx =
        tpl.shots.indexWhere((s) => s.id == _activeShot.id);
    final int nextIdx =
        currentIdx < 0 ? 0 : (currentIdx + 1) % tpl.shots.length;
    final ShotSpec nextShot = tpl.shots[nextIdx];

    _firedCueIndices.clear();
    setState(() {
      _activeShot = nextShot;
      _activeAspect = nextShot.aspectRatio;
      _phase = TakePhase.standby;
    });

    _takeController
      ..duration = _durationForShot(nextShot)
      ..value = 0.0;
    _guideController
      ..duration = _durationForShot(nextShot)
      ..value = 0.0
      ..repeat();
    _cameraController.setFocalHint(nextShot.focalHint);
    _horizonController.updateTargetRoll(nextShot.targetRollDegrees);
    ref.read(activeMoodProvider.notifier).selectById(nextShot.recommendedMoodId);
  }

  void _cycleAspectRatio() {
    CinemaHaptics.tick();
    const List<CinemaAspectRatio> order = <CinemaAspectRatio>[
      CinemaAspectRatio.anamorphic239,
      CinemaAspectRatio.widescreen16x9,
      CinemaAspectRatio.vertical9x16,
    ];
    final int nextIdx = (order.indexOf(_activeAspect) + 1) % order.length;
    setState(() => _activeAspect = order[nextIdx]);
  }

  void _cycleGridMode() {
    CinemaHaptics.tick();
    setState(() => _gridMode = _gridMode.next);
  }

  void _cycleGuideOpacity() {
    CinemaHaptics.tick();
    final double current = _guideOpacityNotifier.value;
    if (current > 0.75) {
      _guideOpacityNotifier.value = 0.45;
    } else if (current > 0.2) {
      _guideOpacityNotifier.value = 0.0;
    } else {
      _guideOpacityNotifier.value = 1.0;
    }
  }

  void _toggleMoodDial() {
    CinemaHaptics.tick();
    setState(() {
      _showMoodDial = !_showMoodDial;
      if (_showMoodDial) _showSimTiltTrim = false;
    });
  }

  void _toggleSimTilt() {
    CinemaHaptics.tick();
    setState(() {
      _showSimTiltTrim = !_showSimTiltTrim;
      if (_showSimTiltTrim) _showMoodDial = false;
    });
  }

  void _navigateBack() {
    if (_phase == TakePhase.recording) {
      _cameraController.stopVideoTake();
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  static String _guideLabel(double opacity) {
    if (opacity > 0.75) return 'GUIDE 100%';
    if (opacity > 0.2) return 'GUIDE 50%';
    return 'GUIDE OFF';
  }

  static String _formatSignedDeg(double value) {
    final String sign = value > 0.05 ? '+' : '';
    return '$sign${value.toStringAsFixed(1)}°';
  }

  static String _formatRecordingTimecode(double seconds) {
    final double clamped = seconds.clamp(0.0, 599.99);
    final int mins = clamped.floor() ~/ 60;
    final int secs = clamped.floor() % 60;
    final int centis = ((clamped - clamped.floor()) * 100).floor().clamp(0, 99);
    return '${mins.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}.'
        '${centis.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset activeMood = ref.watch(activeMoodProvider);
    final ViewfinderGuideSpec hudGuide =
        CinemaLibrary.movementByType(_activeShot.movementType).hudGuide;
    final int shotIndex = _template != null
        ? _template.shots.indexWhere((s) => s.id == _activeShot.id)
        : -1;
    final bool isRecording = _phase == TakePhase.recording;

    return Scaffold(
      backgroundColor: CinemaColors.letterboxBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Live Camera Preview OR Simulated Optical Stage + live LUT
          ColorFiltered(
            colorFilter: activeMood.colorFilter,
            child: ValueListenableBuilder<CameraSessionState>(
              valueListenable: _cameraController.stateNotifier,
              builder: (context, session, _) {
                final CameraController? liveCtrl =
                    _cameraController.cameraController;
                if (session.isLiveCameraReady &&
                    liveCtrl != null &&
                    liveCtrl.value.isInitialized) {
                  return FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: liveCtrl.value.previewSize?.height ?? 1080,
                      height: liveCtrl.value.previewSize?.width ?? 1920,
                      child: CameraPreview(liveCtrl),
                    ),
                  );
                }

                return SimulatedViewfinderCanvas(
                  lighting: _activeShot.lightingCondition,
                  activeFocal: session.activeFocal,
                  lensDirection: session.lensDirection,
                );
              },
            ),
          ),

          // Layer 2: Real black letterbox masks + composition grids
          CompositionFrameOverlay(
            aspectRatio: _activeAspect,
            gridMode: _gridMode,
          ),

          // Layer 3: Animated on-camera motion guide (synced 1:1 during REC)
          ViewfinderMotionGuideOverlay(
            shot: _activeShot,
            activeAspect: _activeAspect,
            guideAnimation: isRecording ? _takeController : _guideController,
            opacityNotifier: _guideOpacityNotifier,
          ),

          // Layer 4: Live gyroscope horizon leveler
          HorizonLevelerOverlay(
            telemetryListenable: _horizonController.telemetryNotifier,
            activeAspect: _activeAspect,
          ),

          // Layer 5: Top-edge Cinema Amber recording pacing rail & Tally border
          TopPacingRailOverlay(
            shot: _activeShot,
            activeAspect: _activeAspect,
            takeAnimation: _takeController,
            isRecording: isRecording,
          ),

          // Layer 6: 3-2-1 Countdown reticle overlay
          if (_phase == TakePhase.countdown)
            CountdownReticleOverlay(countdownAnimation: _countdownController),

          // Layer 7: Minimalist Top Cinema Controls HUD
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    CinemaColors.hudScrimTop,
                    Color(0x0008080A),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    CinemaSpacing.sm,
                    CinemaSpacing.xs,
                    CinemaSpacing.sm,
                    CinemaSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Primary top bar
                      Row(
                        children: [
                          CinemaTactilePressable(
                            onTap: _navigateBack,
                            child: Container(
                              height: 30,
                              padding: const EdgeInsets.symmetric(horizontal: 9),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: CinemaColors.oledBlack.withValues(alpha: 0.78),
                                borderRadius: CinemaSpacing.radius4,
                                border: Border.all(
                                  color: CinemaColors.strongBorder,
                                  width: CinemaSpacing.hairline,
                                ),
                              ),
                              child: Text(
                                '<- BRIEF',
                                style: CinemaTypography.monoCode.copyWith(
                                  color: CinemaColors.crispOffWhite,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'GUIDED VIEWFINDER',
                                  style: CinemaTypography.monoCode.copyWith(
                                    color: CinemaColors.mutedTitanium,
                                    fontSize: 9,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 1),
                                _TimecodeStatusRow(
                                  phase: _phase,
                                  shotDurationSeconds: _activeShot.durationSeconds,
                                  takeAnimation: _takeController,
                                  formatTimecode: _formatRecordingTimecode,
                                ),
                              ],
                            ),
                          ),
                          if (_phase == TakePhase.completed)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: CinemaSpecPill(
                                label: 'TAKE LOGGED ✓',
                                isActive: true,
                                showDot: true,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 4,
                                ),
                              ),
                            )
                          else if (isRecording)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: CinemaSpecPill(
                                label: 'REC',
                                isRecording: true,
                                showDot: true,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 4,
                                ),
                              ),
                            )
                          else
                            ValueListenableBuilder<CameraSessionState>(
                              valueListenable: _cameraController.stateNotifier,
                              builder: (context, session, _) {
                                if (!session.isSimulatedFallback) {
                                  return const SizedBox.shrink();
                                }
                                return const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: CinemaSpecPill(
                                    label: 'SIM',
                                    isActive: true,
                                    showDot: true,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 4,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Secondary top control strip
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _HudChipButton(
                              label: _activeAspect.label,
                              isActive: true,
                              onTap: _cycleAspectRatio,
                            ),
                            const SizedBox(width: 6),
                            _HudChipButton(
                              label: 'GRID ${_gridMode.label}',
                              isActive: _gridMode != CompositionGridMode.off,
                              onTap: _cycleGridMode,
                            ),
                            const SizedBox(width: 6),
                            ValueListenableBuilder<double>(
                              valueListenable: _guideOpacityNotifier,
                              builder: (context, opacity, _) {
                                return _HudChipButton(
                                  label: _guideLabel(opacity),
                                  isActive: opacity > 0.01,
                                  onTap: _cycleGuideOpacity,
                                );
                              },
                            ),
                            const SizedBox(width: 6),
                            _HudChipButton(
                              label: _useCountdown ? '3S ON' : '3S OFF',
                              isActive: _useCountdown,
                              onTap: () {
                                CinemaHaptics.tick();
                                setState(() => _useCountdown = !_useCountdown);
                              },
                            ),
                            const SizedBox(width: 6),
                            ValueListenableBuilder<CameraSessionState>(
                              valueListenable: _cameraController.stateNotifier,
                              builder: (context, session, _) {
                                if (!session.isSimulatedFallback) {
                                  return const SizedBox.shrink();
                                }
                                return _HudChipButton(
                                  label: 'SIM TILT',
                                  isActive: _showSimTiltTrim,
                                  onTap: _toggleSimTilt,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Live Horizon Lock & Motion Pace micro-telemetry bar
                      Row(
                        children: [
                          ValueListenableBuilder<HorizonTelemetry>(
                            valueListenable: _horizonController.telemetryNotifier,
                            builder: (context, tel, _) {
                              final String prefix =
                                  tel.targetRollDegrees.abs() > 0.5
                                      ? 'DUTCH'
                                      : 'LEVEL';
                              final String status = tel.isLocked
                                  ? '$prefix LOCKED ${_formatSignedDeg(tel.rollDegrees)}'
                                  : 'TILT ${_formatSignedDeg(tel.rollDegrees)}';
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: CinemaColors.oledBlack.withValues(alpha: 0.72),
                                  borderRadius: CinemaSpacing.radius2,
                                  border: Border.all(
                                    color: tel.isLocked
                                        ? CinemaColors.cinemaAmber
                                        : CinemaColors.hairlineBorder,
                                    width: CinemaSpacing.hairline,
                                  ),
                                ),
                                child: Text(
                                  status,
                                  style: CinemaTypography.monoCode.copyWith(
                                    color: tel.isLocked
                                        ? CinemaColors.cinemaAmber
                                        : CinemaColors.crispOffWhite,
                                    fontSize: 9.5,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hudGuide.paceLabel,
                              style: CinemaTypography.monoCode.copyWith(
                                color: CinemaColors.crispOffWhite.withValues(alpha: 0.8),
                                fontSize: 9.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),

                      // Timed Subject Cue HUD flash banner (during REC)
                      if (isRecording) ...[
                        const SizedBox(height: 12),
                        SubjectCueFlashOverlay(
                          shot: _activeShot,
                          takeAnimation: _takeController,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Layer 8: Minimalist Bottom Cinema Dock
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: <Color>[
                    CinemaColors.hudScrimBottom,
                    Color(0x0008080A),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    CinemaSpacing.md,
                    CinemaSpacing.sm,
                    CinemaSpacing.md,
                    CinemaSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Collapsible Live Color Mood LUT Dial
                      if (_showMoodDial)
                        ColorMoodDial(
                          activeMood: activeMood,
                          onSelectMood: (mood) {
                            ref.read(activeMoodProvider.notifier).select(mood);
                          },
                          onClose: _toggleMoodDial,
                        ),

                      // Collapsible Simulated Tilt Calibration Slider (fallback mode)
                      if (_showSimTiltTrim) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CinemaColors.matteCharcoal.withValues(alpha: 0.92),
                            borderRadius: CinemaSpacing.radius4,
                            border: Border.all(
                              color: CinemaColors.hairlineBorder,
                              width: CinemaSpacing.hairline,
                            ),
                          ),
                          child: ValueListenableBuilder<HorizonTelemetry>(
                            valueListenable: _horizonController.telemetryNotifier,
                            builder: (context, tel, _) {
                              return Row(
                                children: [
                                  Text(
                                    'ROLL',
                                    style: CinemaTypography.monoCode,
                                  ),
                                  Expanded(
                                    child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        activeTrackColor: CinemaColors.cinemaAmber,
                                        inactiveTrackColor: CinemaColors.strongBorder,
                                        thumbColor: CinemaColors.crispOffWhite,
                                        trackHeight: 2.0,
                                        thumbShape: const RoundSliderThumbShape(
                                          enabledThumbRadius: 6,
                                        ),
                                        overlayShape: const RoundSliderOverlayShape(
                                          overlayRadius: 12,
                                        ),
                                      ),
                                      child: Slider(
                                        min: -25.0,
                                        max: 25.0,
                                        value: tel.rollDegrees.clamp(-25.0, 25.0),
                                        onChanged:
                                            _horizonController.setSimulatedRoll,
                                      ),
                                    ),
                                  ),
                                  CinemaTactilePressable(
                                    onTap: _horizonController.snapToTarget,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: CinemaColors.subtleGraphite,
                                        borderRadius: CinemaSpacing.radius2,
                                        border: Border.all(
                                          color: CinemaColors.cinemaAmber,
                                          width: CinemaSpacing.hairline,
                                        ),
                                      ),
                                      child: Text(
                                        'SNAP',
                                        style: CinemaTypography.monoCode.copyWith(
                                          color: CinemaColors.cinemaAmber,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],

                      // Lens Focal Selector (0.5x / 1x / 2x) + Camera Flip
                      ValueListenableBuilder<CameraSessionState>(
                        valueListenable: _cameraController.stateNotifier,
                        builder: (context, session, _) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: CinemaColors.oledBlack.withValues(alpha: 0.8),
                                  borderRadius: CinemaSpacing.radius4,
                                  border: Border.all(
                                    color: CinemaColors.hairlineBorder,
                                    width: CinemaSpacing.hairline,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: FocalLengthHint.values.map((hint) {
                                    final bool isSelected =
                                        session.activeFocal == hint;
                                    final bool isRecommended =
                                        _activeShot.focalHint == hint;
                                    final String short = hint.zoomMultiplier == 0.5
                                        ? '0.5x'
                                        : '${hint.zoomMultiplier.toInt()}x';
                                    return GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () =>
                                          _cameraController.setFocalHint(hint),
                                      child: AnimatedContainer(
                                        duration: CinemaMotion.fast,
                                        curve: CinemaMotion.expoOut,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? CinemaColors.subtleGraphite
                                              : const Color(0x00000000),
                                          borderRadius: CinemaSpacing.radius2,
                                          border: Border.all(
                                            color: isSelected
                                                ? CinemaColors.cinemaAmber
                                                : const Color(0x00000000),
                                            width: CinemaSpacing.hairline,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (isRecommended) ...[
                                              Container(
                                                width: 4,
                                                height: 4,
                                                margin:
                                                    const EdgeInsets.only(right: 4),
                                                decoration: const BoxDecoration(
                                                  color: CinemaColors.cinemaAmber,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ],
                                            Text(
                                              short,
                                              style: CinemaTypography.monoCode
                                                  .copyWith(
                                                color: isSelected
                                                    ? CinemaColors.crispOffWhite
                                                    : CinemaColors.mutedTitanium,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(growable: false),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _HudChipButton(
                                label: session.lensDirection ==
                                        CameraLensDirection.front
                                    ? 'FRONT'
                                    : 'FLIP',
                                isActive: session.lensDirection ==
                                    CameraLensDirection.front,
                                onTap: _cameraController.flipCamera,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),

                      // Main bottom shutter row: Shot/PEEK | Morphing Shutter | LUT/NEXT
                      Row(
                        children: [
                          // Left: Active shot info + Quick-Peek drawer trigger
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _activeShot.title,
                                  style: CinemaTypography.cardTitle.copyWith(
                                    fontSize: 13.0,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${_activeShot.movementType.shortTag} · ${_activeShot.formattedDuration}',
                                        style: CinemaTypography.monoCode.copyWith(
                                          color: CinemaColors.cinemaAmber,
                                          fontSize: 9.0,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                _HudChipButton(
                                  label: 'PEEK',
                                  isActive: false,
                                  onTap: () => showQuickPeekReminderDrawer(
                                    context,
                                    shot: _activeShot,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Center: Morphing Hardware Record/Stop Shutter
                          MorphingShutterButton(
                            phase: _phase,
                            onTap: _onShutterTap,
                          ),
                          const SizedBox(width: 10),

                          // Right: LUT Dial toggle + Optional Next-Shot switcher
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CinemaTactilePressable(
                                  onTap: _toggleMoodDial,
                                  haptic: CinemaHaptics.tick,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CinemaColors.oledBlack
                                          .withValues(alpha: 0.78),
                                      borderRadius: CinemaSpacing.radius4,
                                      border: Border.all(
                                        color: _showMoodDial
                                            ? CinemaColors.cinemaAmber
                                            : CinemaColors.hairlineBorder,
                                        width: CinemaSpacing.hairline,
                                      ),
                                    ),
                                    child: MoodSwatchStrip(
                                      mood: activeMood,
                                      swatchWidth: 6,
                                      swatchHeight: 10,
                                    ),
                                  ),
                                ),
                                if (_template != null &&
                                    _template.shots.length > 1) ...[
                                  const SizedBox(height: 6),
                                  _HudChipButton(
                                    label:
                                        '0${shotIndex + 1}/0${_template.shotCount} · NEXT ->',
                                    isActive: _phase == TakePhase.completed,
                                    onTap: _advanceToNextShot,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimecodeStatusRow extends StatelessWidget {
  const _TimecodeStatusRow({
    required this.phase,
    required this.shotDurationSeconds,
    required this.takeAnimation,
    required this.formatTimecode,
  });

  final TakePhase phase;
  final double shotDurationSeconds;
  final Animation<double> takeAnimation;
  final String Function(double seconds) formatTimecode;

  @override
  Widget build(BuildContext context) {
    if (phase == TakePhase.recording) {
      return AnimatedBuilder(
        animation: takeAnimation,
        builder: (context, _) {
          final double elapsed = takeAnimation.value * shotDurationSeconds;
          return Text(
            formatTimecode(elapsed),
            style: CinemaTypography.monoTimecode.copyWith(
              fontSize: 13,
              color: CinemaColors.tallyRed,
            ),
          );
        },
      );
    }

    if (phase == TakePhase.completed) {
      return Text(
        formatTimecode(shotDurationSeconds),
        style: CinemaTypography.monoTimecode.copyWith(
          fontSize: 13,
          color: CinemaColors.cinemaAmber,
        ),
      );
    }

    return Text(
      '00:00.00',
      style: CinemaTypography.monoTimecode.copyWith(fontSize: 13),
    );
  }
}

class _HudChipButton extends StatelessWidget {
  const _HudChipButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CinemaTactilePressable(
      onTap: onTap,
      haptic: CinemaHaptics.tick,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: CinemaColors.oledBlack.withValues(alpha: 0.76),
          borderRadius: CinemaSpacing.radius4,
          border: Border.all(
            color: isActive
                ? CinemaColors.cinemaAmber
                : CinemaColors.hairlineBorder,
            width: CinemaSpacing.hairline,
          ),
        ),
        child: Text(
          label,
          style: CinemaTypography.monoCode.copyWith(
            color: isActive
                ? CinemaColors.crispOffWhite
                : CinemaColors.mutedTitanium,
            fontSize: 9.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
