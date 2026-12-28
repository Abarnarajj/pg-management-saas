import 'package:flutter_test/flutter_test.dart';
import 'package:pg_management_saas/main.dart';
import 'package:pg_management_saas/models/app_user.dart';
import 'package:pg_management_saas/models/room_bed.dart';
import 'package:pg_management_saas/models/tenant_staff.dart';
import 'package:pg_management_saas/utils/formatters.dart';

void main() {
  test('formatRupees formats Indian currency correctly', () {
    expect(formatRupees(0), '₹0');
    expect(formatRupees(850), '₹850');
    expect(formatRupees(8500), '₹8,500');
    expect(formatRupees(125000), '₹1,25,000');
  });

  test('formatDate and currentYearMonth format dates', () {
    final dt = DateTime(2026, 12, 5);
    expect(formatDate(dt), '05 Dec 2026');
    expect(currentYearMonth(dt), '2026-12');
  });

  test('Role, BedStatus, and TenantStatus parsing', () {
    expect(AppUser.parseRole('admin'), UserRole.admin);
    expect(AppUser.parseRole('staff'), UserRole.staff);
    expect(AppUser.parseRole('tenant'), UserRole.tenant);
    expect(Bed.parseStatus('vacant'), BedStatus.vacant);
    expect(Bed.parseStatus('occupied'), BedStatus.occupied);
    expect(Bed.parseStatus('notice'), BedStatus.notice);
    expect(Tenant.parseStatus('active'), TenantStatus.active);
    expect(Tenant.parseStatus('notice'), TenantStatus.notice);
    expect(Tenant.parseStatus('vacated'), TenantStatus.vacated);
  });

  testWidgets('AuthScreen renders with black & pink theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const PgManagementApp(firebaseReady: false),
    );

    expect(find.text('PG Management'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
  });
}
