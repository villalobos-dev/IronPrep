import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/theme/app_sizes.dart';
import 'package:ironprep/core/theme/app_theme.dart';
import 'package:ironprep/core/widgets/app_card.dart';
import 'package:ironprep/core/widgets/error_dialog.dart';
import 'package:ironprep/core/widgets/number_field.dart';
import 'package:ironprep/core/widgets/primary_button.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.dark,
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  group('PrimaryButton', () {
    testWidgets('is tall and reacts to a tap', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        PrimaryButton(label: 'Save', onPressed: () => taps++),
      );

      await tester.tap(find.text('Save'));

      expect(taps, 1);
      expect(
        tester.getSize(find.byType(PrimaryButton)).height,
        greaterThanOrEqualTo(AppSizes.mainButtonHeight),
      );
    });

    testWidgets('ignores taps while loading', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        PrimaryButton(label: 'Save', isLoading: true, onPressed: () => taps++),
      );

      await tester.tap(find.text('Save'));

      expect(taps, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  testWidgets('AppCard shows its child and reacts to a tap', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      AppCard(
        accent: Colors.blue,
        onTap: () => taps++,
        child: const Text('Frozen'),
      ),
    );

    await tester.tap(find.text('Frozen'));

    expect(taps, 1);
  });

  group('NumberField', () {
    test('parse accepts a point or a comma', () {
      expect(NumberField.parse('72.5'), 72.5);
      expect(NumberField.parse('72,5'), 72.5);
      expect(NumberField.parse('80'), 80);
      expect(NumberField.parse(''), isNull);
      expect(NumberField.parse(','), isNull);
    });

    testWidgets('reports the number and rejects other text', (tester) async {
      double? value;
      await _pump(
        tester,
        NumberField(
          label: 'Weight',
          allowDecimals: true,
          onChanged: (v) => value = v,
        ),
      );

      await tester.enterText(find.byType(NumberField), '72,5');
      expect(value, 72.5);

      await tester.enterText(find.byType(NumberField), '72,5,1');
      expect(find.text('72,5'), findsOneWidget);
      expect(value, 72.5);
    });

    testWidgets('rejects decimals by default', (tester) async {
      await _pump(tester, const NumberField(label: 'Reps'));

      await tester.enterText(find.byType(NumberField), '8');
      await tester.enterText(find.byType(NumberField), '8.5');

      expect(find.text('8'), findsOneWidget);
    });

    testWidgets('shows the validator error', (tester) async {
      await _pump(
        tester,
        NumberField(
          label: 'Calories',
          validator: (v) => v == null || v < 1200 ? 'Too low' : null,
        ),
      );

      await tester.enterText(find.byType(NumberField), '900');
      await tester.pump();
      expect(find.text('Too low'), findsOneWidget);

      await tester.enterText(find.byType(NumberField), '2800');
      await tester.pump();
      expect(find.text('Too low'), findsNothing);
    });
  });

  testWidgets('showErrorDialog shows the problem and closes', (tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showErrorDialog(
            context,
            title: 'Target impossible',
            message: 'Lower the protein.',
          ),
          child: const Text('Open'),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Target impossible'), findsOneWidget);
    expect(find.text('Lower the protein.'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Target impossible'), findsNothing);
  });
}
