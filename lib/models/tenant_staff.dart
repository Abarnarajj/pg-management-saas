import 'package:cloud_firestore/cloud_firestore.dart';

enum TenantStatus { active, notice, vacated }

class Tenant {
  const Tenant({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.emergencyContact,
    required this.joiningDate,
    required this.depositAmount,
    required this.depositStatus,
    required this.status,
    this.currentRoomId,
    this.currentRoomNumber,
    this.currentBedId,
    this.currentBedLabel,
    this.monthlyRent = 0,
    this.vacatedDate,
    this.settlementNotes,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String emergencyContact;
  final DateTime joiningDate;
  final num depositAmount;
  final String depositStatus;
  final TenantStatus status;
  final String? currentRoomId;
  final String? currentRoomNumber;
  final String? currentBedId;
  final String? currentBedLabel;
  final num monthlyRent;
  final DateTime? vacatedDate;
  final String? settlementNotes;

  static TenantStatus parseStatus(String? raw) {
    switch (raw) {
      case 'notice':
        return TenantStatus.notice;
      case 'vacated':
        return TenantStatus.vacated;
      case 'active':
      default:
        return TenantStatus.active;
    }
  }

  factory Tenant.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final joinTs = d['joiningDate'];
    final vacTs = d['vacatedDate'];
    return Tenant(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      phone: (d['phone'] as String?) ?? '',
      email: (d['email'] as String?) ?? '',
      emergencyContact: (d['emergencyContact'] as String?) ?? '',
      joiningDate: joinTs is Timestamp ? joinTs.toDate() : DateTime.now(),
      depositAmount: (d['depositAmount'] as num?) ?? 0,
      depositStatus: (d['depositStatus'] as String?) ?? 'held',
      status: parseStatus(d['status'] as String?),
      currentRoomId: d['currentRoomId'] as String?,
      currentRoomNumber: d['currentRoomNumber'] as String?,
      currentBedId: d['currentBedId'] as String?,
      currentBedLabel: d['currentBedLabel'] as String?,
      monthlyRent: (d['monthlyRent'] as num?) ?? 0,
      vacatedDate: vacTs is Timestamp ? vacTs.toDate() : null,
      settlementNotes: d['settlementNotes'] as String?,
    );
  }
}

class BedHistoryItem {
  const BedHistoryItem({
    required this.id,
    required this.bedId,
    required this.roomNumber,
    required this.bedLabel,
    required this.action,
    required this.startDate,
    this.endDate,
  });

  final String id;
  final String bedId;
  final String roomNumber;
  final String bedLabel;
  final String action;
  final DateTime startDate;
  final DateTime? endDate;

  factory BedHistoryItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? <String, dynamic>{};
    final sTs = d['startDate'];
    final eTs = d['endDate'];
    return BedHistoryItem(
      id: doc.id,
      bedId: (d['bedId'] as String?) ?? '',
      roomNumber: (d['roomNumber'] as String?) ?? '',
      bedLabel: (d['bedLabel'] as String?) ?? '',
      action: (d['action'] as String?) ?? 'assigned',
      startDate: sTs is Timestamp ? sTs.toDate() : DateTime.now(),
      endDate: eTs is Timestamp ? eTs.toDate() : null,
    );
  }
}

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.branchIds,
    required this.status,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final List<String> branchIds;
  final String status;

  factory StaffMember.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? <String, dynamic>{};
    final raw = d['branchIds'];
    return StaffMember(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      email: (d['email'] as String?) ?? '',
      phone: (d['phone'] as String?) ?? '',
      branchIds: raw is List ? raw.whereType<String>().toList() : const [],
      status: (d['status'] as String?) ?? 'invited',
    );
  }
}
