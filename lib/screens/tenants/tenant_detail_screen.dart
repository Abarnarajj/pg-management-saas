import 'package:flutter/material.dart';
import '../../models/room_bed.dart';
import '../../models/tenant_staff.dart';
import '../../services/room_service.dart';
import '../../services/tenant_staff_service.dart';
import '../../utils/formatters.dart';

class TenantDetailScreen extends StatelessWidget {
  const TenantDetailScreen({
    super.key,
    required this.ownerId,
    required this.branchId,
    required this.tenant,
  });

  final String ownerId;
  final String branchId;
  final Tenant tenant;

  Future<void> _shiftBedDialog(
    BuildContext context,
    Tenant currentTenant,
    TenantStaffService service,
    List<Bed> vacantBeds,
  ) async {
    if (vacantBeds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No vacant beds available to shift.')),
      );
      return;
    }

    Bed chosen = vacantBeds.first;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Shift Bed'),
          content: DropdownButtonFormField<String>(
            initialValue: chosen.id,
            items: vacantBeds
                .map((b) => DropdownMenuItem(
                      value: b.id,
                      child: Text('Room ${b.roomNumber} - ${b.bedLabel}'),
                    ))
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              setDialogState(() {
                chosen = vacantBeds.firstWhere((b) => b.id == id);
              });
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await service.shiftBed(
                  ownerId: ownerId,
                  branchId: branchId,
                  tenant: currentTenant,
                  newBed: chosen,
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Confirm Shift'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _vacateDialog(
    BuildContext context,
    Tenant currentTenant,
    TenantStaffService service,
  ) async {
    final deductionCtrl = TextEditingController(text: '0');
    final notesCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Vacate & Settle Deposit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Deposit Held: ${formatRupees(currentTenant.depositAmount)}'),
            const SizedBox(height: 12),
            TextField(
              controller: deductionCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Deduction Amount (₹)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Settlement Notes',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final deduction =
                  num.tryParse(deductionCtrl.text.trim()) ?? 0;
              final refund = (currentTenant.depositAmount - deduction)
                  .clamp(0, currentTenant.depositAmount);
              await service.vacateTenant(
                ownerId: ownerId,
                branchId: branchId,
                tenant: currentTenant,
                deductionAmount: deduction,
                refundAmount: refund,
                settlementNotes: notesCtrl.text,
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Confirm Vacate'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = TenantStaffService();
    final roomService = RoomService();

    return StreamBuilder<Tenant?>(
      stream: service.watchSingleTenant(ownerId, branchId, tenant.id),
      builder: (context, tSnap) {
        final t = tSnap.data ?? tenant;

        return StreamBuilder<List<Bed>>(
          stream: roomService.watchBeds(ownerId, branchId),
          builder: (context, bSnap) {
            final vacantBeds = (bSnap.data ?? [])
                .where((b) => b.status == BedStatus.vacant)
                .toList();

            return Scaffold(
              appBar: AppBar(title: Text(t.name)),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status: ${t.status.name.toUpperCase()}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Phone: ${t.phone}'),
                          if (t.email.isNotEmpty) Text('Email: ${t.email}'),
                          if (t.emergencyContact.isNotEmpty)
                            Text('Emergency: ${t.emergencyContact}'),
                          Text('Joined: ${formatDate(t.joiningDate)}'),
                          Text(
                            'Room / Bed: Room ${t.currentRoomNumber ?? '-'} • ${t.currentBedLabel ?? '-'}',
                          ),
                          Text('Monthly Rent: ${formatRupees(t.monthlyRent)}'),
                          Text(
                            'Deposit: ${formatRupees(t.depositAmount)} (${t.depositStatus})',
                          ),
                          if (t.vacatedDate != null)
                            Text('Vacated: ${formatDate(t.vacatedDate!)}'),
                          if (t.settlementNotes != null &&
                              t.settlementNotes!.isNotEmpty)
                            Text('Settlement: ${t.settlementNotes}'),
                        ],
                      ),
                    ),
                  ),
                  if (t.status != TenantStatus.vacated) ...[
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () =>
                          _shiftBedDialog(context, t, service, vacantBeds),
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Shift Bed'),
                    ),
                    const SizedBox(height: 10),
                    if (t.status == TenantStatus.active)
                      OutlinedButton.icon(
                        onPressed: () => service.markNoticePeriod(
                          ownerId: ownerId,
                          branchId: branchId,
                          tenant: t,
                        ),
                        icon: const Icon(Icons.notifications_active_outlined),
                        label: const Text('Mark Notice Period'),
                      ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _vacateDialog(context, t, service),
                      icon: const Icon(Icons.exit_to_app),
                      label: const Text('Vacate & Settle Deposit'),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'Bed History',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<BedHistoryItem>>(
                    stream: service.watchBedHistory(ownerId, branchId, t.id),
                    builder: (context, hSnap) {
                      final history = hSnap.data ?? [];
                      if (history.isEmpty) {
                        return const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No bed history recorded.'),
                          ),
                        );
                      }
                      return Column(
                        children: history
                            .map(
                              (h) => Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text(
                                    'Room ${h.roomNumber} • ${h.bedLabel}',
                                  ),
                                  subtitle: Text(
                                    '${h.action.toUpperCase()} on ${formatDate(h.startDate)}',
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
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
