import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/profile/domain/user_profile.dart';
import 'package:ironprep/features/profile/state/profile_notifier.dart';
import 'package:ironprep/main.dart';

import '../profile_test_helpers.dart';

void main() {
  Future<ProfileNotifier> pumpApp(
    WidgetTester tester, {
    UserProfile? saved,
  }) async {
    final notifier = await loadedNotifier(saved: saved);
    await tester.pumpWidget(withProfile(notifier, const IronPrepApp()));
    await tester.pumpAndSettle();
    return notifier;
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save targets'));
    await tester.pumpAndSettle();
  }

  testWidgets('the first run asks for the targets and opens the app', (
    tester,
  ) async {
    final notifier = await pumpApp(tester);
    expect(find.textContaining('Welcome to IronPrep'), findsOneWidget);
    expect(find.textContaining('does not give medical'), findsOneWidget);

    await tester.enterText(field('Calories per day'), '2800');
    await tester.enterText(field('Protein per day'), '150');
    await tester.enterText(field('Tuppers per day'), '2');
    await tester.enterText(field('Share of the day the tuppers cover'), '70');
    await tester.pump();
    expect(find.text('980 kcal, 52.5 g protein'), findsOneWidget);

    await save(tester);
    expect(notifier.profile!.dailyKcal, 2800);
    expect(find.widgetWithText(AppBar, 'Workout'), findsOneWidget);
  });

  testWidgets('empty and out of range values are not saved', (tester) async {
    final notifier = await pumpApp(tester);

    await tester.enterText(field('Calories per day'), '900');
    await save(tester);

    expect(find.text('Enter a number from 1200 to 5000'), findsOneWidget);
    expect(find.text('Enter a number from 40 to 300'), findsOneWidget);
    expect(find.text('Enter a number from 1 to 6'), findsOneWidget);
    expect(find.text('Enter a number from 10 to 100'), findsOneWidget);
    expect(notifier.profile, isNull);
  });

  testWidgets('settings show the targets and change them', (tester) async {
    await pumpApp(tester, saved: sampleProfile);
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
