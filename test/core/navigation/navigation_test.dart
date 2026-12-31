import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/navigation/main_shell.dart';
import 'package:ironprep/core/theme/app_theme.dart';

import '../../test_helpers.dart';

void main() {
  Future<void> pumpShell(WidgetTester tester) async => pumpWithDatabase(
    tester,
    await testDatabase(profile: sampleProfile),
    app: MaterialApp(theme: AppTheme.dark, home: const MainShell()),
  );

  testWidgets('the bottom bar changes the screen', (tester) async {
    await pumpShell(tester);

    for (final tab in ['Tuppers', 'Progress', 'Workout']) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, tab), findsOneWidget);
    }
  });

  testWidgets('settings open from every tab and go back to it', (tester) async {
    await pumpShell(tester);

    for (final tab in ['Workout', 'Tuppers', 'Progress']) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Daily targets'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, tab), findsOneWidget);
    }
  });

  testWidgets('settings show the credits and the legal notice', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    for (final (item, text) in [
      ('Data credits', 'USDA FoodData Central'),
      ('Data credits', 'MoveKit (movekit.com), under the CC BY 4.0'),
      ('Legal notice', 'does not give medical'),
    ]) {
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
