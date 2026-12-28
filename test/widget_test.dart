import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/main.dart';

import 'features/profile/profile_test_helpers.dart';

void main() {
  testWidgets('App starts on the Workout tab', (tester) async {
    final notifier = await loadedNotifier(saved: sampleProfile);
    await tester.pumpWidget(withProfile(notifier, const IronPrepApp()));

    expect(find.widgetWithText(AppBar, 'Workout'), findsOneWidget);
  });
}
