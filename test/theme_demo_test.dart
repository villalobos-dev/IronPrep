import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/theme_demo.dart';

void main() {
  testWidgets('the theme demo builds and opens its pickers', (tester) async {
    tester.view.physicalSize = const Size(800, 2700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ThemeDemo());

    for (final (button, dialog) in [
      ('Open date picker', DatePickerDialog),
      ('Open time picker', TimePickerDialog),
    ]) {
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(find.byType(dialog), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });
}
