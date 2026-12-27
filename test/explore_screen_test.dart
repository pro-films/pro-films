import 'package:cineguide/core/models/models.dart';
import 'package:cineguide/data/cinema_library.dart';
import 'package:cineguide/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildApp() => const ProviderScope(child: CineGuideApp());

  Future<void> pumpFrames(WidgetTester tester, {int ms = 360}) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
  }

  group('CINEGUIDE 6.0 Photo-First HomeShell', () {
    testWidgets('launches directly on Photos tab with 70 verified poses and zero 3D toggle',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      // Photos is the primary first tab
      expect(find.text('Photos'), findsAtLeastNWidgets(2));
      expect(find.text('Videos'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('${CinemaLibrary.poses.length}'), findsOneWidget);
      expect(CinemaLibrary.poses.length, greaterThanOrEqualTo(1070));
      expect(find.text('Tap any pose to match it in your camera'), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.bySemanticsLabel('Random pose'), findsOneWidget);

      // Zero 3D options in Photos
      expect(find.text('3D'), findsNothing);

      // Friendly pose categories
      expect(find.text('Selfie'), findsOneWidget);
      expect(find.text('Standing'), findsOneWidget);
      expect(find.text('Walking'), findsAtLeastNWidgets(1));
      expect(find.text('Seated'), findsOneWidget);

      // Filter by Graduation and favorite a pose
      final Finder chipStrip = find.byType(ListView).first;
      await tester.drag(chipStrip, const Offset(-320, 0));
      await pumpFrames(tester, ms: 200);
      await tester.tap(find.text('Graduation'));
      await pumpFrames(tester);
      expect(
        find.text('${CinemaLibrary.posesByCategory(PoseCategory.graduation).length}'),
        findsOneWidget,
      );
      expect(find.text('Diploma Smile'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Favorite Diploma Smile'));
      await pumpFrames(tester);
      await tester.tap(find.bySemanticsLabel('Saved poses'));
      await pumpFrames(tester);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Diploma Smile'), findsOneWidget);
    });

    testWidgets('switches cleanly to Videos tab and Saved tab', (tester) async {
      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      await tester.tap(find.text('Videos'));
      await pumpFrames(tester);
      expect(find.text('CINEGUIDE'), findsOneWidget);
      expect(find.text('Midnight Rain Protagonist'), findsOneWidget);
      expect(find.text('Shoot Sequence'), findsOneWidget);

      await tester.tap(find.text('Coffee'));
      await pumpFrames(tester);
      expect(find.text('Golden Hour Coffee Ritual'), findsAtLeastNWidgets(1));

      // Visual Shot Idea Dice
      await tester.tap(find.bySemanticsLabel('Random shot'));
      await pumpFrames(tester, ms: 380);
      expect(find.text('Shuffle'), findsOneWidget);
      expect(find.text('Open Shot'), findsOneWidget);
      Navigator.of(tester.element(find.text('Shuffle'))).pop();
      await pumpFrames(tester);

      await tester.tap(find.text('Saved'));
      await pumpFrames(tester);
      expect(find.text('Album: CINEGUIDE'), findsOneWidget);
      expect(find.text('No takes yet'), findsOneWidget);
    });
  });
}
