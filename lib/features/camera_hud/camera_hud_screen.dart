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
import 'widgets/composition_frame_overlay.dart';
import 'widgets/horizon_leveler_overlay.dart';
import 'widgets/simulated_viewfinder_canvas.dart';
import 'widgets/viewfinder_motion_guide_overlay.dart';

/// Screen 3 (Part A) — **Guided Cinema Viewfinder (Live Camera HUD)**.
/// Integrates live `camera` preview (with Simulated Cinema Viewfinder fallback),
/// `ColorFilter.matrix` LUT pipeline, real `#000000` letterbox masks, toggleable
/// composition grids, animated `CustomPainter` motion guides for all 10 movements,
/// and the `sensors_plus` smoothed gyroscope/accelerometer horizon leveler.
///
/// Step 5 will layer live 3-2-1 countdown & amber recording pacing rail, timed
/// Subject Cue HUD flashes, collapsible Color Mood LUT dial, quick-peek reminder
/// drawer, and next-shot switching onto this foundation.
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
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late ShotSpec _activeShot;
  late CinemaAspectRatio _activeAspect;
  CompositionGridMode _gridMode = CompositionGridMode.thirds;
  bool _showSimTiltTrim = false;

  late final CameraSessionController _cameraController;
  late final HorizonSensorController _horizonController;
  late final AnimationController _guideController;
  final ValueNotifier<double> _guideOpacityNotifier = ValueNotifier<double>(1.0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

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
      duration: Duration(
        milliseconds: (_activeShot.durationSeconds * 1000).round().clamp(1800, 12000),
      ),
    )..repeat();

    // Sync active LUT mood safely after first frame.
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
    _guideController.dispose();
    _guideOpacityNotifier.dispose();
    _horizonController.dispose();
    _cameraController.dispose();
    super.dispose();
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

  void _restartGuidePreview() {
    CinemaHaptics.actionCue();
    _guideController
      ..value = 0.0
      ..repeat();
  }

  void _navigateBack() {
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

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset activeMood = ref.watch(activeMoodProvider);
    final ViewfinderGuideSpec hudGuide =
        CinemaLibrary.movementByType(_activeShot.movementType).hudGuide;

    return Scaffold(
      backgroundColor: CinemaColors.letterboxBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Live Camera Preview OR Simulated Optical Stage + LUT filter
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

          // Layer 3: Animated on-camera motion guide overlay
          ViewfinderMotionGuideOverlay(
            shot: _activeShot,
            activeAspect: _activeAspect,
            guideAnimation: _guideController,
            opacityNotifier: _guideOpacityNotifier,
          ),

          // Layer 4: Live gyroscope horizon leveler
          HorizonLevelerOverlay(
            telemetryListenable: _horizonController.telemetryNotifier,
            activeAspect: _activeAspect,
          ),

          // Layer 5: Minimalist Top Cinema Controls HUD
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
                                Text(
                                  '00:00.00',
                                  style: CinemaTypography.monoTimecode.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ValueListenableBuilder<CameraSessionState>(
                            valueListenable: _cameraController.stateNotifier,
                            builder: (context, session, _) {
                              if (!session.isSimulatedFallback) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: CinemaSpecPill(
                                  label: 'SIM',
                                  isActive: true,
                                  showDot: true,
                                  padding: const EdgeInsets.symmetric(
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

                      // Secondary top control strip (Aspect / Grid / Guide Opacity)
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
                            ValueListenableBuilder<CameraSessionState>(
                              valueListenable: _cameraController.stateNotifier,
                              builder: (context, session, _) {
                                if (!session.isSimulatedFallback) {
                                  return const SizedBox.shrink();
                                }
                                return _HudChipButton(
                                  label: 'SIM TILT',
                                  isActive: _showSimTiltTrim,
                                  onTap: () {
                                    CinemaHaptics.tick();
                                    setState(
                                      () => _showSimTiltTrim = !_showSimTiltTrim,
                                    );
                                  },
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
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Layer 6: Minimalist Bottom Cinema Dock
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
                      // Optional Simulated Tilt Calibration Slider (fallback mode)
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
                                        onChanged: _horizonController.setSimulatedRoll,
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

                      // Main bottom shutter row
                      Row(
                        children: [
                          // Active shot readout
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _activeShot.title,
                                  style: CinemaTypography.cardTitle.copyWith(
                                    fontSize: 13.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_activeShot.movementType.shortTag} · ${_activeShot.formattedDuration}',
                                  style: CinemaTypography.monoCode.copyWith(
                                    color: CinemaColors.cinemaAmber,
                                    fontSize: 9.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Machined hardware shutter (Step 5 upgrades to live REC + countdown)
                          CinemaTactilePressable(
                            onTap: _restartGuidePreview,
                            haptic: CinemaHaptics.actionCue,
                            pressedScale: 0.94,
                            child: Semantics(
                              label: 'Preview Take',
                              child: Container(
                                width: 64,
                                height: 64,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: CinemaColors.crispOffWhite,
                                    width: 2.0,
                                  ),
                                ),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: CinemaColors.crispOffWhite,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Active LUT badge (Step 5 makes this toggle collapsible LUT dial)
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: CinemaColors.oledBlack.withValues(alpha: 0.78),
                                  borderRadius: CinemaSpacing.radius4,
                                  border: Border.all(
                                    color: CinemaColors.hairlineBorder,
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
        ),
      ),
    );
  }
}
