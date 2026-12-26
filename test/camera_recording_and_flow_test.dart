import 'package:cineguide/data/cinema_providers.dart';
import 'package:cineguide/features/camera_hud/camera_hud_screen.dart';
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

  group('CameraHudScreen Step 5 (Recording, Cue Alerts, LUT Dial, Peek, Next)',
      () {
    testWidgets('runs 3-2-1 countdown into REC state and supports manual stop',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_01',
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      await pumpFrames(tester, ms: 200);

      expect(find.text('3S ON'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Start Recording'));
      await tester.pump();

      // Countdown reticle starts at 3
      expect(find.text('ROLLING IN'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.text('2'), findsOneWidget);

      // Advance past remaining countdown into active recording
      await tester.pump(const Duration(milliseconds: 2100));
      expect(find.text('REC'), findsOneWidget);
      expect(find.text('ROLLING IN'), findsNothing);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.bySemanticsLabel('Stop Recording'));
      await pumpFrames(tester, ms: 160);

      expect(find.text('REC'), findsNothing);
      expect(find.text('00:00.00'), findsOneWidget);
    });

    testWidgets(
        'flashes timed Subject Cue banner and auto-logs shot completion when 3S OFF',
        (tester) async {
      late ProviderContainer container;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container = ProviderContainer(),
          child: const MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_01', // 4.5s, cue at 2.2s: CUE SUBJECT: DROP CHIN SLOWLY
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      addTearDown(container.dispose);
      await pumpFrames(tester, ms: 200);

      await tester.tap(find.text('3S ON'));
      await pumpFrames(tester, ms: 100);
      expect(find.text('3S OFF'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Start Recording'));
      await tester.pump();
      expect(find.text('REC'), findsOneWidget);

      // Jump past 2.2s cue mark
      await tester.pump(const Duration(milliseconds: 2350));
      expect(find.text('CUE SUBJECT: DROP CHIN SLOWLY'), findsOneWidget);

      // Advance to full 4.5s completion
      await tester.pump(const Duration(milliseconds: 2300));
      expect(find.text('TAKE LOGGED ✓'), findsOneWidget);
      expect(container.read(completedShotsProvider).contains('mrp_01'), isTrue);
    });

    testWidgets('opens collapsible Live Color Mood LUT dial and swaps LUT live',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_01',
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      await pumpFrames(tester, ms: 200);

      // mrp_01 recommends Tokyo Cyber Night (CYBR)
      expect(find.text('CYBR'), findsOneWidget);
      await tester.tap(find.text('CYBR'));
      await pumpFrames(tester, ms: 200);

      expect(find.textContaining('LIVE COLOR MOOD //'), findsOneWidget);
      expect(find.text('NOIR'), findsOneWidget);

      await tester.tap(find.text('NOIR'));
      await pumpFrames(tester, ms: 180);

      await tester.tap(find.text('CLOSE'));
      await pumpFrames(tester, ms: 180);
      expect(find.textContaining('LIVE COLOR MOOD //'), findsNothing);
      expect(find.text('NOIR'), findsOneWidget);
    });

    testWidgets(
        'opens Quick-Peek Reminder Drawer and advances template shots via NEXT ->',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CameraHudScreen(
              shotId: 'mrp_01',
              templateId: 'tpl_midnight_rain',
              enableHardwareSensors: false,
              enableHardwareCamera: false,
            ),
          ),
        ),
      );
      await pumpFrames(tester, ms: 250);

      expect(find.text('Reflection Wipe Open'), findsOneWidget);
      expect(find.text('01/04 · NEXT ->'), findsOneWidget);

      // Open Quick-Peek Reminder Drawer
      await tester.tap(find.text('PEEK'));
      await pumpFrames(tester, ms: 380);
      expect(find.textContaining('QUICK PEEK //'), findsOneWidget);
      expect(find.text('SUBJECT TIMED CUES'), findsOneWidget);

      await tester.tap(find.text('X'));
      await pumpFrames(tester, ms: 320);

      // Advance in-place to Shot 02
      await tester.tap(find.text('01/04 · NEXT ->'));
      await pumpFrames(tester, ms: 260);
      expect(find.text('Knee-Level Stride Track'), findsOneWidget);
      expect(find.text('02/04 · NEXT ->'), findsOneWidget);
    });
  });
}
