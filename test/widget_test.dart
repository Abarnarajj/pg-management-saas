import 'package:flutter_test/flutter_test.dart';
import 'package:pg_management_saas/main.dart';

void main() {
  testWidgets('PG dashboard displays key metrics', (WidgetTester tester) async {
    await tester.pumpWidget(const PgDashboardApp());

    expect(find.text('Sunrise PG Dashboard'), findsOneWidget);
    expect(find.text('Total Beds'), findsOneWidget);
    expect(find.text('Occupied'), findsOneWidget);
    expect(find.text('Vacant'), findsOneWidget);
    expect(find.text('Rent Due'), findsWidgets);
  });
}
