import 'package:flutter/material.dart';
import '../../models/room_bed.dart';
import '../../models/tenant_staff.dart';
import '../../services/room_service.dart';
import '../../services/tenant_staff_service.dart';
import '../../utils/formatters.dart';
import 'tenant_detail_screen.dart';

class TenantsScreen extends StatefulWidget {
  const TenantsScreen({
    super.key,
    required this.ownerId,
    required this.branchId,
  });

  final String ownerId;
  final String branchId;

  @override
  State<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends State<TenantsScreen> {
  final _service = TenantStaffService();
  final _roomService = RoomService();
  final _searchCtrl = TextEditingController();
  String _filter = 'active'; // 'all' | 'active' | 'notice' | 'vacated'

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openAddTenantDialog(List<Bed> vacantBeds) async {
    if (vacantBeds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No vacant beds available. Add a room/bed first.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final emergencyCtrl = TextEditingController();
    final depositCtrl = TextEditingController(text: '10000');
    Bed selectedBed = vacantBeds.first;
    DateTime joiningDate = DateTime.now();
    bool sendInvite = true;
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Add Tenant & Assign Bed',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Tenant Name'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter phone' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email (for Tenant App login)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emergencyCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Emergency Contact',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedBed.id,
                  decoration: const InputDecoration(labelText: 'Select Vacant Bed'),
                  items: vacantBeds
                      .map((b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(
                              'Room ${b.roomNumber} - ${b.bedLabel} (${formatRupees(b.monthlyRent)})',
                            ),
                          ))
                      .toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    setModalState(() {
                      selectedBed = vacantBeds.firstWhere((b) => b.id == id);
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: depositCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Security Deposit (₹)',
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Joining Date'),
                  subtitle: Text(formatDate(joiningDate)),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: joiningDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setModalState(() => joiningDate = picked);
                    }
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Invite tenant to app by email'),
                  value: sendInvite,
                  onChanged: (v) => setModalState(() => sendInvite = v),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() => saving = true);
                          try {
                            await _service.addTenantAndAssignBed(
                              ownerId: widget.ownerId,
                              branchId: widget.branchId,
                              name: nameCtrl.text,
                              phone: phoneCtrl.text,
                              email: emailCtrl.text,
                              emergencyContact: emergencyCtrl.text,
                              joiningDate: joiningDate,
                              depositAmount:
                                  num.tryParse(depositCtrl.text.trim()) ?? 0,
                              bed: selectedBed,
                              sendAppInvite: sendInvite,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (e) {
                            setModalState(() => saving = false);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        },
                  child: Text(saving ? 'Saving...' : 'Save Tenant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return StreamBuilder<List<Bed>>(
      stream: _roomService.watchBeds(widget.ownerId, widget.branchId),
      builder: (context, bedSnap) {
        final vacantBeds = (bedSnap.data ?? [])
            .where((b) => b.status == BedStatus.vacant)
            .toList();

        return StreamBuilder<List<Tenant>>(
          stream: _service.watchTenants(widget.ownerId, widget.branchId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final query = _searchCtrl.text.trim().toLowerCase();
            final allTenants = snap.data ?? [];
            final filtered = allTenants.where((t) {
              if (_filter != 'all' && t.status.name != _filter) return false;
              if (query.isEmpty) return true;
              return t.name.toLowerCase().contains(query) ||
                  t.phone.toLowerCase().contains(query) ||
                  (t.currentRoomNumber ?? '').toLowerCase().contains(query);
            }).toList();

            return Scaffold(
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => _openAddTenantDialog(vacantBeds),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add Tenant'),
              ),
              body: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Search by name, phone, or room...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: ['active', 'notice', 'vacated', 'all'].map((f) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f.toUpperCase()),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    size: 52,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No tenants found',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Tap "Add Tenant" to onboard a tenant and assign a vacant bed.',
                                    textAlign: TextAlign.center,
                                    style:
                                        TextStyle(color: scheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final t = filtered[index];
                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: scheme.primary,
                                    foregroundColor: Colors.black,
                                    child: Text(
                                      t.name.isNotEmpty
                                          ? t.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    t.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Room ${t.currentRoomNumber ?? '-'} • ${t.currentBedLabel ?? '-'}\n'
                                    '${t.phone} • ${formatRupees(t.monthlyRent)}/mo',
                                  ),
                                  isThreeLine: true,
                                  trailing: Chip(
                                    label: Text(
                                      t.status.name.toUpperCase(),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => TenantDetailScreen(
                                          ownerId: widget.ownerId,
                                          branchId: widget.branchId,
                                          tenant: t,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
