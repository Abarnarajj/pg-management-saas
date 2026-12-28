import 'package:flutter/material.dart';
import '../../models/finance_ops.dart';
import '../../services/operations_service.dart';
import '../../utils/formatters.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({
    super.key,
    required this.ownerId,
    required this.branchId,
    required this.branchName,
    this.tenantId,
    this.tenantName,
    this.roomNumber,
    this.canResolve = true,
  });

  final String ownerId;
  final String branchId;
  final String branchName;
  final String? tenantId;
  final String? tenantName;
  final String? roomNumber;
  final bool canResolve;

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final _ops = OpsService();

  Future<void> _openRaiseComplaint() async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final roomCtrl = TextEditingController(text: widget.roomNumber ?? '');
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                  'Raise Complaint',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Issue Title'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(labelText: 'Room Number'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter description'
                      : null,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() => saving = true);
                          await _ops.addComplaint(
                            ownerId: widget.ownerId,
                            branchId: widget.branchId,
                            tenantId: widget.tenantId ?? widget.ownerId,
                            tenantName: widget.tenantName ?? 'Staff/Owner',
                            roomNumber: roomCtrl.text.trim(),
                            title: titleCtrl.text,
                            description: descCtrl.text,
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                  child: Text(saving ? 'Submitting...' : 'Submit Complaint'),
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
    return Scaffold(
      appBar: AppBar(title: Text('Complaints • ${widget.branchName}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openRaiseComplaint,
        icon: const Icon(Icons.add),
        label: const Text('New Complaint'),
      ),
      body: StreamBuilder<List<ComplaintItem>>(
        stream: _ops.watchComplaints(
          widget.ownerId,
          widget.branchId,
          tenantId: widget.tenantId,
        ),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return Center(
              child: Text(
                'No complaints yet.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final c = items[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              c.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Chip(label: Text(c.status.toUpperCase())),
                        ],
                      ),
                      Text(
                        '${c.tenantName} • Room ${c.roomNumber} • ${formatDate(c.createdAt)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(c.description),
                      if (widget.canResolve && c.status != 'resolved') ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (c.status == 'open')
                              OutlinedButton(
                                onPressed: () => _ops.updateComplaintStatus(
                                  ownerId: widget.ownerId,
                                  branchId: widget.branchId,
                                  complaintId: c.id,
                                  status: 'in_progress',
                                ),
                                child: const Text('In Progress'),
                              ),
                            if (c.status == 'open') const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () => _ops.updateComplaintStatus(
                                ownerId: widget.ownerId,
                                branchId: widget.branchId,
                                complaintId: c.id,
                                status: 'resolved',
                              ),
                              child: const Text('Mark Resolved'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
