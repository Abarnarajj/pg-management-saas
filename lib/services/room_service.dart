import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_bed.dart';

class RoomService {
  RoomService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _branchDoc(
    String ownerId,
    String branchId,
  ) {
    return _firestore
        .collection('owners')
        .doc(ownerId)
        .collection('branches')
        .doc(branchId);
  }

  Stream<List<Floor>> watchFloors(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('floors')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Floor.fromFirestore).toList();
      list.sort((a, b) => a.floorNumber.compareTo(b.floorNumber));
      return list;
    });
  }

  Future<void> addFloor({
    required String ownerId,
    required String branchId,
    required String name,
    required int floorNumber,
  }) async {
    await _branchDoc(ownerId, branchId).collection('floors').add({
      'name': name.trim(),
      'floorNumber': floorNumber,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<PgRoom>> watchRooms(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('rooms')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(PgRoom.fromFirestore).toList();
      list.sort((a, b) => a.roomNumber.compareTo(b.roomNumber));
      return list;
    });
  }

  Future<void> addRoomWithBeds({
    required String ownerId,
    required String branchId,
    required Floor floor,
    required String roomNumber,
    required int sharingType,
    required num defaultRent,
  }) async {
    final branch = _branchDoc(ownerId, branchId);
    final roomRef = branch.collection('rooms').doc();
    final batch = _firestore.batch();

    batch.set(roomRef, {
      'floorId': floor.id,
      'floorName': floor.name,
      'roomNumber': roomNumber.trim(),
      'sharingType': sharingType,
      'defaultRent': defaultRent,
      'createdAt': FieldValue.serverTimestamp(),
    });

    for (var i = 1; i <= sharingType; i++) {
      final bedRef = branch.collection('beds').doc();
      final label = String.fromCharCode(64 + i); // A, B, C...
      batch.set(bedRef, {
        'floorId': floor.id,
        'roomId': roomRef.id,
        'roomNumber': roomNumber.trim(),
        'bedLabel': 'Bed $label',
        'monthlyRent': defaultRent,
        'status': 'vacant',
        'activeTenantId': null,
        'activeTenantName': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  Stream<List<Bed>> watchBeds(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('beds')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Bed.fromFirestore).toList();
      list.sort((a, b) {
        final roomCmp = a.roomNumber.compareTo(b.roomNumber);
        if (roomCmp != 0) return roomCmp;
        return a.bedLabel.compareTo(b.bedLabel);
      });
      return list;
    });
  }
}
