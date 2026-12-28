import 'package:flutter_test/flutter_test.dart';
import 'package:pg_management_saas/main.dart';
import 'package:pg_management_saas/models/app_user.dart';
import 'package:pg_management_saas/utils/formatters.dart';

void main() {
  test('formatRupees formats Indian currency correctly', () {
    expect(formatRupees(0), '₹0');
    expect(formatRupees(850), '₹850');
    expect(formatRupees(8500), '₹8,500');
    expect(formatRupees(125000), '₹1,25,000');
  });

  test('AppUser role and status parsing', () {
    expect(AppUser.parseRole('admin'), UserRole.admin);
    expect(AppUser.parseRole('owner'), UserRole.owner);
    expect(AppUser.parseRole('staff'), UserRole.staff);
    expect(AppUser.parseRole('tenant'), UserRole.tenant);
    expect(AppUser.parseRole('unknown'), UserRole.owner);

    expect(AppUser.parseStatus('approved'), AccountStatus.approved);
    expect(AppUser.parseStatus('blocked'), AccountStatus.blocked);
    expect(AppUser.parseStatus('pending'), AccountStatus.pending);
  });

  testWidgets('AuthScreen renders with black & pink theme when unconfigured',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const PgManagementApp(firebaseReady: false),
    );

    expect(find.text('PG Management'), findsOneWidget);
    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });
}
