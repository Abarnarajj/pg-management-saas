import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/branch.dart';
import '../../services/auth_service.dart';
import '../../services/branch_service.dart';
import '../branches/branches_screen.dart';
import '../home/home_screen.dart';
import '../operations/complaints_screen.dart';
import '../operations/expenses_screen.dart';
import '../operations/notices_screen.dart';
import '../operations/reports_screen.dart';
import '../rent/rent_screen.dart';
import '../rooms/rooms_screen.dart';
import '../staff/manage_staff_screen.dart';
import '../tenants/tenants_screen.dart';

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
              selectedBranch == null
                  ? _NoBranchPrompt(ownerId: ownerId)
                  : RoomsScreen(
                      ownerId: ownerId,
                      branchId: selectedBranch.id,
                    ),
              selectedBranch == null
                  ? _NoBranchPrompt(ownerId: ownerId)
                  : TenantsScreen(
                      ownerId: ownerId,
                      branchId: selectedBranch.id,
                    ),
              selectedBranch == null
                  ? _NoBranchPrompt(ownerId: ownerId)
                  : RentScreen(
                      ownerId: ownerId,
                      branchId: selectedBranch.id,
                    ),
              _OwnerMoreTab(
                appUser: widget.appUser,
                selectedBranch: selectedBranch,
              ),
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

class _NoBranchPrompt extends StatelessWidget {
  const _NoBranchPrompt({required this.ownerId});

  final String ownerId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment_outlined, size: 56, color: scheme.primary),
            const SizedBox(height: 12),
            const Text(
              'Create a Branch First',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Add your first PG branch to manage rooms, tenants, and rent.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BranchesScreen(ownerId: ownerId),
                  ),
                );
              },
              icon: const Icon(Icons.add_business_outlined),
              label: const Text('Add Branch'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerMoreTab extends StatelessWidget {
  const _OwnerMoreTab({
    required this.appUser,
    required this.selectedBranch,
  });

  final AppUser appUser;
  final Branch? selectedBranch;

  void _requireBranchAndOpen(BuildContext context, Widget Function(Branch) page) {
    if (selectedBranch == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please create/select a branch first.')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page(selectedBranch!)),
    );
  }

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
            subtitle: Text(
              '${appUser.email}\nPhone: ${appUser.phone.isEmpty ? '-' : appUser.phone}',
            ),
            isThreeLine: true,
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
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Staff'),
                subtitle: const Text('Invite staff by email'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _requireBranchAndOpen(
                  context,
                  (b) => ManageStaffScreen(
                    ownerId: appUser.uid,
                    branchId: b.id,
                    branchName: b.name,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.receipt_outlined),
                title: const Text('Expenses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _requireBranchAndOpen(
                  context,
                  (b) => ExpensesScreen(
                    ownerId: appUser.uid,
                    branchId: b.id,
                    branchName: b.name,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.report_problem_outlined),
                title: const Text('Complaints'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _requireBranchAndOpen(
                  context,
                  (b) => ComplaintsScreen(
                    ownerId: appUser.uid,
                    branchId: b.id,
                    branchName: b.name,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.campaign_outlined),
                title: const Text('Notices'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _requireBranchAndOpen(
                  context,
                  (b) => NoticesScreen(
                    ownerId: appUser.uid,
                    branchId: b.id,
                    branchName: b.name,
                    canEdit: true,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.bar_chart_outlined),
                title: const Text('Reports'),
                subtitle: const Text('Monthly income, expenses & occupancy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _requireBranchAndOpen(
                  context,
                  (b) => ReportsScreen(
                    ownerId: appUser.uid,
                    branchId: b.id,
                    branchName: b.name,
                  ),
                ),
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
