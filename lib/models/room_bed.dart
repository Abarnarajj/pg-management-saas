import 'package:cloud_firestore/cloud_firestore.dart';

class Floor {
  const Floor({
    required this.id,
    required this.name,
    required this.floorNumber,
  });

  final String id;
  final String name;
  final int floorNumber;

  factory Floor.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Floor(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      floorNumber: (d['floorNumber'] as num?)?.toInt() ?? 0,
    );
  }
}

class PgRoom {
  const PgRoom({
    required this.id,
    required this.floorId,
    required this.floorName,
    required this.roomNumber,
    required this.sharingType,
    required this.defaultRent,
  });

  final String id;
  final String floorId;
  final String floorName;
  final String roomNumber;
  final int sharingType;
  final num defaultRent;

  factory PgRoom.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return PgRoom(
      id: doc.id,
      floorId: (d['floorId'] as String?) ?? '',
      floorName: (d['floorName'] as String?) ?? '',
      roomNumber: (d['roomNumber'] as String?) ?? '',
      sharingType: (d['sharingType'] as num?)?.toInt() ?? 1,
      defaultRent: (d['defaultRent'] as num?) ?? 0,
    );
  }
}

enum BedStatus { vacant, occupied, notice }

class Bed {
  const Bed({
    required this.id,
    required this.floorId,
    required this.roomId,
    required this.roomNumber,
    required this.bedLabel,
    required this.monthlyRent,
    required this.status,
    this.activeTenantId,
    this.activeTenantName,
  });

  final String id;
  final String floorId;
  final String roomId;
  final String roomNumber;
  final String bedLabel;
  final num monthlyRent;
  final BedStatus status;
  final String? activeTenantId;
  final String? activeTenantName;

  static BedStatus parseStatus(String? raw) {
    switch (raw) {
      case 'occupied':
        return BedStatus.occupied;
      case 'notice':
        return BedStatus.notice;
      case 'vacant':
      default:
        return BedStatus.vacant;
    }
  }

  factory Bed.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Bed(
      id: doc.id,
      floorId: (d['floorId'] as String?) ?? '',
      roomId: (d['roomId'] as String?) ?? '',
      roomNumber: (d['roomNumber'] as String?) ?? '',
      bedLabel: (d['bedLabel'] as String?) ?? '',
      monthlyRent: (d['monthlyRent'] as num?) ?? 0,
      status: parseStatus(d['status'] as String?),
      activeTenantId: d['activeTenantId'] as String?,
      activeTenantName: d['activeTenantName'] as String?,
    );
  }
}
