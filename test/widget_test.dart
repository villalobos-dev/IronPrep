import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('App starts on the Workout tab', (tester) async {
    await pumpWithDatabase(tester, await testDatabase(profile: sampleProfile));

    expect(find.widgetWithText(AppBar, 'Workout'), findsOneWidget);
  });
}
