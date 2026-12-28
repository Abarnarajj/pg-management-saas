import 'package:flutter/material.dart';
import '../../models/finance_ops.dart';
import '../../services/operations_service.dart';
import '../../utils/formatters.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({
    super.key,
    required this.ownerId,
    required this.branchId,
    required this.branchName,
    this.canEdit = false,
  });

  final String ownerId;
  final String branchId;
  final String branchName;
  final bool canEdit;

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  final _ops = OpsService();

  Future<void> _openAddNotice() async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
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
                  'Post Notice',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Notice Title'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Message'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter message' : null,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() => saving = true);
                          await _ops.addNotice(
                            ownerId: widget.ownerId,
                            branchId: widget.branchId,
                            title: titleCtrl.text,
                            message: msgCtrl.text,
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                  child: Text(saving ? 'Posting...' : 'Post Notice'),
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
      appBar: AppBar(title: Text('Notices • ${widget.branchName}')),
      floatingActionButton: widget.canEdit
          ? FloatingActionButton.extended(
              onPressed: _openAddNotice,
              icon: const Icon(Icons.campaign_outlined),
              label: const Text('Post Notice'),
            )
          : null,
      body: StreamBuilder<List<PgNotice>>(
        stream: _ops.watchNotices(widget.ownerId, widget.branchId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final notices = snap.data ?? [];
          if (notices.isEmpty) {
            return Center(
              child: Text(
                'No notices posted yet.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: notices.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final n = notices[i];
              return Card(
                child: ListTile(
                  title: Text(
                    n.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${n.message}\n${formatDate(n.createdAt)}'),
                  isThreeLine: true,
                  trailing: widget.canEdit
                      ? IconButton(
                          icon: Icon(Icons.delete_outline, color: scheme.error),
                          onPressed: () => _ops.deleteNotice(
                            ownerId: widget.ownerId,
                            branchId: widget.branchId,
                            noticeId: n.id,
                          ),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
