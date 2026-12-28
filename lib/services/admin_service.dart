import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AdminService {
  AdminService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<AppUser>> watchOwners() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'owner')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(AppUser.fromFirestore).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Stream<List<AppUser>> watchAllUsers() {
    return _firestore.collection('users').snapshots().map(
          (snap) => snap.docs.map(AppUser.fromFirestore).toList(),
        );
  }

  Future<void> setOwnerStatus({
    required String ownerUid,
    required AccountStatus status,
  }) async {
    final statusStr = status.name;
    final batch = _firestore.batch();
    batch.update(_firestore.collection('users').doc(ownerUid), {
      'status': statusStr,
    });
    batch.update(_firestore.collection('owners').doc(ownerUid), {
      'status': statusStr,
    });
    await batch.commit();
  }
}
