import 'package:flutter_test/flutter_test.dart';
import 'package:pg_management_saas/main.dart';
import 'package:pg_management_saas/utils/formatters.dart';

void main() {
  test('formatRupees formats Indian currency correctly', () {
    expect(formatRupees(0), '₹0');
    expect(formatRupees(850), '₹850');
    expect(formatRupees(8500), '₹8,500');
    expect(formatRupees(125000), '₹1,25,000');
  });

  testWidgets('AuthScreen renders when Firebase is not yet configured',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const PgManagementApp(firebaseReady: false),
    );

    expect(find.text('PG Management SaaS'), findsOneWidget);
    expect(find.text('Owner Login'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });
}
