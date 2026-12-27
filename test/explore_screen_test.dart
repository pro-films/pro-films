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

  group('CINEGUIDE 2.0 HomeShell & Visual Feed', () {
    testWidgets('renders visual Cinema feed, occasion pills, and floating dock',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      expect(find.text('CINEGUIDE'), findsOneWidget);
      expect(find.text('Midnight Rain Protagonist'), findsOneWidget);
      expect(find.text('Shoot Sequence'), findsOneWidget);
      expect(find.text('Cinema'), findsOneWidget);
      expect(find.text('Poses'), findsAtLeastNWidgets(1));
      expect(find.text('Vault'), findsOneWidget);
    });

    testWidgets('filters Cinema feed via pill chips and opens visual dice',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      await tester.tap(find.text('Coffee'));
      await pumpFrames(tester);
      expect(find.text('Golden Hour Coffee Ritual'), findsAtLeastNWidgets(1));
      expect(find.text('Midnight Rain Protagonist'), findsNothing);

      // Visual Shot Idea Dice
      await tester.tap(find.bySemanticsLabel('Random shot'));
      await pumpFrames(tester, ms: 380);
      expect(find.text('Shuffle'), findsOneWidget);
      expect(find.text('Open Shot'), findsOneWidget);
    });

    testWidgets('switches cleanly to Poses gallery and Vault tab',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      await tester.tap(find.text('Poses'));
      await pumpFrames(tester);
      expect(find.text('60'), findsOneWidget);
      expect(find.text('Photos'), findsOneWidget);
      expect(find.text('3D'), findsOneWidget);
      expect(find.text('Selfie'), findsOneWidget);
      expect(find.text('Standing'), findsOneWidget);
      expect(find.text('Walking'), findsOneWidget);
      expect(find.text('Graduation'), findsOneWidget);

      // Toggle into 3D pose model gallery mode
      await tester.tap(find.text('3D'));
      await pumpFrames(tester);

      await tester.tap(find.text('Vault'));
      await pumpFrames(tester);
      expect(find.text('Album: CINEGUIDE'), findsOneWidget);
      expect(find.text('No takes yet'), findsOneWidget);
    });
  });
}
