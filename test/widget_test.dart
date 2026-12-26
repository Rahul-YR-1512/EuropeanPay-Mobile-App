
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('European Pay app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const EuropeanPayApp());

    // Advance the test clock so the initial timer can complete.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('EUROPEAN PAY'), findsOneWidget);
  });
}
