import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/main.dart';

void main() {
  testWidgets('App starts and shows the placeholder screen', (tester) async {
    await tester.pumpWidget(const IronPrepApp());

    expect(find.text('IronPrep'), findsOneWidget);
  });
}
