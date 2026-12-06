import 'package:flutter_test/flutter_test.dart';
import 'package:sofra_customer_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SofraCustomerApp());
    expect(find.byType(SofraCustomerApp), findsOneWidget);
  });
}
