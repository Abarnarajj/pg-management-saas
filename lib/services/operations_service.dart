import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/finance_ops.dart';

class OpsService {
  OpsService({FirebaseFirestore? firestore})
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

  Stream<List<ExpenseItem>> watchExpenses(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('expenses')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(ExpenseItem.fromFirestore).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Future<void> addExpense({
    required String ownerId,
    required String branchId,
    required String title,
    required String category,
    required num amount,
    required DateTime date,
    String note = '',
  }) async {
    await _branchDoc(ownerId, branchId).collection('expenses').add({
      'title': title.trim(),
      'category': category,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'note': note.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteExpense({
    required String ownerId,
    required String branchId,
    required String expenseId,
  }) async {
    await _branchDoc(ownerId, branchId)
        .collection('expenses')
        .doc(expenseId)
        .delete();
  }

  Stream<List<ComplaintItem>> watchComplaints(
    String ownerId,
    String branchId, {
    String? tenantId,
  }) {
    Query<Map<String, dynamic>> query =
        _branchDoc(ownerId, branchId).collection('complaints');
    if (tenantId != null) {
      query = query.where('tenantId', isEqualTo: tenantId);
    }
    return query.snapshots().map((snap) {
      final list = snap.docs.map(ComplaintItem.fromFirestore).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> addComplaint({
    required String ownerId,
    required String branchId,
    required String tenantId,
    required String tenantName,
    required String roomNumber,
    required String title,
    required String description,
  }) async {
    await _branchDoc(ownerId, branchId).collection('complaints').add({
      'tenantId': tenantId,
      'tenantName': tenantName,
      'roomNumber': roomNumber,
      'title': title.trim(),
      'description': description.trim(),
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateComplaintStatus({
    required String ownerId,
    required String branchId,
    required String complaintId,
    required String status,
  }) async {
    await _branchDoc(ownerId, branchId)
        .collection('complaints')
        .doc(complaintId)
        .update({
      'status': status,
      if (status == 'resolved') 'resolvedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<PgNotice>> watchNotices(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('notices')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(PgNotice.fromFirestore).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> addNotice({
    required String ownerId,
    required String branchId,
    required String title,
    required String message,
  }) async {
    await _branchDoc(ownerId, branchId).collection('notices').add({
      'title': title.trim(),
      'message': message.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteNotice({
    required String ownerId,
    required String branchId,
    required String noticeId,
  }) async {
    await _branchDoc(ownerId, branchId)
        .collection('notices')
        .doc(noticeId)
        .delete();
  }
}
