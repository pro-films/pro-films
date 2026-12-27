import 'package:cineguide/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> openFeaturedBrief(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CineGuideApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Navigate to Videos tab (Photos is now Tab 0)
    await tester.tap(find.text('Videos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Shoot Sequence'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 420));
  }

  group('ShotBriefScreen 4.0 (Real Video Preview & 3D Character Studio)', () {
    testWidgets(
        'defaults to Preview on 390x844 mobile viewport and toggles 3D Stage / speed / play',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await openFeaturedBrief(tester);

      expect(find.text('Preview'), findsOneWidget);
      expect(find.text('3D Stage'), findsOneWidget);
      expect(find.text('Lens POV'), findsNothing);
      expect(find.text('Open Camera'), findsOneWidget);

      // Toggle speed & play/pause inside Preview mode
      await tester.tap(find.text('1x'));
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.text('0.5x'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.bySemanticsLabel('Play'), findsOneWidget);

      // Switch to upgraded 3D Stage
      await tester.tap(find.text('3D Stage'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(find.text('Orbit'), findsOneWidget);
      expect(find.text('Lens POV'), findsOneWidget);
      expect(find.text('Top'), findsOneWidget);

      // Switch 3D camera presets
      await tester.tap(find.text('Lens POV'));
      await tester.pump(const Duration(milliseconds: 160));
      await tester.tap(find.text('Top'));
      await tester.pump(const Duration(milliseconds: 160));
    });

    testWidgets('switches shots on photo strip and opens Show Friend cue card',
        (tester) async {
      await openFeaturedBrief(tester);

      await tester.tap(find.text('Shot 2'));
      await tester.pump(const Duration(milliseconds: 220));
      expect(find.text('Knee-Level Stride Track'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Show Friend'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 380));
      expect(find.text('TALENT CUE CARD'), findsOneWidget);
      expect(find.text('FLIP BACK TO BRIEF'), findsOneWidget);
    });
  });
}
