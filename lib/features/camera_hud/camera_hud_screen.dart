import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/models.dart';
import '../../core/services/media_vault_service.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/character_3d_stage.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import 'controllers/camera_session_controller.dart';
import 'controllers/horizon_sensor_controller.dart';
import 'widgets/color_mood_dial.dart';
import 'widgets/composition_frame_overlay.dart';
import 'widgets/horizon_leveler_overlay.dart';
import 'widgets/morphing_shutter_button.dart';
import 'widgets/top_pacing_rail_overlay.dart';

/// Camera capture mode: **Video** (with blurred faceless 3D motion ghost) or
/// **Pose** (with full-screen blurred photo reference and/or 3D pose model).
enum CameraCaptureMode { video, pose }

/// Pose overlay display style in Pose mode.
enum PoseOverlayStyle {
  photo('Photo'),
  model3d('3D Model'),
  both('Both');

  const PoseOverlayStyle(this.label);
  final String label;
}

/// Redesigned **Unified Pro Camera Viewfinder**.
/// - **Video Mode:** Live camera feed + softly **blurred faceless 3D character
///   ghost** + glowing level dash + 3-2-1 countdown + top pacing rail + saves
///   recorded clips directly to phone's **`CINEGUIDE`** album/folder.
/// - **Pose Mode:** Live camera feed + **edge-to-edge transparent pose photo
///   and/or faceless 3D pose model** (0–100% ghost opacity, 0–30 blur, zero
///   circular cutout) + swipeable pose carousel + saves photos directly to
///   phone's **`CINEGUIDE`** album/folder.
class CameraHudScreen extends ConsumerStatefulWidget {
  const CameraHudScreen({
    super.key,
    required this.shotId,
    this.templateId,
    this.initialMode = CameraCaptureMode.video,
    this.initialPoseId,
    this.initialPoseOverlayStyle = PoseOverlayStyle.photo,
    this.enableHardwareSensors = true,
    this.enableHardwareCamera = true,
  });

  final String shotId;
  final String? templateId;
  final CameraCaptureMode initialMode;
  final String? initialPoseId;
  final PoseOverlayStyle initialPoseOverlayStyle;
  final bool enableHardwareSensors;
  final bool enableHardwareCamera;

  @override
  ConsumerState<CameraHudScreen> createState() => _CameraHudScreenState();
}

class _CameraHudScreenState extends ConsumerState<CameraHudScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final CinemaTemplate? _template;
  late ShotSpec _activeShot;
  late PhotoPose _activePose;
  late CameraCaptureMode _mode;
  late CinemaAspectRatio _activeAspect;

  TakePhase _phase = TakePhase.standby;
  bool _useCountdown = true;
  bool _showMoodDial = false;
  bool _showGhostControls = false;
  bool _showShutterFlash = false;
  String? _savedBanner;

  double _ghostOpacity = 0.48;
  double _ghostBlur = 12.0;
  bool _ghostScreenGlow = true;
  late PoseOverlayStyle _poseOverlayStyle;

  late final CameraSessionController _cameraController;
  late final HorizonSensorController _horizonController;
  late final AnimationController _guideController;
  late final AnimationController _countdownController;
  late final AnimationController _takeController;

  int _lastCountdownDigit = 3;
  final Set<int> _firedCueIndices = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _mode = widget.initialMode;
    _poseOverlayStyle = widget.initialPoseOverlayStyle;
    _template = widget.templateId != null
        ? CinemaLibrary.templateById(widget.templateId!)
        : null;
    _activeShot =
        CinemaLibrary.shotById(widget.shotId) ?? CinemaLibrary.allShots.first;
    _activePose = widget.initialPoseId != null
        ? (CinemaLibrary.poseById(widget.initialPoseId!) ??
            CinemaLibrary.poses.first)
        : CinemaLibrary.poses.first;
    _activeAspect = _mode == CameraCaptureMode.pose
        ? CinemaAspectRatio.vertical9x16
        : _activeShot.aspectRatio;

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
    _horizonController.dispose();
    _cameraController.dispose();
    super.dispose();
  }

  Duration _durationForShot(ShotSpec shot) {
    return Duration(
      milliseconds: (shot.durationSeconds * 1000).round().clamp(1800, 15000),
    );
  }

  void _onCountdownTick() {
    final double p = _countdownController.value.clamp(0.0, 0.999);
    final int digit = 3 - (p * 3).floor();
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
    final cues = _activeShot.subjectGuide.timedCues;
    for (int i = 0; i < cues.length; i++) {
      if (_firedCueIndices.contains(i)) continue;
      if (elapsed >= cues[i].timestampSeconds) {
        _firedCueIndices.add(i);
        if (cues[i].triggerHaptic || i > 0) CinemaHaptics.actionCue();
      }
    }
  }

  void _onTakeStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && _phase == TakePhase.recording) {
      _finishVideoTake(completedFullDuration: true);
    }
  }

  void _onShutterPressed() {
    if (_mode == CameraCaptureMode.pose) {
      _capturePosePhoto();
      return;
    }

    switch (_phase) {
      case TakePhase.standby:
      case TakePhase.completed:
        if (_useCountdown) {
          CinemaHaptics.tick();
          _lastCountdownDigit = 3;
          setState(() {
            _savedBanner = null;
            _showMoodDial = false;
            _showGhostControls = false;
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
        _finishVideoTake(completedFullDuration: false);
    }
  }

  void _beginRecording() {
    CinemaHaptics.actionCue();
    _firedCueIndices.clear();
    _cameraController.startVideoTake();
    setState(() {
      _savedBanner = null;
      _showMoodDial = false;
      _showGhostControls = false;
      _phase = TakePhase.recording;
    });
    _guideController.stop();
    _takeController
      ..duration = _durationForShot(_activeShot)
      ..value = 0.0
      ..forward();
  }

  Future<void> _finishVideoTake({required bool completedFullDuration}) async {
    CinemaHaptics.actionCue();
    _takeController.stop();
    final XFile? clip = await _cameraController.stopVideoTake();
    if (!mounted) return;

    final SavedMediaItem saved =
        await ref.read(mediaVaultServiceProvider).saveVideo(
              sourcePath: clip?.path,
              title: _activeShot.title,
              durationLabel: _activeShot.formattedDuration,
              fallbackPreviewAsset:
                  CinemaLibrary.coverAssetForShot(_activeShot),
            );
    if (!mounted) return;

    ref.read(capturedMediaProvider.notifier).addItem(saved);
    if (completedFullDuration) {
      ref.read(completedShotsProvider.notifier).markComplete(_activeShot.id);
    }

    setState(() {
      _phase = completedFullDuration ? TakePhase.completed : TakePhase.standby;
      _savedBanner = 'Saved to ${MediaVaultService.albumName}';
    });
    _guideController
      ..value = 0.0
      ..repeat();
  }

  Future<void> _capturePosePhoto() async {
    CinemaHaptics.actionCue();
    setState(() {
      _showShutterFlash = true;
      _showMoodDial = false;
      _showGhostControls = false;
    });
    final XFile? photo = await _cameraController.takePhoto();
    if (!mounted) return;

    final SavedMediaItem saved =
        await ref.read(mediaVaultServiceProvider).savePhoto(
              sourcePath: photo?.path,
              title: _activePose.title,
              fallbackPreviewAsset: _activePose.imageAsset,
            );
    if (!mounted) return;

    ref.read(capturedMediaProvider.notifier).addItem(saved);
    setState(() {
      _showShutterFlash = false;
      _savedBanner = 'Photo saved to ${MediaVaultService.albumName}';
    });
  }

  void _switchMode(CameraCaptureMode next) {
    if (_mode == next) return;
    CinemaHaptics.tick();
    if (_phase == TakePhase.recording) {
      _takeController.stop();
      _cameraController.stopVideoTake();
    } else if (_phase == TakePhase.countdown) {
      _countdownController.stop();
    }
    setState(() {
      _mode = next;
      _phase = TakePhase.standby;
      _savedBanner = null;
      _activeAspect = next == CameraCaptureMode.pose
          ? CinemaAspectRatio.vertical9x16
          : _activeShot.aspectRatio;
    });
  }

  void _advanceShot() {
    final CinemaTemplate? tpl = _template;
    if (tpl == null || tpl.shots.length <= 1) return;
    CinemaHaptics.latch();
    final int idx = tpl.shots.indexWhere((s) => s.id == _activeShot.id);
    final ShotSpec next = tpl.shots[(idx + 1) % tpl.shots.length];
    setState(() {
      _activeShot = next;
      _activeAspect = next.aspectRatio;
      _phase = TakePhase.standby;
      _savedBanner = null;
    });
    _takeController
      ..duration = _durationForShot(next)
      ..value = 0.0;
    _guideController
      ..duration = _durationForShot(next)
      ..value = 0.0
      ..repeat();
    _cameraController.setFocalHint(next.focalHint);
    _horizonController.updateTargetRoll(next.targetRollDegrees);
    ref.read(activeMoodProvider.notifier).selectById(next.recommendedMoodId);
  }

  void _cycleAspect() {
    CinemaHaptics.tick();
    const order = <CinemaAspectRatio>[
      CinemaAspectRatio.anamorphic239,
      CinemaAspectRatio.widescreen16x9,
      CinemaAspectRatio.vertical9x16,
    ];
    setState(() {
      _activeAspect = order[(order.indexOf(_activeAspect) + 1) % order.length];
    });
  }

  void _back() {
    if (_phase == TakePhase.recording) _cameraController.stopVideoTake();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  static String _formatTimecode(double seconds) {
    final double c = seconds.clamp(0.0, 599.99);
    final int m = c.floor() ~/ 60;
    final int s = c.floor() % 60;
    final int cs = ((c - c.floor()) * 100).floor().clamp(0, 99);
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}.${cs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset activeMood = ref.watch(activeMoodProvider);
    final List<SavedMediaItem> vaultItems = ref.watch(capturedMediaProvider);
    final SavedMediaItem? latestSaved =
        vaultItems.isNotEmpty ? vaultItems.first : null;
    final bool isRecording = _phase == TakePhase.recording;

    return Scaffold(
      backgroundColor: CinemaColors.letterboxBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Live Camera Feed (or photorealistic animated fallback scene) + LUT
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

                // Clean static dark matte cinema viewfinder fallback (zero moving video/photo hack)
                return const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.15),
                      radius: 1.1,
                      colors: <Color>[
                        Color(0xFF1A1D26),
                        Color(0xFF0E1015),
                        Color(0xFF060608),
                      ],
                    ),
                  ),
                  child: SizedBox.expand(),
                );
              },
            ),
          ),

          // 2. Active Mode Transparent Full-Screen Ghost Overlay (NO circular vignette cutout!)
          if (_mode == CameraCaptureMode.video)
            Blurred3DCameraGhostOverlay(
              shot: _activeShot,
              animation: isRecording ? _takeController : _guideController,
              opacity: _ghostOpacity,
              blurSigma: _ghostBlur,
              screenGlow: _ghostScreenGlow,
            )
          else if (_ghostOpacity > 0.01) ...[
            if (_poseOverlayStyle == PoseOverlayStyle.photo ||
                _poseOverlayStyle == PoseOverlayStyle.both)
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: _ghostOpacity.clamp(0.0, 1.0),
                    child: _ghostBlur > 0.1
                        ? ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: _ghostBlur.clamp(0.0, 32.0),
                              sigmaY: _ghostBlur.clamp(0.0, 32.0),
                              tileMode: TileMode.clamp,
                            ),
                            child: Image.asset(
                              _activePose.imageAsset,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          )
                        : Image.asset(
                            _activePose.imageAsset,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                  ),
                ),
              ),
            if (_poseOverlayStyle == PoseOverlayStyle.model3d ||
                _poseOverlayStyle == PoseOverlayStyle.both)
              Positioned.fill(
                child: Pose3DCameraGhostOverlay(
                  pose: _activePose,
                  opacity: _poseOverlayStyle == PoseOverlayStyle.both
                      ? (_ghostOpacity * 0.92).clamp(0.0, 1.0)
                      : _ghostOpacity,
                  blurSigma: _poseOverlayStyle == PoseOverlayStyle.both
                      ? (_ghostBlur * 0.35)
                      : _ghostBlur,
                  screenGlow: _ghostScreenGlow,
                ),
              ),
          ],

          // 3. Soft Cinema Gate Mask (only pure black bars, no grid clutter)
          CompositionFrameOverlay(
            aspectRatio: _activeAspect,
            gridMode: CompositionGridMode.off,
          ),

          // 4. Minimal Live Horizon Leveler
          HorizonLevelerOverlay(
            telemetryListenable: _horizonController.telemetryNotifier,
            activeAspect: _activeAspect,
          ),

          // 5. Video Recording Pacing Rail + Tally Border
          TopPacingRailOverlay(
            shot: _activeShot,
            activeAspect: _activeAspect,
            takeAnimation: _takeController,
            isRecording: isRecording,
          ),

          // 6. Countdown Reticle
          if (_phase == TakePhase.countdown)
            CountdownReticleOverlay(countdownAnimation: _countdownController),

          // 7. Crisp photo shutter flash
          if (_showShutterFlash)
            const IgnorePointer(
              child: ColoredBox(color: Color(0xCCFFFFFF)),
            ),

          // 8. Minimalist Top Glass Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[CinemaColors.hudScrimTop, Color(0x00000000)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _CamCircleBtn(
                            icon: LucideIcons.chevronLeft,
                            label: 'Back',
                            onTap: _back,
                          ),
                          const Spacer(),
                          // Mode pill switcher [ Video | Pose ]
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: const Color(0x9908080A),
                              borderRadius: CinemaSpacing.radiusPill,
                              border: Border.all(
                                color: CinemaColors.glassBorder,
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _TopModeTab(
                                  label: 'Video',
                                  active: _mode == CameraCaptureMode.video,
                                  onTap: () =>
                                      _switchMode(CameraCaptureMode.video),
                                ),
                                _TopModeTab(
                                  label: 'Pose',
                                  active: _mode == CameraCaptureMode.pose,
                                  onTap: () =>
                                      _switchMode(CameraCaptureMode.pose),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          _CamCircleBtn(
                            icon: LucideIcons.sparkles,
                            label: 'Ghost controls',
                            active: _showGhostControls,
                            onTap: () {
                              CinemaHaptics.tick();
                              setState(() {
                                _showGhostControls = !_showGhostControls;
                                if (_showGhostControls) _showMoodDial = false;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_mode == CameraCaptureMode.video) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isRecording
                                        ? CinemaColors.tallyRed
                                        : const Color(0x8808080A),
                                    borderRadius: CinemaSpacing.radiusPill,
                                  ),
                                  child: isRecording
                                      ? AnimatedBuilder(
                                          animation: _takeController,
                                          builder: (_, _) => Text(
                                            _formatTimecode(
                                              _takeController.value *
                                                  _activeShot.durationSeconds,
                                            ),
                                            style: CinemaTypography.monoTimecode
                                                .copyWith(fontSize: 12),
                                          ),
                                        )
                                      : Text(
                                          _activeShot.formattedDuration,
                                          style: CinemaTypography.monoTimecode
                                              .copyWith(fontSize: 11.5),
                                        ),
                                ),
                                const SizedBox(width: 6),
                                _MiniCamPill(
                                  label: _useCountdown ? '3s' : 'Now',
                                  active: _useCountdown,
                                  onTap: () {
                                    CinemaHaptics.tick();
                                    setState(
                                        () => _useCountdown = !_useCountdown);
                                  },
                                ),
                                const SizedBox(width: 6),
                              ],
                              _MiniCamPill(
                                label: _activeAspect.label,
                                onTap: _cycleAspect,
                              ),
                              const SizedBox(width: 6),
                              ValueListenableBuilder<CameraSessionState>(
                                valueListenable: _cameraController.stateNotifier,
                                builder: (_, session, _) => _MiniCamPill(
                                  label: session.lensDirection ==
                                          CameraLensDirection.front
                                      ? 'Front'
                                      : 'Flip',
                                  onTap: _cameraController.flipCamera,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isRecording) ...[
                        const SizedBox(height: 12),
                        SubjectCueFlashOverlay(
                          shot: _activeShot,
                          takeAnimation: _takeController,
                        ),
                      ],
                      if (_savedBanner != null && !isRecording) ...[
                        const SizedBox(height: 10),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: CinemaColors.cinemaAmber,
                              borderRadius: CinemaSpacing.radiusPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.check,
                                  size: 14,
                                  color: CinemaColors.oledBlack,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _savedBanner!,
                                  style: CinemaTypography.bodyPrimary.copyWith(
                                    color: CinemaColors.oledBlack,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 9. Clean Bottom Dock
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: <Color>[CinemaColors.hudScrimBottom, Color(0x00000000)],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Ghost Opacity + Blur control popover
                      if (_showGhostControls)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xD9121216),
                            borderRadius: CinemaSpacing.radius18,
                            border: Border.all(
                              color: CinemaColors.glassBorder,
                              width: 0.85,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SliderRow(
                                label: 'Ghost',
                                valueText: '${(_ghostOpacity * 100).round()}%',
                                value: _ghostOpacity,
                                min: 0.0,
                                max: 1.0,
                                onChanged: (v) =>
                                    setState(() => _ghostOpacity = v),
                              ),
                              _SliderRow(
                                label: 'Blur',
                                valueText: '${_ghostBlur.round()}',
                                value: _ghostBlur,
                                min: 0.0,
                                max: 30.0,
                                onChanged: (v) =>
                                    setState(() => _ghostBlur = v),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final ({String label, double sigma}) p
                                      in const [
                                    (label: 'Clear', sigma: 0.0),
                                    (label: 'Light', sigma: 6.0),
                                    (label: 'Soft', sigma: 12.0),
                                    (label: 'Dreamy', sigma: 20.0),
                                    (label: 'Mist', sigma: 28.0),
                                  ])
                                    _MiniCamPill(
                                      label: p.label,
                                      active: (_ghostBlur - p.sigma).abs() < 2.2,
                                      onTap: () {
                                        CinemaHaptics.tick();
                                        setState(() => _ghostBlur = p.sigma);
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  _MiniCamPill(
                                    label: _ghostScreenGlow
                                        ? 'Blend: Glow'
                                        : 'Blend: Soft',
                                    active: _ghostScreenGlow,
                                    onTap: () {
                                      CinemaHaptics.tick();
                                      setState(() =>
                                          _ghostScreenGlow = !_ghostScreenGlow);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                      // Collapsible live Color Mood LUT dial
                      if (_showMoodDial)
                        ColorMoodDial(
                          activeMood: activeMood,
                          onSelectMood: (mood) {
                            ref.read(activeMoodProvider.notifier).select(mood);
                          },
                          onClose: () => setState(() => _showMoodDial = false),
                        ),

                      // Pose cue pill + Photo/3D/Both toggle + carousel (in Pose Mode)
                      if (_mode == CameraCaptureMode.pose) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xA608080A),
                                    borderRadius: CinemaSpacing.radiusPill,
                                    border: Border.all(
                                      color: CinemaColors.glassBorder,
                                      width: 0.75,
                                    ),
                                  ),
                                  child: Text(
                                    '${_activePose.title} · ${_activePose.cueHint}',
                                    style: CinemaTypography.bodyPrimary.copyWith(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xA608080A),
                                  borderRadius: CinemaSpacing.radiusPill,
                                  border: Border.all(
                                    color: CinemaColors.glassBorder,
                                    width: 0.75,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: PoseOverlayStyle.values.map((s) {
                                    final bool selected =
                                        _poseOverlayStyle == s;
                                    final String shortLabel = switch (s) {
                                      PoseOverlayStyle.photo => 'Photo',
                                      PoseOverlayStyle.model3d => '3D',
                                      PoseOverlayStyle.both => 'Both',
                                    };
                                    return GestureDetector(
                                      onTap: () {
                                        CinemaHaptics.tick();
                                        setState(() => _poseOverlayStyle = s);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? CinemaColors.cinemaAmber
                                              : const Color(0x00000000),
                                          borderRadius:
                                              CinemaSpacing.radiusPill,
                                        ),
                                        child: Text(
                                          shortLabel,
                                          style: CinemaTypography.bodyPrimary
                                              .copyWith(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? CinemaColors.oledBlack
                                                : CinemaColors.crispOffWhite,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(growable: false),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 62,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: CinemaLibrary.poses.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final PhotoPose pose = CinemaLibrary.poses[index];
                              final bool selected = pose.id == _activePose.id;
                              return GestureDetector(
                                onTap: () {
                                  CinemaHaptics.tick();
                                  setState(() => _activePose = pose);
                                },
                                child: AnimatedContainer(
                                  duration: CinemaMotion.fast,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: CinemaSpacing.radius14,
                                    border: Border.all(
                                      color: selected
                                          ? CinemaColors.cinemaAmber
                                          : CinemaColors.glassBorder,
                                      width: selected ? 2.0 : 0.8,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Image.asset(
                                    pose.imageAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const ColoredBox(
                                      color: CinemaColors.surfaceElevated,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Lens zoom pills (0.5x / 1x / 2x)
                      ValueListenableBuilder<CameraSessionState>(
                        valueListenable: _cameraController.stateNotifier,
                        builder: (_, session, _) => Center(
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: const Color(0x8808080A),
                              borderRadius: CinemaSpacing.radiusPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: FocalLengthHint.values.map((hint) {
                                final bool active = session.activeFocal == hint;
                                final String label = hint.zoomMultiplier == 0.5
                                    ? '0.5'
                                    : '${hint.zoomMultiplier.toInt()}x';
                                return GestureDetector(
                                  onTap: () =>
                                      _cameraController.setFocalHint(hint),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? CinemaColors.crispOffWhite
                                          : const Color(0x00000000),
                                      borderRadius: CinemaSpacing.radiusPill,
                                    ),
                                    child: Text(
                                      label,
                                      style: CinemaTypography.bodyPrimary
                                          .copyWith(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? CinemaColors.oledBlack
                                            : CinemaColors.crispOffWhite,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(growable: false),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Main shutter row: Saved Vault Thumb | Shutter | Filter/Next
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: GestureDetector(
                                onTap: () => context.go('/?tab=2'),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: CinemaColors.surfaceElevated,
                                    borderRadius: CinemaSpacing.radius14,
                                    border: Border.all(
                                      color: CinemaColors.glassBorder,
                                      width: 1.0,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: latestSaved?.previewAsset != null
                                      ? Image.asset(
                                          latestSaved!.previewAsset!,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          LucideIcons.folderOpen,
                                          size: 20,
                                          color: CinemaColors.crispOffWhite,
                                        ),
                                ),
                              ),
                            ),
                          ),
                          MorphingShutterButton(
                            phase: _mode == CameraCaptureMode.pose
                                ? TakePhase.standby
                                : _phase,
                            onTap: _onShutterPressed,
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (_mode == CameraCaptureMode.video &&
                                    _template != null &&
                                    _template.shots.length > 1) ...[
                                  _CamCircleBtn(
                                    icon: LucideIcons.skipForward,
                                    label: 'Next shot',
                                    onTap: _advanceShot,
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                _CamCircleBtn(
                                  icon: LucideIcons.slidersHorizontal,
                                  label: 'Color filters',
                                  active: _showMoodDial,
                                  onTap: () {
                                    CinemaHaptics.tick();
                                    setState(() {
                                      _showMoodDial = !_showMoodDial;
                                      if (_showMoodDial) {
                                        _showGhostControls = false;
                                      }
                                    });
                                  },
                                ),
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

class _CamCircleBtn extends StatelessWidget {
  const _CamCircleBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return CinemaTactilePressable(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: label,
        child: ClipRRect(
          borderRadius: CinemaSpacing.radiusPill,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: active
                    ? CinemaColors.cinemaAmber
                    : const Color(0x9908080A),
                shape: BoxShape.circle,
                border: Border.all(
                  color: active
                      ? CinemaColors.cinemaAmber
                      : CinemaColors.glassBorder,
                  width: 0.8,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 17,
                color: active
                    ? CinemaColors.oledBlack
                    : CinemaColors.crispOffWhite,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopModeTab extends StatelessWidget {
  const _TopModeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: CinemaMotion.fast,
        curve: CinemaMotion.expoOut,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        decoration: BoxDecoration(
          color: active ? CinemaColors.crispOffWhite : const Color(0x00000000),
          borderRadius: CinemaSpacing.radiusPill,
        ),
        child: Text(
          label,
          style: CinemaTypography.bodyPrimary.copyWith(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? CinemaColors.oledBlack : CinemaColors.crispOffWhite,
          ),
        ),
      ),
    );
  }
}

class _MiniCamPill extends StatelessWidget {
  const _MiniCamPill({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return CinemaTactilePressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? CinemaColors.cinemaAmberDim : const Color(0x8808080A),
          borderRadius: CinemaSpacing.radiusPill,
          border: Border.all(
            color: active ? CinemaColors.cinemaAmber : CinemaColors.glassBorder,
            width: 0.75,
          ),
        ),
        child: Text(
          label,
          style: CinemaTypography.bodyPrimary.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active
                ? CinemaColors.cinemaAmber
                : CinemaColors.crispOffWhite,
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(
            label,
            style: CinemaTypography.bodySecondary.copyWith(
              fontSize: 12,
              color: CinemaColors.crispOffWhite,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: CinemaColors.cinemaAmber,
              inactiveTrackColor: CinemaColors.strongBorder,
              thumbColor: CinemaColors.crispOffWhite,
              trackHeight: 2.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              min: min,
              max: max,
              value: value.clamp(min, max),
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            valueText,
            textAlign: TextAlign.right,
            style: CinemaTypography.monoTimecode.copyWith(fontSize: 11),
          ),
        ),
      ],
    );
  }
}
