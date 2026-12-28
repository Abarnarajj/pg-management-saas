import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/branch.dart';
import '../../utils/formatters.dart';
import '../branches/branches_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.ownerId,
    required this.ownerName,
    required this.branches,
    required this.selectedBranch,
    required this.onSelectBranch,
    required this.isLoadingBranches,
    this.branchesError,
  });

  final String ownerId;
  final String ownerName;
  final List<Branch> branches;
  final Branch? selectedBranch;
  final ValueChanged<Branch?> onSelectBranch;
  final bool isLoadingBranches;
  final String? branchesError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Welcome, ${ownerName.isEmpty ? 'Owner' : ownerName}',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (isLoadingBranches)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (branchesError != null)
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Error loading branches: $branchesError',
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          )
        else if (branches.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'No PG Branch Selected',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Create your first PG branch to manage rooms, beds, tenants, and rent.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BranchesScreen(ownerId: ownerId),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_business_outlined),
                    label: const Text('Add Your First Branch'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.apartment_rounded, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: selectedBranch?.id,
                        items: branches
                            .map(
                              (b) => DropdownMenuItem<String>(
                                value: b.id,
                                child: Text(
                                  b.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          if (id == null) return;
                          final found = branches.firstWhere((b) => b.id == id);
                          onSelectBranch(found);
                        },
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Manage Branches',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BranchesScreen(ownerId: ownerId),
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (selectedBranch != null)
            _BranchKpiGrid(
              ownerId: ownerId,
              branchId: selectedBranch!.id,
            ),
        ],
      ],
    );
  }
}

class _BranchKpiGrid extends StatelessWidget {
  const _BranchKpiGrid({
    required this.ownerId,
    required this.branchId,
  });

  final String ownerId;
  final String branchId;

  @override
  Widget build(BuildContext context) {
    final branchRef = FirebaseFirestore.instance
        .collection('owners')
        .doc(ownerId)
        .collection('branches')
        .doc(branchId);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: branchRef.collection('beds').snapshots(),
      builder: (context, bedSnap) {
        final beds = bedSnap.data?.docs ?? [];
        final totalBeds = beds.length;
        final occupiedBeds = beds
            .where((d) {
              final status = d.data()['status'];
              return status == 'occupied' || status == 'notice';
            })
            .length;
        final vacantBeds = totalBeds - occupiedBeds;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: branchRef.collection('rentInvoices').snapshots(),
          builder: (context, invSnap) {
            final invoices = invSnap.data?.docs ?? [];
            num rentCollected = 0;
            num rentDue = 0;
            for (final doc in invoices) {
              final data = doc.data();
              rentCollected += (data['amountPaid'] as num?) ?? 0;
              rentDue += (data['balance'] as num?) ?? 0;
            }

            return Column(
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: [
                    _KpiTile(
                      label: 'Total Beds',
                      value: '$totalBeds',
                      icon: Icons.bed_rounded,
                      color: Colors.indigo,
                    ),
                    _KpiTile(
                      label: 'Occupied',
                      value: '$occupiedBeds',
                      icon: Icons.people_alt_rounded,
                      color: Colors.teal,
                    ),
                    _KpiTile(
                      label: 'Vacant',
                      value: '$vacantBeds',
                      icon: Icons.meeting_room_outlined,
                      color: Colors.amber.shade800,
                    ),
                    _KpiTile(
                      label: 'Rent Collected',
                      value: formatRupees(rentCollected),
                      icon: Icons.check_circle_outline,
                      color: Colors.green.shade700,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.shade50,
                      child: Icon(
                        Icons.currency_rupee_rounded,
                        color: Colors.red.shade700,
                      ),
                    ),
                    title: const Text(
                      'Rent Due',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Text(
                      formatRupees(rentDue),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Icon(icon, size: 20, color: color),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
