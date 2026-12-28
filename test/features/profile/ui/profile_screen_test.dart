import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/profile/data/profile_repository.dart';

import '../../../test_helpers.dart';

void main() {
  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save targets'));
    await tester.pumpAndSettle();
  }

  testWidgets('the first run asks for the targets and opens the app', (
    tester,
  ) async {
    final db = await testDatabase();
    await pumpWithDatabase(tester, db);
    expect(find.textContaining('Welcome to IronPrep'), findsOneWidget);
    expect(find.textContaining('does not give medical'), findsOneWidget);

    await tester.enterText(field('Calories per day'), '2800');
    await tester.enterText(field('Protein per day'), '150');
    await tester.enterText(field('Tuppers per day'), '2');
    await tester.enterText(field('Share of the day the tuppers cover'), '70');
    await tester.pump();
    expect(find.text('980 kcal, 52.5 g protein'), findsOneWidget);

    await save(tester);
    expect((await ProfileRepository(db).load())!.dailyKcal, 2800);
    expect(find.widgetWithText(AppBar, 'Workout'), findsOneWidget);
  });

  testWidgets('empty and out of range values are not saved', (tester) async {
    final db = await testDatabase();
    await pumpWithDatabase(tester, db);

    await tester.enterText(field('Calories per day'), '900');
    await save(tester);

    expect(find.text('Enter a number from 1200 to 5000'), findsOneWidget);
    expect(find.text('Enter a number from 40 to 300'), findsOneWidget);
    expect(find.text('Enter a number from 1 to 6'), findsOneWidget);
    expect(find.text('Enter a number from 10 to 100'), findsOneWidget);
    expect(await ProfileRepository(db).load(), isNull);
  });

  testWidgets('settings show the targets and change them', (tester) async {
    await pumpWithDatabase(tester, await testDatabase(profile: sampleProfile));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2800 kcal, 150 g protein, 2 tuppers'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Welcome to IronPrep'), findsNothing);

    await tester.enterText(field('Tuppers per day'), '1');
    await save(tester);

    expect(find.text('2800 kcal, 150 g protein, 1 tupper'), findsOneWidget);
  });
}
