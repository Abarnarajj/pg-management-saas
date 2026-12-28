import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';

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
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final titles = ['My Room', 'Rent Dues', 'Payment History', 'Notices & Help'];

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
        children: const [
          _TenantEmptyTab(
            icon: Icons.bed_outlined,
            title: 'My Room & Bed',
            subtitle: 'Your assigned room and bed details will appear here once linked by your PG Owner.',
          ),
          _TenantEmptyTab(
            icon: Icons.currency_rupee_rounded,
            title: 'My Rent Dues',
            subtitle: 'Your monthly rent dues will appear here in Phase 4.',
          ),
          _TenantEmptyTab(
            icon: Icons.receipt_long_outlined,
            title: 'Payment History',
            subtitle: 'Your recorded rent payments will appear here in Phase 4.',
          ),
          _TenantEmptyTab(
            icon: Icons.campaign_outlined,
            title: 'Complaints & Notices',
            subtitle: 'PG notices and your complaints will appear here in Phase 5.',
          ),
        ],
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

class _TenantEmptyTab extends StatelessWidget {
  const _TenantEmptyTab({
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
