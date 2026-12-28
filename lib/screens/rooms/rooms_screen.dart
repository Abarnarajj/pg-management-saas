import 'package:flutter/material.dart';
import '../../models/room_bed.dart';
import '../../services/room_service.dart';
import '../../utils/formatters.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({
    super.key,
    required this.ownerId,
    required this.branchId,
    this.readOnly = false,
  });

  final String ownerId;
  final String branchId;
  final bool readOnly;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  final RoomService _roomService = RoomService();
  String? _selectedFloorId;

  Future<void> _openAddFloorDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final numCtrl = TextEditingController(text: '1');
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
                  'Add Floor',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Floor Name',
                    hintText: 'e.g. Ground Floor / 1st Floor',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter floor name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: numCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Floor Number'),
                  validator: (v) =>
                      int.tryParse(v ?? '') == null ? 'Enter a number' : null,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() => saving = true);
                          await _roomService.addFloor(
                            ownerId: widget.ownerId,
                            branchId: widget.branchId,
                            name: nameCtrl.text,
                            floorNumber: int.parse(numCtrl.text.trim()),
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                  child: Text(saving ? 'Saving...' : 'Save Floor'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAddRoomDialog(List<Floor> floors) async {
    if (floors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a floor first.')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final roomNumCtrl = TextEditingController();
    final sharingCtrl = TextEditingController(text: '2');
    final rentCtrl = TextEditingController(text: '8500');
    Floor selectedFloor = floors.firstWhere(
      (f) => f.id == _selectedFloorId,
      orElse: () => floors.first,
    );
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
                  'Add Room & Beds',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: selectedFloor.id,
                  decoration: const InputDecoration(labelText: 'Floor'),
                  items: floors
                      .map((f) => DropdownMenuItem(
                            value: f.id,
                            child: Text(f.name),
                          ))
                      .toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    setModalState(() {
                      selectedFloor = floors.firstWhere((f) => f.id == id);
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: roomNumCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Room Number',
                    hintText: 'e.g. 101',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter room number'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: sharingCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Sharing (Beds)',
                        ),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 1 || n > 12) {
                            return '1 to 12 beds';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: rentCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Rent / Bed (₹)',
                        ),
                        validator: (v) {
                          final n = num.tryParse(v ?? '');
                          if (n == null || n <= 0) return 'Enter rent';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setModalState(() => saving = true);
                          await _roomService.addRoomWithBeds(
                            ownerId: widget.ownerId,
                            branchId: widget.branchId,
                            floor: selectedFloor,
                            roomNumber: roomNumCtrl.text,
                            sharingType: int.parse(sharingCtrl.text.trim()),
                            defaultRent: num.parse(rentCtrl.text.trim()),
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                  child: Text(saving ? 'Creating...' : 'Create Room & Beds'),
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

    return StreamBuilder<List<Floor>>(
      stream: _roomService.watchFloors(widget.ownerId, widget.branchId),
      builder: (context, floorSnap) {
        final floors = floorSnap.data ?? [];

        return StreamBuilder<List<PgRoom>>(
          stream: _roomService.watchRooms(widget.ownerId, widget.branchId),
          builder: (context, roomSnap) {
            final allRooms = roomSnap.data ?? [];
            final rooms = _selectedFloorId == null
                ? allRooms
                : allRooms.where((r) => r.floorId == _selectedFloorId).toList();

            return StreamBuilder<List<Bed>>(
              stream: _roomService.watchBeds(widget.ownerId, widget.branchId),
              builder: (context, bedSnap) {
                if (floorSnap.connectionState == ConnectionState.waiting ||
                    roomSnap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allBeds = bedSnap.data ?? [];

                return Scaffold(
                  floatingActionButton: widget.readOnly
                      ? null
                      : FloatingActionButton.extended(
                          onPressed: () => _openAddRoomDialog(floors),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Room'),
                        ),
                  body: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    children: [
                      // Legend + Floor Controls
                      Row(
                        children: [
                          const _LegendDot(
                            color: Color(0xFF4CAF50),
                            label: 'Vacant',
                          ),
                          const SizedBox(width: 12),
                          const _LegendDot(
                            color: Color(0xFFEF5350),
                            label: 'Occupied',
                          ),
                          const SizedBox(width: 12),
                          const _LegendDot(
                            color: Color(0xFFFFA726),
                            label: 'Notice',
                          ),
                          const Spacer(),
                          if (!widget.readOnly)
                            TextButton.icon(
                              onPressed: _openAddFloorDialog,
                              icon: const Icon(Icons.layers_outlined, size: 18),
                              label: const Text('Add Floor'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (floors.isNotEmpty)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text('All Floors'),
                                selected: _selectedFloorId == null,
                                onSelected: (_) =>
                                    setState(() => _selectedFloorId = null),
                              ),
                              const SizedBox(width: 8),
                              ...floors.map(
                                (f) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(f.name),
                                    selected: _selectedFloorId == f.id,
                                    onSelected: (_) =>
                                        setState(() => _selectedFloorId = f.id),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 14),
                      if (rooms.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.meeting_room_outlined,
                                  size: 48,
                                  color: scheme.primary,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  floors.isEmpty
                                      ? 'No floors or rooms yet'
                                      : 'No rooms on this floor',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  floors.isEmpty
                                      ? 'Tap "Add Floor" first, then "Add Room" to generate beds.'
                                      : 'Tap "Add Room" below to add rooms and beds.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...rooms.map((room) {
                          final roomBeds = allBeds
                              .where((b) => b.roomId == room.id)
                              .toList();
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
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
                                        'Room ${room.roomNumber} • ${room.floorName}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${room.sharingType}-Sharing • ${formatRupees(room.defaultRent)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: roomBeds
                                        .map((bed) => _BedTile(bed: bed))
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _BedTile extends StatelessWidget {
  const _BedTile({required this.bed});

  final Bed bed;

  Color get _statusColor {
    switch (bed.status) {
      case BedStatus.vacant:
        return const Color(0xFF4CAF50);
      case BedStatus.occupied:
        return const Color(0xFFEF5350);
      case BedStatus.notice:
        return const Color(0xFFFFA726);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Room ${bed.roomNumber} • ${bed.bedLabel}'),
            content: Text(
              'Status: ${bed.status.name.toUpperCase()}\n'
              'Rent: ${formatRupees(bed.monthlyRent)}/month\n'
              'Tenant: ${bed.activeTenantName ?? 'Vacant'}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF242428),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bed_rounded, size: 16, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    bed.bedLabel,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              bed.activeTenantName ?? 'Vacant',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
