import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/finance_ops.dart';
import '../../services/rent_service.dart';
import '../../utils/formatters.dart';

class RentScreen extends StatefulWidget {
  const RentScreen({
    super.key,
    required this.ownerId,
    required this.branchId,
  });

  final String ownerId;
  final String branchId;

  @override
  State<RentScreen> createState() => _RentScreenState();
}

class _RentScreenState extends State<RentScreen>
    with SingleTickerProviderStateMixin {
  final RentService _rentService = RentService();
  late final TabController _tabCtrl;
  String _selectedMonth = currentYearMonth();
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<String> get _monthOptions {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final dt = DateTime(now.year, now.month - i, 1);
      return currentYearMonth(dt);
    });
  }

  Future<void> _generateInvoices() async {
    setState(() => _generating = true);
    try {
      final count = await _rentService.generateMonthlyInvoices(
        ownerId: widget.ownerId,
        branchId: widget.branchId,
        month: _selectedMonth,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count == 0
                  ? 'All active tenants already have invoices for $_selectedMonth.'
                  : 'Generated $count invoice(s) for $_selectedMonth.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate invoices: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _recordPaymentDialog(RentInvoice invoice) async {
    final amountCtrl = TextEditingController(text: '${invoice.balance}');
    final noteCtrl = TextEditingController();
    String mode = 'upi';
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Record Payment • ${invoice.tenantName}',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              Text('Balance Due: ${formatRupees(invoice.balance)}'),
              const SizedBox(height: 14),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount Paid (₹)',
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'upi', label: Text('UPI')),
                  ButtonSegment(value: 'cash', label: Text('Cash')),
                ],
                selected: {mode},
                onSelectionChanged: (s) => setModalState(() => mode = s.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reference / Note (optional)',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        final amt = num.tryParse(amountCtrl.text.trim()) ?? 0;
                        if (amt <= 0) return;
                        setModalState(() => saving = true);
                        try {
                          await _rentService.recordPayment(
                            ownerId: widget.ownerId,
                            branchId: widget.branchId,
                            invoice: invoice,
                            amount: amt,
                            mode: mode,
                            referenceNote: noteCtrl.text,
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
                child: Text(saving ? 'Recording...' : 'Save Payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendWhatsAppReminder(RentInvoice invoice) async {
    final digits = invoice.tenantPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tenant phone number not available.')),
      );
      return;
    }
    final phone = digits.length == 10 ? '91$digits' : digits;
    final msg = Uri.encodeComponent(
      'Hi ${invoice.tenantName}, your PG rent for ${invoice.month} '
      '(Room ${invoice.roomNumber}) has a balance due of '
      '${formatRupees(invoice.balance)}. Please pay at your earliest convenience.',
    );
    final uri = Uri.parse('https://wa.me/$phone?text=$msg');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(text: 'Monthly Dues'),
            Tab(text: 'Payment History'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedMonth,
                            decoration: const InputDecoration(
                              labelText: 'Month',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            items: _monthOptions
                                .map((m) => DropdownMenuItem(
                                      value: m,
                                      child: Text(m),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedMonth = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _generating ? null : _generateInvoices,
                            icon: const Icon(Icons.receipt_long, size: 18),
                            label: Text(_generating ? 'Wait...' : 'Generate'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<List<RentInvoice>>(
                      stream: _rentService.watchInvoices(
                        widget.ownerId,
                        widget.branchId,
                        month: _selectedMonth,
                      ),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final invoices = snap.data ?? [];
                        if (invoices.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'No invoices for $_selectedMonth yet.\nTap "Generate" to create monthly rent dues for active tenants.',
                                textAlign: TextAlign.center,
                                style:
                                    TextStyle(color: scheme.onSurfaceVariant),
                              ),
                            ),
                          );
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: invoices.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final inv = invoices[i];
                            final isPaid = inv.status == 'paid';
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          inv.tenantName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Chip(
                                          label: Text(
                                            inv.status.toUpperCase(),
                                            style:
                                                const TextStyle(fontSize: 11),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Room ${inv.roomNumber} • Due: ${formatRupees(inv.amountDue)} • Paid: ${formatRupees(inv.amountPaid)}',
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Balance: ${formatRupees(inv.balance)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isPaid
                                            ? Colors.greenAccent.shade200
                                            : scheme.primary,
                                      ),
                                    ),
                                    if (!isPaid) ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: () =>
                                                  _recordPaymentDialog(inv),
                                              child: const Text('Record Pay'),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton.outlined(
                                            tooltip: 'WhatsApp Reminder',
                                            onPressed: () =>
                                                _sendWhatsAppReminder(inv),
                                            icon: const Icon(Icons.chat_outlined),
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
                  ),
                ],
              ),
              StreamBuilder<List<PaymentRecord>>(
                stream: _rentService.watchPayments(
                  widget.ownerId,
                  widget.branchId,
                ),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final payments = snap.data ?? [];
                  if (payments.isEmpty) {
                    return Center(
                      child: Text(
                        'No payments recorded yet.',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: payments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final p = payments[i];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.primary,
                            foregroundColor: Colors.black,
                            child: Text(p.mode.toUpperCase()),
                          ),
                          title: Text(
                            '${p.tenantName} • ${formatRupees(p.amount)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${p.month} • ${formatDate(p.paidAt)}'
                            '${p.referenceNote.isNotEmpty ? '\n${p.referenceNote}' : ''}',
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
