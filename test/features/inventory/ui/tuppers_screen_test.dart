import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/inventory/ui/tupper_card.dart';
import 'package:ironprep/inventory_demo.dart';

import '../../../test_helpers.dart';

void main() {
  Future<void> pumpTuppers(WidgetTester tester, {bool samples = true}) async {
    // Tall enough to build every card.
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await testDatabase(profile: sampleProfile);
    if (samples) await addSampleData(db);
    await pumpWithDatabase(tester, db);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Tuppers'));
    await tester.pumpAndSettle();
  }

  Future<void> tapOn(WidgetTester tester, String card, String button) async {
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(TupperCard, card),
        matching: find.text(button),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an empty inventory says so', (tester) async {
    await pumpTuppers(tester, samples: false);

    expect(find.textContaining('No tuppers yet'), findsOneWidget);
  });

  testWidgets('each card says how old the tupper is', (tester) async {
    await pumpTuppers(tester);

    expect(find.text('Day 5. Too old to eat.'), findsOneWidget);
    expect(find.text('Day 3. Eat it today.'), findsOneWidget);
    expect(find.text('Day 1. 2 days left.'), findsOneWidget);
    expect(find.text('Day 12. Frozen.'), findsOneWidget);
  });

  testWidgets('eaten removes one tupper and undo puts it back', (tester) async {
    await pumpTuppers(tester);

    await tapOn(tester, 'Teriyaki chicken × 3', 'Eaten');
    expect(find.text('Teriyaki chicken × 2'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Teriyaki chicken × 3'), findsOneWidget);
  });

  testWidgets('a tupper moves to the freezer and to the fridge', (
    tester,
  ) async {
    await pumpTuppers(tester);

    await tapOn(tester, 'Tuna pasta salad', 'Freeze');
    expect(find.text('Day 1. Frozen.'), findsOneWidget);

    await tapOn(tester, 'Chickpea stew × 2', 'To fridge');
    expect(find.text('Day 12. 1 day left.'), findsOneWidget);
    expect(find.text('Day 12. Frozen.'), findsOneWidget);
  });

  testWidgets('an old tupper can only be thrown away', (tester) async {
    await pumpTuppers(tester);

    await tapOn(tester, 'Salmon with rice', 'Throw away');
    expect(find.text('Salmon with rice'), findsNothing);
  });
}
