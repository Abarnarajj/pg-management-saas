import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../operations/complaints_screen.dart';
import '../operations/notices_screen.dart';
import '../rent/rent_screen.dart';
import '../tenants/tenants_screen.dart';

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
  String? _selectedBranchId;

  @override
  Widget build(BuildContext context) {
    final ownerId = widget.appUser.ownerId ?? '';
    final branchIds = widget.appUser.branchIds;
    final branchId = _selectedBranchId ?? (branchIds.isNotEmpty ? branchIds.first : null);
    final titles = ['Branches', 'Tenants', 'Rent', 'Complaints'];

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
      body: branchId == null || ownerId.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No branches assigned to your account yet. Ask your PG Owner to assign a branch.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : IndexedStack(
              index: _tabIndex,
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Assigned Branches',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...branchIds.map(
                      (id) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(Icons.apartment_rounded),
                          title: Text('Branch ID: $id'),
                          trailing: id == branchId
                              ? const Chip(label: Text('ACTIVE'))
                              : null,
                          onTap: () => setState(() => _selectedBranchId = id),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NoticesScreen(
                              ownerId: ownerId,
                              branchId: branchId,
                              branchName: 'Branch',
                              canEdit: false,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.campaign_outlined),
                      label: const Text('View Branch Notices'),
                    ),
                  ],
                ),
                TenantsScreen(ownerId: ownerId, branchId: branchId),
                RentScreen(ownerId: ownerId, branchId: branchId),
                ComplaintsScreen(
                  ownerId: ownerId,
                  branchId: branchId,
                  branchName: 'Assigned Branch',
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
