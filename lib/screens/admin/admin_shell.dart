import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({
    super.key,
    required this.adminUser,
  });

  final AppUser adminUser;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final AdminService _adminService = AdminService();
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final titles = ['Owner Requests', 'All Owners', 'Platform Totals'];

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
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _OwnersListTab(
            adminService: _adminService,
            pendingOnly: true,
          ),
          _OwnersListTab(
            adminService: _adminService,
            pendingOnly: false,
          ),
          _AdminTotalsTab(adminService: _adminService),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.pending_actions_outlined),
            selectedIcon: Icon(Icons.pending_actions_rounded),
            label: 'Requests',
          ),
          NavigationDestination(
            icon: Icon(Icons.business_outlined),
            selectedIcon: Icon(Icons.business_rounded),
            label: 'Owners',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Totals',
          ),
        ],
      ),
    );
  }
}

class _OwnersListTab extends StatelessWidget {
  const _OwnersListTab({
    required this.adminService,
    required this.pendingOnly,
  });

  final AdminService adminService;
  final bool pendingOnly;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StreamBuilder<List<AppUser>>(
      stream: adminService.watchOwners(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Error loading owners: ${snapshot.error}',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.error),
              ),
            ),
          );
        }

        final allOwners = snapshot.data ?? [];
        final owners = pendingOnly
            ? allOwners
                .where((o) => o.status == AccountStatus.pending)
                .toList()
            : allOwners;

        if (owners.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    pendingOnly
                        ? Icons.check_circle_outline
                        : Icons.business_outlined,
                    size: 56,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    pendingOnly
                        ? 'No pending owner requests'
                        : 'No PG owners registered yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pendingOnly
                        ? 'New owner sign-ups will appear here for approval.'
                        : 'Owners who sign up will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: owners.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final owner = owners[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            owner.name.isEmpty ? 'Unnamed Owner' : owner.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        _StatusBadge(status: owner.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      owner.email,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    if (owner.phone.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Phone: ${owner.phone}',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (owner.status != AccountStatus.approved)
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => adminService.setOwnerStatus(
                                ownerUid: owner.uid,
                                status: AccountStatus.approved,
                              ),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Approve'),
                            ),
                          ),
                        if (owner.status != AccountStatus.approved &&
                            owner.status != AccountStatus.blocked)
                          const SizedBox(width: 10),
                        if (owner.status != AccountStatus.blocked)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => adminService.setOwnerStatus(
                                ownerUid: owner.uid,
                                status: AccountStatus.blocked,
                              ),
                              icon: const Icon(Icons.block, size: 18),
                              label: const Text('Block'),
                            ),
                          ),
                      ],
                    ),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final AccountStatus status;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case AccountStatus.approved:
        color = Colors.greenAccent.shade200;
        break;
      case AccountStatus.blocked:
        color = Colors.redAccent.shade200;
        break;
      case AccountStatus.pending:
        color = Theme.of(context).colorScheme.primary;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _AdminTotalsTab extends StatelessWidget {
  const _AdminTotalsTab({required this.adminService});

  final AdminService adminService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: adminService.watchAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final users = snapshot.data ?? [];
        final owners =
            users.where((u) => u.role == UserRole.owner).toList();
        final pending =
            owners.where((u) => u.status == AccountStatus.pending).length;
        final approved =
            owners.where((u) => u.status == AccountStatus.approved).length;
        final blocked =
            owners.where((u) => u.status == AccountStatus.blocked).length;
        final staffCount =
            users.where((u) => u.role == UserRole.staff).length;
        final tenantCount =
            users.where((u) => u.role == UserRole.tenant).length;

        return GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            _TotalCard(label: 'Total Owners', value: '${owners.length}'),
            _TotalCard(label: 'Pending Requests', value: '$pending'),
            _TotalCard(label: 'Approved Owners', value: '$approved'),
            _TotalCard(label: 'Blocked Owners', value: '$blocked'),
            _TotalCard(label: 'Staff Accounts', value: '$staffCount'),
            _TotalCard(label: 'Tenant Accounts', value: '$tenantCount'),
          ],
        );
      },
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
