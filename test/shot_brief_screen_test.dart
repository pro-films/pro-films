import 'package:cineguide/core/theme/theme.dart';
import 'package:cineguide/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildApp() {
    return const ProviderScope(
      child: CineGuideApp(),
    );
  }

  Future<void> pumpFrames(WidgetTester tester, {int ms = 420}) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
  }

  Future<void> openFeaturedBrief(WidgetTester tester) async {
    await tester.pumpWidget(buildApp());
    await pumpFrames(tester);
    await tester.tap(find.text('OPEN DIRECTOR BRIEF'));
    await pumpFrames(tester);
  }

  group('ShotBriefScreen (Director Brief & Blocking Stage)', () {
    testWidgets(
        'renders Blocking Stage on 390x844 mobile viewport, toggles view/play/speed',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await openFeaturedBrief(tester);

      expect(find.text('DIRECTOR BRIEF'), findsOneWidget);
      expect(find.text('TOP VIEW'), findsOneWidget);
      expect(find.text('SIDE VIEW'), findsOneWidget);
      expect(find.text('TOP PLAN / FLOOR AXIS'), findsOneWidget);

      // Toggle TOP -> SIDE view
      await tester.tap(find.text('SIDE VIEW'));
      await pumpFrames(tester, ms: 380);
      expect(find.text('SIDE PROFILE / Z-HEIGHT'), findsOneWidget);

      // Toggle speed 1x -> 0.5x
      expect(find.text('1x'), findsOneWidget);
      await tester.tap(find.text('1x'));
      await pumpFrames(tester, ms: 200);
      expect(find.text('0.5x'), findsOneWidget);

      // Toggle Play/Pause semantic button
      await tester.tap(find.bySemanticsLabel('Pause'));
      await pumpFrames(tester, ms: 160);
      expect(find.bySemanticsLabel('Play'), findsOneWidget);
    });

    testWidgets(
        'switches OPERATOR and SUBJECT panels and scrubs on timed cue tap',
        (tester) async {
      await openFeaturedBrief(tester);

      // OPERATOR tab visible by default
      expect(find.text('// STANCE & GRIP'), findsOneWidget);
      expect(find.text('PRO TIP // LIGHTING & FRAMING'), findsOneWidget);

      // Switch to SUBJECT tab
      await tester.tap(find.text('SUBJECT'));
      await pumpFrames(tester, ms: 320);

      expect(find.text('SHOW TALENT CUE CARD'), findsOneWidget);
      expect(find.text('TIMED ACTION TIMELINE'), findsOneWidget);
      expect(find.text('02.2s'), findsOneWidget);

      // Tap the 02.2s cue to scrub playback (scroll cue into view first)
      await tester.ensureVisible(find.text('02.2s'));
      await pumpFrames(tester, ms: 160);
      await tester.tap(find.text('02.2s'));
      await tester.pump();
      expect(find.textContaining('00:02.'), findsOneWidget);
    });

    testWidgets('opens Show Talent full-screen 3-step cue card and flips back',
        (tester) async {
      await openFeaturedBrief(tester);

      await tester.tap(find.text('TALENT'));
      await pumpFrames(tester, ms: 420);

      expect(find.text('TALENT CUE CARD'), findsOneWidget);
      expect(find.text('FLIP 180°'), findsOneWidget);
      expect(find.text('FLIP BACK TO BRIEF'), findsOneWidget);
      expect(find.text('AT 00.0s'), findsOneWidget);
      expect(find.text('AT 02.2s'), findsOneWidget);
      expect(find.text('AT 03.7s'), findsOneWidget);

      await tester.tap(find.text('FLIP BACK TO BRIEF'));
      await pumpFrames(tester, ms: 420);

      expect(find.text('TALENT CUE CARD'), findsNothing);
      expect(find.text('DIRECTOR BRIEF'), findsOneWidget);
    });

    testWidgets(
        'switches shots on filmstrip, marks complete, and launches camera route',
        (tester) async {
      await openFeaturedBrief(tester);

      expect(find.text('SEQUENCE SHOTS (4)'), findsOneWidget);
      expect(find.text('0/4 DONE'), findsOneWidget);

      // Mark Shot 01 complete
      await tester.tap(find.text('MARK DONE'));
      await pumpFrames(tester, ms: 180);
      expect(find.text('1/4 DONE'), findsOneWidget);
      expect(find.text('✓ COMPLETED'), findsOneWidget);

      // Switch to Shot 02 via filmstrip
      await tester.tap(find.text('Knee-Level Stride Track'));
      await pumpFrames(tester, ms: 260);
      expect(find.text('SHOT 02 // KNEE-LEVEL STRIDE TRACK'), findsOneWidget);

      // Launch guided camera HUD route shell
      await tester.tap(find.text('LAUNCH GUIDED CAMERA'));
      await pumpFrames(tester, ms: 420);
      expect(find.text('GUIDED VIEWFINDER'), findsOneWidget);
      expect(find.text('Knee-Level Stride Track'), findsOneWidget);

      // Verify back button works
      await tester.tap(find.text('<- BRIEF'));
      await pumpFrames(tester, ms: 380);
      expect(find.text('DIRECTOR BRIEF'), findsOneWidget);

      // Ensure CinemaColors referenced cleanly (theme sanity)
      expect(CinemaColors.cinemaAmber, const Color(0xFFF5A623));
    });
  });
}
