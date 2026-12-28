import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/main.dart';

void main() {
  testWidgets('App starts on the Workout tab', (tester) async {
    await tester.pumpWidget(const IronPrepApp());

    expect(find.widgetWithText(AppBar, 'Workout'), findsOneWidget);
  });
}
