import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';

class StaffShell extends StatefulWidget {
  const StaffShell({
    super.key,
    required this.appUser,
  });

  final AppUser appUser;

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final titles = ['Assigned Branches', 'Tenants', 'Rent Entry', 'Complaints'];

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
          _StaffEmptyTab(
            icon: Icons.apartment_outlined,
            title: 'Assigned Branches (${widget.appUser.branchIds.length})',
            subtitle: widget.appUser.branchIds.isEmpty
                ? 'No branches assigned to you yet. Ask your PG Owner to assign a branch.'
                : 'Assigned branch views will appear in Phase 2.',
          ),
          const _StaffEmptyTab(
            icon: Icons.people_outline,
            title: 'Tenants',
            subtitle: 'Tenant management for your assigned branches will appear in Phase 3.',
          ),
          const _StaffEmptyTab(
            icon: Icons.currency_rupee_rounded,
            title: 'Rent Entry',
            subtitle: 'Cash/UPI rent entry for your assigned branches will appear in Phase 4.',
          ),
          const _StaffEmptyTab(
            icon: Icons.report_problem_outlined,
            title: 'Complaints',
            subtitle: 'Branch complaints will appear in Phase 5.',
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.apartment_outlined),
            selectedIcon: Icon(Icons.apartment_rounded),
            label: 'Branches',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Tenants',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_rupee_outlined),
            selectedIcon: Icon(Icons.currency_rupee_rounded),
            label: 'Rent',
          ),
          NavigationDestination(
            icon: Icon(Icons.report_problem_outlined),
            selectedIcon: Icon(Icons.report_problem_rounded),
            label: 'Complaints',
          ),
        ],
      ),
    );
  }
}

class _StaffEmptyTab extends StatelessWidget {
  const _StaffEmptyTab({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
