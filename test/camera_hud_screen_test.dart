import 'package:cineguide/features/camera_hud/camera_hud_screen.dart';
import 'package:cineguide/features/camera_hud/controllers/horizon_sensor_controller.dart';
import 'package:cineguide/features/camera_hud/widgets/composition_frame_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> pumpFrames(WidgetTester tester, {int ms = 350}) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
  }

  group('HorizonSensorController', () {
    test('locks within ±1.5° of 0.0° and unlocks outside hysteresis band', () {
      final controller = HorizonSensorController(
        targetRollDegrees: 0.0,
        enableHardwareStreams: false,
      );
      addTearDown(controller.dispose);

      expect(controller.telemetryNotifier.value.isLocked, isTrue);

      controller.setSimulatedRoll(1.4);
      expect(controller.telemetryNotifier.value.isLocked, isTrue);

      controller.setSimulatedRoll(2.5);
      expect(controller.telemetryNotifier.value.isLocked, isFalse);

      controller.setSimulatedRoll(-1.5);
      expect(controller.telemetryNotifier.value.isLocked, isTrue);
    });

    test('supports Dutch Tilt target roll lock and snapToTarget', () {
      final controller = HorizonSensorController(
        targetRollDegrees: 14.0,
        enableHardwareStreams: false,
      );
      addTearDown(controller.dispose);

      controller.setSimulatedRoll(0.0);
      expect(controller.telemetryNotifier.value.isLocked, isFalse);

      controller.setSimulatedRoll(13.2);
      expect(controller.telemetryNotifier.value.isLocked, isTrue);

      controller.setSimulatedRoll(20.0);
      expect(controller.telemetryNotifier.value.isLocked, isFalse);

      controller.snapToTarget();
      expect(controller.telemetryNotifier.value.rollDegrees, 14.0);
      expect(controller.telemetryNotifier.value.isLocked, isTrue);
    });
  });

  group('CameraHudScreen', () {
    testWidgets(
        'renders Simulated Fallback HUD on 390x844 mobile viewport and cycles controls',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_02',
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      await pumpFrames(tester, ms: 400);

      expect(find.text('<- BRIEF'), findsOneWidget);
      expect(find.text('GUIDED VIEWFINDER'), findsOneWidget);
      expect(find.text('00:00.00'), findsOneWidget);
      expect(find.text('Knee-Level Stride Track'), findsOneWidget);
      expect(find.text('SIM'), findsOneWidget);

      // Cycle aspect ratio 2.39:1 -> 16:9 -> 9:16
      expect(find.text('2.39:1'), findsOneWidget);
      await tester.tap(find.text('2.39:1'));
      await pumpFrames(tester, ms: 120);
      expect(find.text('16:9'), findsOneWidget);
      await tester.tap(find.text('16:9'));
      await pumpFrames(tester, ms: 120);
      expect(find.text('9:16'), findsOneWidget);

      // Cycle grid mode 3x3 -> CROSS -> PHI -> OFF
      expect(find.text('GRID ${CompositionGridMode.thirds.label}'), findsOneWidget);
      await tester.tap(find.text('GRID 3x3'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('GRID CROSS'), findsOneWidget);
      await tester.tap(find.text('GRID CROSS'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('GRID PHI'), findsOneWidget);
      await tester.tap(find.text('GRID PHI'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('GRID OFF'), findsOneWidget);

      // Cycle guide opacity 100% -> 50% -> OFF
      expect(find.text('GUIDE 100%'), findsOneWidget);
      await tester.tap(find.text('GUIDE 100%'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('GUIDE 50%'), findsOneWidget);
      await tester.tap(find.text('GUIDE 50%'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('GUIDE OFF'), findsOneWidget);

      // Lens selector & FLIP toggle in simulated mode
      await tester.tap(find.text('2x'));
      await pumpFrames(tester, ms: 100);
      await tester.tap(find.text('FLIP'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('FRONT'), findsOneWidget);
    });

    testWidgets('supports SIM TILT trim and Dutch lock telemetry on esw_01',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CameraHudScreen(
              shotId: 'esw_01',
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      await pumpFrames(tester, ms: 350);

      expect(find.text('DUTCH LOCKED +14.0°'), findsOneWidget);

      await tester.tap(find.text('SIM TILT'));
      await pumpFrames(tester, ms: 180);
      expect(find.text('ROLL'), findsOneWidget);
      expect(find.text('SNAP'), findsOneWidget);

      // Drag slider left off target -> should show unlocked TILT state
      await tester.drag(find.byType(Slider), const Offset(-140, 0));
      await pumpFrames(tester, ms: 120);
      expect(find.textContaining('TILT '), findsOneWidget);

      // Tap SNAP -> locks back to Dutch +14.0°
      await tester.tap(find.text('SNAP'));
      await pumpFrames(tester, ms: 120);
      expect(find.text('DUTCH LOCKED +14.0°'), findsOneWidget);
    });
  });
}
