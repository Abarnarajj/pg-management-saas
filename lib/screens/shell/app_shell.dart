import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/branch.dart';
import '../../services/auth_service.dart';
import '../../services/branch_service.dart';
import '../branches/branches_screen.dart';
import '../home/home_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.user,
    required this.themeMode,
    required this.onChangeThemeMode,
  });

  final User user;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChangeThemeMode;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final BranchService _branchService = BranchService();
  int _tabIndex = 0;
  String? _selectedBranchId;

  @override
  Widget build(BuildContext context) {
    final ownerId = widget.user.uid;
    final ownerName = widget.user.displayName ?? widget.user.email ?? 'Owner';

    return StreamBuilder<List<Branch>>(
      stream: _branchService.watchBranches(ownerId),
      builder: (context, snapshot) {
        final branches = snapshot.data ?? [];
        Branch? selectedBranch;
        if (branches.isNotEmpty) {
          selectedBranch = branches.firstWhere(
            (b) => b.id == _selectedBranchId,
            orElse: () => branches.first,
          );
        }

        final titles = ['Home', 'Rooms', 'Tenants', 'Rent', 'More'];

        return Scaffold(
          appBar: AppBar(
            title: Text(titles[_tabIndex]),
            actions: [
              IconButton(
                tooltip: widget.themeMode == ThemeMode.dark
                    ? 'Switch to Light Mode'
                    : 'Switch to Dark Mode',
                onPressed: () {
                  widget.onChangeThemeMode(
                    widget.themeMode == ThemeMode.dark
                        ? ThemeMode.light
                        : ThemeMode.dark,
                  );
                },
                icon: Icon(
                  widget.themeMode == ThemeMode.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              HomeScreen(
                ownerId: ownerId,
                ownerName: ownerName,
                branches: branches,
                selectedBranch: selectedBranch,
                isLoadingBranches:
                    snapshot.connectionState == ConnectionState.waiting,
                branchesError: snapshot.hasError ? '${snapshot.error}' : null,
                onSelectBranch: (branch) {
                  setState(() => _selectedBranchId = branch?.id);
                },
              ),
              const _PhasePlaceholder(
                icon: Icons.meeting_room_outlined,
                title: 'Rooms & Beds',
                subtitle: 'Coming in Phase 2: floors, rooms, and visual bed grid.',
              ),
              const _PhasePlaceholder(
                icon: Icons.people_outline,
                title: 'Tenants',
                subtitle:
                    'Coming in Phase 3: tenant profiles, bed assignment, shifting & vacate.',
              ),
              const _PhasePlaceholder(
                icon: Icons.receipt_long_outlined,
                title: 'Rent & Payments',
                subtitle:
                    'Coming in Phase 4: monthly dues, Cash/UPI payments & WhatsApp reminders.',
              ),
              _MoreTab(
                ownerId: ownerId,
                ownerEmail: widget.user.email ?? '',
                themeMode: widget.themeMode,
                onChangeThemeMode: widget.onChangeThemeMode,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (index) => setState(() => _tabIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.meeting_room_outlined),
                selectedIcon: Icon(Icons.meeting_room_rounded),
                label: 'Rooms',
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
                icon: Icon(Icons.menu_outlined),
                selectedIcon: Icon(Icons.menu_rounded),
                label: 'More',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PhasePlaceholder extends StatelessWidget {
  const _PhasePlaceholder({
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

class _MoreTab extends StatelessWidget {
  const _MoreTab({
    required this.ownerId,
    required this.ownerEmail,
    required this.themeMode,
    required this.onChangeThemeMode,
  });

  final String ownerId;
  final String ownerEmail;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChangeThemeMode;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: const Text('Signed in as'),
            subtitle: Text(ownerEmail),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.apartment_outlined),
                title: const Text('Manage Branches'),
                subtitle: const Text('Add, edit, or archive PG branches'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BranchesScreen(ownerId: ownerId),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark Mode'),
                value: themeMode == ThemeMode.dark,
                onChanged: (dark) {
                  onChangeThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () => AuthService().signOut(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
