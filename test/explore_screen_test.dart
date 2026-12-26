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

  Future<void> pumpFrames(WidgetTester tester, {int ms = 450}) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: ms));
  }

  group('ExploreScreen (Cinema Deck)', () {
    testWidgets('renders wordmark, featured hero, occasion chips, and Bento cards',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      expect(find.text('CINEGUIDE'), findsOneWidget);
      expect(find.text('SEQUENCES'), findsAtLeastNWidgets(1));
      expect(find.text('IDEA VAULT'), findsOneWidget);
      expect(find.text('Midnight Rain Protagonist'), findsOneWidget);
      expect(find.text('OPEN DIRECTOR BRIEF'), findsOneWidget);
      expect(find.text('CAF-02'), findsAtLeastNWidgets(1));
      expect(find.text('Editorial Street Walk'), findsOneWidget);
    });

    testWidgets('filters templates when an occasion chip is tapped', (tester) async {
      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      await tester.tap(find.text('COFFEE & FOOD'));
      await pumpFrames(tester);

      expect(find.text('Golden Hour Coffee Ritual'), findsAtLeastNWidgets(1));
      expect(find.text("Chef's Pass Flame & Plate"), findsOneWidget);
      expect(find.text('Midnight Rain Protagonist'), findsNothing);
    });

    testWidgets('switches to Idea Vault, filters by query, and rolls Shot Idea Dice',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      // Switch to Idea Vault tab.
      await tester.tap(find.text('IDEA VAULT'));
      await pumpFrames(tester);

      expect(find.text('VAULT // 42 OF 42 SHOTS'), findsOneWidget);

      // Enter search query.
      await tester.enterText(find.byType(TextField), 'Espresso');
      await pumpFrames(tester, ms: 200);
      // Verify search reacts (0 or matching shots). Let's search a guaranteed keyword.
      await tester.enterText(find.byType(TextField), 'Crosswalk');
      await pumpFrames(tester, ms: 250);

      expect(find.textContaining('VAULT //'), findsOneWidget);
      expect(find.text('Crosswalk Whip Cut'), findsOneWidget);

      // Open Shot Idea Dice sheet.
      await tester.tap(find.text('DICE'));
      await pumpFrames(tester, ms: 400);

      expect(find.text('SHOT IDEA DICE // DRAW #01'), findsOneWidget);
      expect(find.text('RE-ROLL'), findsOneWidget);

      await tester.tap(find.text('RE-ROLL'));
      await pumpFrames(tester, ms: 400);
      expect(find.text('SHOT IDEA DICE // DRAW #02'), findsOneWidget);
    });

    testWidgets('navigates into ShotBriefScreen and back via GoRouter',
        (tester) async {
      await tester.pumpWidget(buildApp());
      await pumpFrames(tester);

      await tester.tap(find.text('OPEN DIRECTOR BRIEF'));
      await pumpFrames(tester, ms: 450);

      expect(find.text('DIRECTOR BRIEF'), findsOneWidget);
      expect(find.text('Midnight Rain Protagonist'), findsOneWidget);
      expect(find.text('SEQUENCE SHOTS (4)'), findsOneWidget);

      await tester.tap(find.text('<- DECK'));
      await pumpFrames(tester, ms: 400);

      expect(find.text('OPEN DIRECTOR BRIEF'), findsOneWidget);
    });
  });
}
