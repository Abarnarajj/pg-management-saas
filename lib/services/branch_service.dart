import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/branch.dart';

class BranchService {
  BranchService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _branchesRef(String ownerId) {
    return _firestore
        .collection('owners')
        .doc(ownerId)
        .collection('branches');
  }

  Stream<List<Branch>> watchBranches(
    String ownerId, {
    bool includeArchived = false,
  }) {
    Query<Map<String, dynamic>> query = _branchesRef(ownerId);
    if (!includeArchived) {
      query = query.where('isArchived', isEqualTo: false);
    }
    return query.snapshots().map((snapshot) {
      final list = snapshot.docs.map(Branch.fromFirestore).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Future<void> addBranch({
    required String ownerId,
    required String name,
    required String address,
    required String contact,
  }) async {
    final branch = Branch(
      id: '',
      name: name,
      address: address,
      contact: contact,
      isArchived: false,
    );
    await _branchesRef(ownerId).add(branch.toMap());
  }

  Future<void> updateBranch({
    required String ownerId,
    required String branchId,
    required String name,
    required String address,
    required String contact,
  }) async {
    await _branchesRef(ownerId).doc(branchId).update({
      'name': name.trim(),
      'address': address.trim(),
      'contact': contact.trim(),
    });
  }

  Future<void> setArchived({
    required String ownerId,
    required String branchId,
    required bool isArchived,
  }) async {
    await _branchesRef(ownerId).doc(branchId).update({
      'isArchived': isArchived,
    });
  }
}
