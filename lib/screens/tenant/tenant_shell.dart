import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/finance_ops.dart';
import '../../models/tenant_staff.dart';
import '../../services/auth_service.dart';
import '../../services/rent_service.dart';
import '../../services/tenant_staff_service.dart';
import '../../utils/formatters.dart';
import '../operations/complaints_screen.dart';
import '../operations/notices_screen.dart';

class TenantShell extends StatefulWidget {
  const TenantShell({
    super.key,
    required this.appUser,
  });

  final AppUser appUser;

  @override
  State<TenantShell> createState() => _TenantShellState();
}

class _TenantShellState extends State<TenantShell> {
  final _tenantService = TenantStaffService();
  final _rentService = RentService();
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ownerId = widget.appUser.ownerId ?? '';
    final branchId = widget.appUser.branchIds.isNotEmpty
        ? widget.appUser.branchIds.first
        : '';
    final tenantId = widget.appUser.tenantId ?? '';
    final titles = ['My Room', 'Rent Dues', 'Payment History', 'More'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tabIndex]),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            onPressed: () => AuthService().signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: (ownerId.isEmpty || branchId.isEmpty || tenantId.isEmpty)
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Your tenant profile is not linked to a room yet. Ask your PG Owner to invite you from the Tenants screen.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : StreamBuilder<Tenant?>(
              stream: _tenantService.watchSingleTenant(
                ownerId,
                branchId,
                tenantId,
              ),
              builder: (context, tSnap) {
                final tenant = tSnap.data;

                return IndexedStack(
                  index: _tabIndex,
                  children: [
                    _MyRoomTab(tenant: tenant, loading: tSnap.connectionState == ConnectionState.waiting),
                    _MyDuesTab(
                      rentService: _rentService,
                      ownerId: ownerId,
                      branchId: branchId,
                      tenantId: tenantId,
                    ),
                    _MyHistoryTab(
                      rentService: _rentService,
                      ownerId: ownerId,
                      branchId: branchId,
                      tenantId: tenantId,
                    ),
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading:
                                    const Icon(Icons.report_problem_outlined),
                                title: const Text('My Complaints'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ComplaintsScreen(
                                        ownerId: ownerId,
                                        branchId: branchId,
                                        branchName: 'PG',
                                        tenantId: tenantId,
                                        tenantName: tenant?.name ?? widget.appUser.name,
                                        roomNumber: tenant?.currentRoomNumber ?? '-',
                                        canResolve: false,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.campaign_outlined),
                                title: const Text('PG Notices'),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => NoticesScreen(
                                        ownerId: ownerId,
                                        branchId: branchId,
                                        branchName: 'PG',
                                        canEdit: false,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bed_outlined),
            selectedIcon: Icon(Icons.bed_rounded),
            label: 'My Room',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_rupee_outlined),
            selectedIcon: Icon(Icons.currency_rupee_rounded),
            label: 'Dues',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }
}

class _MyRoomTab extends StatelessWidget {
  const _MyRoomTab({required this.tenant, required this.loading});

  final Tenant? tenant;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (tenant == null) {
      return const Center(child: Text('Room details not found.'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tenant!.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Room: ${tenant!.currentRoomNumber ?? '-'}'),
                Text('Bed: ${tenant!.currentBedLabel ?? '-'}'),
                Text('Monthly Rent: ${formatRupees(tenant!.monthlyRent)}'),
                Text(
                  'Deposit: ${formatRupees(tenant!.depositAmount)} (${tenant!.depositStatus})',
                ),
                Text('Joined: ${formatDate(tenant!.joiningDate)}'),
                Text('Status: ${tenant!.status.name.toUpperCase()}'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MyDuesTab extends StatelessWidget {
  const _MyDuesTab({
    required this.rentService,
    required this.ownerId,
    required this.branchId,
    required this.tenantId,
  });

  final RentService rentService;
  final String ownerId;
  final String branchId;
  final String tenantId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RentInvoice>>(
      stream: rentService.watchTenantInvoices(ownerId, branchId, tenantId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data ?? [];
        if (list.isEmpty) {
          return const Center(child: Text('No rent invoices yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final inv = list[i];
            return Card(
              child: ListTile(
                title: Text('Month: ${inv.month}'),
                subtitle: Text(
                  'Due: ${formatRupees(inv.amountDue)} • Paid: ${formatRupees(inv.amountPaid)}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRupees(inv.balance),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(inv.status.toUpperCase(), style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MyHistoryTab extends StatelessWidget {
  const _MyHistoryTab({
    required this.rentService,
    required this.ownerId,
    required this.branchId,
    required this.tenantId,
  });

  final RentService rentService;
  final String ownerId;
  final String branchId;
  final String tenantId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PaymentRecord>>(
      stream: rentService.watchTenantPayments(ownerId, branchId, tenantId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data ?? [];
        if (list.isEmpty) {
          return const Center(child: Text('No payments recorded yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final p = list[i];
            return Card(
              child: ListTile(
                title: Text('${formatRupees(p.amount)} (${p.mode.toUpperCase()})'),
                subtitle: Text('${p.month} • ${formatDate(p.paidAt)}'),
              ),
            );
          },
        );
      },
    );
  }
}
