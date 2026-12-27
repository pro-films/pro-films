import 'package:cineguide/data/cinema_providers.dart';
import 'package:cineguide/features/camera_hud/camera_hud_screen.dart';
import 'package:cineguide/features/camera_hud/controllers/horizon_sensor_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> pumpFrames(WidgetTester tester, {int ms = 300}) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
  }

  group('HorizonSensorController', () {
    test('locks within ±1.5° and supports Dutch roll target', () {
      final controller = HorizonSensorController(
        targetRollDegrees: 14.0,
        enableHardwareStreams: false,
      );
      addTearDown(controller.dispose);

      controller.setSimulatedRoll(0.0);
      expect(controller.telemetryNotifier.value.isLocked, isFalse);

      controller.setSimulatedRoll(13.5);
      expect(controller.telemetryNotifier.value.isLocked, isTrue);

      controller.snapToTarget();
      expect(controller.telemetryNotifier.value.rollDegrees, 14.0);
    });
  });

  group('CameraHudScreen 2.0 (Blurred 3D Video + Blurred Pose Camera)', () {
    testWidgets('records Video take, shows cue alert, and saves to CINEGUIDE vault',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      late ProviderContainer container;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container = ProviderContainer(),
          child: const MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_01',
              templateId: 'tpl_midnight_rain',
              initialMode: CameraCaptureMode.video,
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      addTearDown(container.dispose);
      await pumpFrames(tester, ms: 200);

      expect(find.text('Photo'), findsOneWidget);
      expect(find.text('Video'), findsOneWidget);

      // Toggle off countdown for immediate record
      await tester.tap(find.text('3s'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('Now'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Start Recording'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2350));

      expect(find.text('CUE SUBJECT: DROP CHIN SLOWLY'), findsOneWidget);

      // Complete full 4.5s take -> saved directly to CINEGUIDE vault
      await tester.pump(const Duration(milliseconds: 2350));
      await tester.pump();
      expect(find.text('Saved to CINEGUIDE'), findsOneWidget);
      expect(container.read(capturedMediaProvider).length, 1);
      expect(container.read(completedShotsProvider).contains('mrp_01'), isTrue);
    });

    testWidgets(
        'Pose mode displays blurred pose ghost controls and captures photo to CINEGUIDE vault',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      late ProviderContainer container;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container = ProviderContainer(),
          child: const MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_01',
              initialMode: CameraCaptureMode.pose,
              initialPoseId: 'pose_over_shoulder',
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      addTearDown(container.dispose);
      await pumpFrames(tester, ms: 220);

      // Ensure no circular vignette ShaderMask and zero 3D toggle in Photo mode
      expect(find.byType(ShaderMask), findsNothing);
      expect(find.text('Photo'), findsOneWidget);
      expect(find.text('Video'), findsOneWidget);
      expect(find.text('3D'), findsNothing);
      expect(find.text('Both'), findsNothing);
      expect(find.text('Mirror'), findsOneWidget);

      // Tap one-tap Mirror flip
      await tester.tap(find.text('Mirror'));
      await pumpFrames(tester, ms: 120);

      // Open Ghost opacity + blur controls + Clear/Dreamy/Mist presets
      await tester.tap(find.bySemanticsLabel('Ghost controls'));
      await pumpFrames(tester, ms: 180);
      expect(find.text('Ghost'), findsOneWidget);
      expect(find.text('48%'), findsOneWidget);
      expect(find.text('Blur'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);
      expect(find.text('Soft'), findsOneWidget);
      expect(find.text('Dreamy'), findsOneWidget);
      expect(find.text('Mist'), findsOneWidget);
      expect(find.text('Guide: Footage'), findsNothing);
      expect(find.text('Blend: Glow'), findsOneWidget);
      await tester.tap(find.text('Clear'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('0'), findsOneWidget);
      await tester.tap(find.text('Dreamy'));
      await pumpFrames(tester, ms: 100);
      await tester.tap(find.text('Mist'));
      await pumpFrames(tester, ms: 100);
      await tester.tap(find.text('Blend: Glow'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('Blend: Soft'), findsOneWidget);

      // Close ghost panel and capture photo
      await tester.tap(find.bySemanticsLabel('Ghost controls'));
      await pumpFrames(tester, ms: 160);
      await tester.tap(find.bySemanticsLabel('Start Recording'));
      await pumpFrames(tester, ms: 220);

      expect(find.text('Photo saved to CINEGUIDE'), findsOneWidget);
      expect(container.read(capturedMediaProvider).length, 1);
    });

    testWidgets(
        'handles network catalog pose (px_selfie_1) cleanly in category-smart carousel',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      late ProviderContainer container;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container = ProviderContainer(),
          child: const MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_01',
              initialMode: CameraCaptureMode.pose,
              initialPoseId: 'px_selfie_1',
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      addTearDown(container.dispose);
      await pumpFrames(tester, ms: 200);

      expect(find.text('Mirror'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Start Recording'));
      await pumpFrames(tester, ms: 220);
      expect(find.text('Photo saved to CINEGUIDE'), findsOneWidget);
      expect(container.read(capturedMediaProvider).length, 1);
    });
  });
}
