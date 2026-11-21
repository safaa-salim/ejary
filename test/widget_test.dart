import 'package:flutter_test/flutter_test.dart';
import 'package:ejar/main.dart';

void main() {
  testWidgets('Ejar app displays the current splash screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const EjarApp());
    await tester.pumpAndSettle();

    expect(find.text('Ejary | إيجاري'), findsOneWidget);
  });
}
