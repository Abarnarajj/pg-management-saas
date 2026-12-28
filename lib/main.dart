import 'package:flutter/material.dart';

void main() {
  runApp(const PgDashboardApp());
}

class PgDashboardApp extends StatelessWidget {
  const PgDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PG Management Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E40AF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),
      home: const PgDashboardScreen(),
    );
  }
}

class RentDueItem {
  RentDueItem({
    required this.tenantName,
    required this.roomNumber,
    required this.amount,
    required this.dueDate,
    required this.isOverdue,
    this.isPaid = false,
  });

  final String tenantName;
  final String roomNumber;
  final int amount;
  final String dueDate;
  final bool isOverdue;
  bool isPaid;
}

class RoomSummary {
  const RoomSummary({
    required this.roomNumber,
    required this.totalBeds,
    required this.occupiedBeds,
  });

  final String roomNumber;
  final int totalBeds;
  final int occupiedBeds;

  int get vacantBeds => totalBeds - occupiedBeds;
}

class PgDashboardScreen extends StatefulWidget {
  const PgDashboardScreen({super.key});

  @override
  State<PgDashboardScreen> createState() => _PgDashboardScreenState();
}

class _PgDashboardScreenState extends State<PgDashboardScreen> {
  static const List<RoomSummary> _rooms = [
    RoomSummary(roomNumber: '101', totalBeds: 4, occupiedBeds: 4),
    RoomSummary(roomNumber: '102', totalBeds: 4, occupiedBeds: 3),
    RoomSummary(roomNumber: '103', totalBeds: 3, occupiedBeds: 3),
    RoomSummary(roomNumber: '104', totalBeds: 3, occupiedBeds: 2),
    RoomSummary(roomNumber: '201', totalBeds: 4, occupiedBeds: 4),
    RoomSummary(roomNumber: '202', totalBeds: 4, occupiedBeds: 3),
    RoomSummary(roomNumber: '203', totalBeds: 3, occupiedBeds: 2),
    RoomSummary(roomNumber: '204', totalBeds: 3, occupiedBeds: 2),
    RoomSummary(roomNumber: '301', totalBeds: 4, occupiedBeds: 4),
    RoomSummary(roomNumber: '302', totalBeds: 4, occupiedBeds: 4),
    RoomSummary(roomNumber: '303', totalBeds: 6, occupiedBeds: 5),
    RoomSummary(roomNumber: '304', totalBeds: 6, occupiedBeds: 5),
  ];

  final List<RentDueItem> _rentDueList = [
    RentDueItem(
      tenantName: 'Rahul Sharma',
      roomNumber: 'Room 102',
      amount: 8500,
      dueDate: 'Due 3 days ago',
      isOverdue: true,
    ),
    RentDueItem(
      tenantName: 'Karthik Nair',
      roomNumber: 'Room 201',
      amount: 9000,
      dueDate: 'Due 1 day ago',
      isOverdue: true,
    ),
    RentDueItem(
      tenantName: 'Sneha Reddy',
      roomNumber: 'Room 301',
      amount: 8500,
      dueDate: 'Due today',
      isOverdue: false,
    ),
    RentDueItem(
      tenantName: 'Amit Verma',
      roomNumber: 'Room 204',
      amount: 8000,
      dueDate: 'Due in 2 days',
      isOverdue: false,
    ),
    RentDueItem(
      tenantName: 'Priya Menon',
      roomNumber: 'Room 303',
      amount: 8500,
      dueDate: 'Due in 3 days',
      isOverdue: false,
    ),
  ];

  int get _totalBeds => _rooms.fold(0, (sum, r) => sum + r.totalBeds);
  int get _occupiedBeds => _rooms.fold(0, (sum, r) => sum + r.occupiedBeds);
  int get _vacantBeds => _totalBeds - _occupiedBeds;

  int get _totalRentDue => _rentDueList
      .where((item) => !item.isPaid)
      .fold(0, (sum, item) => sum + item.amount);

  int get _pendingTenantsCount =>
      _rentDueList.where((item) => !item.isPaid).length;

  String _formatRupees(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return '₹$s';
    final lastThree = s.substring(s.length - 3);
    var remaining = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (remaining.length > 2) {
      parts.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      parts.insert(0, remaining);
    }
    return '₹${parts.join(',')},$lastThree';
  }

  void _togglePaid(RentDueItem item) {
    setState(() {
      item.isPaid = !item.isPaid;
    });
  }

  @override
  Widget build(BuildContext context) {
    final occupancyRate =
        _totalBeds == 0 ? 0.0 : (_occupiedBeds / _totalBeds).clamp(0.0, 1.0);
    final occupancyPercent = (occupancyRate * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sunrise PG Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            Text(
              'Sample Data • Monthly Overview',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _OccupancyBanner(
              occupancyPercent: occupancyPercent,
              occupancyRate: occupancyRate,
              occupiedBeds: _occupiedBeds,
              totalBeds: _totalBeds,
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _KpiCard(
                  title: 'Total Beds',
                  value: '$_totalBeds',
                  subtitle: '${_rooms.length} rooms',
                  icon: Icons.bed_rounded,
                  accentColor: const Color(0xFF1E40AF),
                  backgroundColor: const Color(0xFFDBEAFE),
                ),
                _KpiCard(
                  title: 'Occupied',
                  value: '$_occupiedBeds',
                  subtitle: '$occupancyPercent% filled',
                  icon: Icons.people_alt_rounded,
                  accentColor: const Color(0xFF0F766E),
                  backgroundColor: const Color(0xFFCCFBF1),
                ),
                _KpiCard(
                  title: 'Vacant',
                  value: '$_vacantBeds',
                  subtitle: 'Ready to move in',
                  icon: Icons.meeting_room_outlined,
                  accentColor: const Color(0xFFD97706),
                  backgroundColor: const Color(0xFFFEF3C7),
                ),
                _KpiCard(
                  title: 'Rent Due',
                  value: _formatRupees(_totalRentDue),
                  subtitle: '$_pendingTenantsCount tenants pending',
                  icon: Icons.currency_rupee_rounded,
                  accentColor: const Color(0xFFDC2626),
                  backgroundColor: const Color(0xFFFEE2E2),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rent Due',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '$_pendingTenantsCount pending',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._rentDueList.map(
              (item) => _RentDueCard(
                item: item,
                formattedAmount: _formatRupees(item.amount),
                onTogglePaid: () => _togglePaid(item),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Room Occupancy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _rooms.map((room) => _RoomChip(room: room)).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _OccupancyBanner extends StatelessWidget {
  const _OccupancyBanner({
    required this.occupancyPercent,
    required this.occupancyRate,
    required this.occupiedBeds,
    required this.totalBeds,
  });

  final int occupancyPercent;
  final double occupancyRate;
  final int occupiedBeds;
  final int totalBeds;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Overall Occupancy',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$occupancyPercent%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: occupancyRate,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$occupiedBeds of $totalBeds beds occupied',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.black45),
          ),
        ],
      ),
    );
  }
}

class _RentDueCard extends StatelessWidget {
  const _RentDueCard({
    required this.item,
    required this.formattedAmount,
    required this.onTogglePaid,
  });

  final RentDueItem item;
  final String formattedAmount;
  final VoidCallback onTogglePaid;

  @override
  Widget build(BuildContext context) {
    final badgeColor = item.isPaid
        ? const Color(0xFF15803D)
        : (item.isOverdue ? const Color(0xFFDC2626) : const Color(0xFFD97706));
    final badgeBg = item.isPaid
        ? const Color(0xFFDCFCE7)
        : (item.isOverdue ? const Color(0xFFFEE2E2) : const Color(0xFFFEF3C7));
    final badgeLabel =
        item.isPaid ? 'Paid' : (item.isOverdue ? 'Overdue' : 'Pending');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFEEF2FF),
              foregroundColor: const Color(0xFF1E40AF),
              child: Text(
                item.tenantName.isNotEmpty ? item.tenantName[0] : '?',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.tenantName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.roomNumber} • ${item.dueDate}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formattedAmount,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    decoration:
                        item.isPaid ? TextDecoration.lineThrough : null,
                    color: item.isPaid ? Colors.black45 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: onTogglePaid,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomChip extends StatelessWidget {
  const _RoomChip({required this.room});

  final RoomSummary room;

  @override
  Widget build(BuildContext context) {
    final isFull = room.vacantBeds == 0;
    return Container(
      width: 104,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFull ? const Color(0xFFE5E7EB) : const Color(0xFFF59E0B),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Room ${room.roomNumber}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${room.occupiedBeds}/${room.totalBeds} beds',
            style: TextStyle(
              fontSize: 12,
              color: isFull ? Colors.black54 : const Color(0xFFB45309),
              fontWeight: isFull ? FontWeight.normal : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
