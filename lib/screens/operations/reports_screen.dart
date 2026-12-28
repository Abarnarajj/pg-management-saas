import 'package:flutter/material.dart';
import '../../models/finance_ops.dart';
import '../../models/room_bed.dart';
import '../../services/operations_service.dart';
import '../../services/rent_service.dart';
import '../../services/room_service.dart';
import '../../utils/formatters.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.ownerId,
    required this.branchId,
    required this.branchName,
  });

  final String ownerId;
  final String branchId;
  final String branchName;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _rentService = RentService();
  final _opsService = OpsService();
  final _roomService = RoomService();
  String _selectedMonth = currentYearMonth();

  List<String> get _monthOptions {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final dt = DateTime(now.year, now.month - i, 1);
      return currentYearMonth(dt);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Reports • ${widget.branchName}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedMonth,
            decoration: const InputDecoration(labelText: 'Month'),
            items: _monthOptions
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedMonth = v);
            },
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<PaymentRecord>>(
            stream: _rentService.watchPayments(widget.ownerId, widget.branchId),
            builder: (context, paySnap) {
              final monthlyIncome = (paySnap.data ?? [])
                  .where((p) => p.month == _selectedMonth)
                  .fold<num>(0, (sum, p) => sum + p.amount);

              return StreamBuilder<List<ExpenseItem>>(
                stream: _opsService.watchExpenses(
                  widget.ownerId,
                  widget.branchId,
                ),
                builder: (context, expSnap) {
                  final monthlyExpense = (expSnap.data ?? [])
                      .where((e) => currentYearMonth(e.date) == _selectedMonth)
                      .fold<num>(0, (sum, e) => sum + e.amount);

                  return StreamBuilder<List<Bed>>(
                    stream: _roomService.watchBeds(
                      widget.ownerId,
                      widget.branchId,
                    ),
                    builder: (context, bedSnap) {
                      final beds = bedSnap.data ?? [];
                      final occupied = beds
                          .where((b) => b.status != BedStatus.vacant)
                          .length;
                      final occPct = beds.isEmpty
                          ? 0
                          : ((occupied / beds.length) * 100).round();
                      final net = monthlyIncome - monthlyExpense;

                      return Column(
                        children: [
                          _ReportTile(
                            label: 'Monthly Income ($_selectedMonth)',
                            value: formatRupees(monthlyIncome),
                            color: Colors.greenAccent.shade200,
                          ),
                          const SizedBox(height: 10),
                          _ReportTile(
                            label: 'Monthly Expenses ($_selectedMonth)',
                            value: formatRupees(monthlyExpense),
                            color: Colors.redAccent.shade200,
                          ),
                          const SizedBox(height: 10),
                          _ReportTile(
                            label: 'Net Profit',
                            value: formatRupees(net),
                            color: scheme.primary,
                          ),
                          const SizedBox(height: 10),
                          _ReportTile(
                            label: 'Occupancy ($occupied / ${beds.length} beds)',
                            value: '$occPct%',
                            color: scheme.primary,
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
