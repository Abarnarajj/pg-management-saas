import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/branch.dart';
import '../../services/auth_service.dart';
import '../../services/branch_service.dart';
import '../branches/branches_screen.dart';
import '../home/home_screen.dart';

class OwnerShell extends StatefulWidget {
  const OwnerShell({
    super.key,
    required this.appUser,
  });

  final AppUser appUser;

  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> {
  final BranchService _branchService = BranchService();
  int _tabIndex = 0;
  String? _selectedBranchId;

  @override
  Widget build(BuildContext context) {
    final ownerId = widget.appUser.uid;
    final ownerName =
        widget.appUser.name.isEmpty ? widget.appUser.email : widget.appUser.name;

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
              const _EmptyModuleView(
                icon: Icons.meeting_room_outlined,
                title: 'Rooms & Bed Grid',
                subtitle: 'Phase 2 will add floors, rooms, and visual bed grid here.',
              ),
              const _EmptyModuleView(
                icon: Icons.people_outline,
                title: 'Tenants',
                subtitle: 'Phase 3 will add tenants, bed assignment, shifting & vacate.',
              ),
              const _EmptyModuleView(
                icon: Icons.currency_rupee_rounded,
                title: 'Rent & Payments',
                subtitle: 'Phase 4 will add monthly dues, Cash/UPI payments & WhatsApp reminders.',
              ),
              _OwnerMoreTab(appUser: widget.appUser),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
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

class _EmptyModuleView extends StatelessWidget {
  const _EmptyModuleView({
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

class _OwnerMoreTab extends StatelessWidget {
  const _OwnerMoreTab({required this.appUser});

  final AppUser appUser;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.primary,
              foregroundColor: Colors.black,
              child: const Icon(Icons.person_outline),
            ),
            title: Text(
              appUser.name.isEmpty ? 'PG Owner' : appUser.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${appUser.email} • Role: Owner'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.apartment_outlined),
                title: const Text('Branches'),
                subtitle: const Text('Add, edit, or archive PG branches'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BranchesScreen(ownerId: appUser.uid),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.logout, color: scheme.error),
                title: Text(
                  'Sign Out',
                  style: TextStyle(color: scheme.error),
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
