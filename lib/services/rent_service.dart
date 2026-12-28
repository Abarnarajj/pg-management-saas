import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/finance_ops.dart';

class RentService {
  RentService({FirebaseFirestore? firestore})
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

  Stream<List<RentInvoice>> watchInvoices(
    String ownerId,
    String branchId, {
    String? month,
  }) {
    Query<Map<String, dynamic>> query =
        _branchDoc(ownerId, branchId).collection('rentInvoices');
    if (month != null && month.isNotEmpty) {
      query = query.where('month', isEqualTo: month);
    }
    return query.snapshots().map((snap) {
      final list = snap.docs.map(RentInvoice.fromFirestore).toList();
      list.sort((a, b) => a.tenantName.compareTo(b.tenantName));
      return list;
    });
  }

  Stream<List<RentInvoice>> watchTenantInvoices(
    String ownerId,
    String branchId,
    String tenantId,
  ) {
    return _branchDoc(ownerId, branchId)
        .collection('rentInvoices')
        .where('tenantId', isEqualTo: tenantId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(RentInvoice.fromFirestore).toList();
      list.sort((a, b) => b.month.compareTo(a.month));
      return list;
    });
  }

  Stream<List<PaymentRecord>> watchPayments(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('payments')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(PaymentRecord.fromFirestore).toList();
      list.sort((a, b) => b.paidAt.compareTo(a.paidAt));
      return list;
    });
  }

  Stream<List<PaymentRecord>> watchTenantPayments(
    String ownerId,
    String branchId,
    String tenantId,
  ) {
    return _branchDoc(ownerId, branchId)
        .collection('payments')
        .where('tenantId', isEqualTo: tenantId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(PaymentRecord.fromFirestore).toList();
      list.sort((a, b) => b.paidAt.compareTo(a.paidAt));
      return list;
    });
  }

  /// Generates monthly invoices using deterministic ID `{tenantId}_{month}`
  /// so duplicate monthly invoices are never created.
  Future<int> generateMonthlyInvoices({
    required String ownerId,
    required String branchId,
    required String month,
  }) async {
    final branch = _branchDoc(ownerId, branchId);
    final tenantsSnap = await branch
        .collection('tenants')
        .where('status', whereIn: ['active', 'notice']).get();

    int created = 0;
    for (final doc in tenantsSnap.docs) {
      final d = doc.data();
      final rent = (d['monthlyRent'] as num?) ?? 0;
      if (rent <= 0) continue;

      final invoiceId = '${doc.id}_$month';
      final invRef = branch.collection('rentInvoices').doc(invoiceId);
      final existing = await invRef.get();
      if (existing.exists) continue;

      await invRef.set({
        'tenantId': doc.id,
        'tenantName': (d['name'] as String?) ?? '',
        'tenantPhone': (d['phone'] as String?) ?? '',
        'bedId': (d['currentBedId'] as String?) ?? '',
        'roomNumber': (d['currentRoomNumber'] as String?) ?? '',
        'month': month,
        'amountDue': rent,
        'amountPaid': 0,
        'balance': rent,
        'status': 'unpaid',
        'createdAt': FieldValue.serverTimestamp(),
      });
      created++;
    }
    return created;
  }

  Future<void> recordPayment({
    required String ownerId,
    required String branchId,
    required RentInvoice invoice,
    required num amount,
    required String mode, // 'cash' | 'upi'
    String referenceNote = '',
  }) async {
    if (amount <= 0) {
      throw Exception('Payment amount must be greater than ₹0.');
    }

    final branch = _branchDoc(ownerId, branchId);
    final invRef = branch.collection('rentInvoices').doc(invoice.id);
    final payRef = branch.collection('payments').doc();

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(invRef);
      if (!snap.exists) throw Exception('Invoice not found.');

      final data = snap.data()!;
      final amountDue = (data['amountDue'] as num?) ?? 0;
      final currentPaid = (data['amountPaid'] as num?) ?? 0;
      final newPaid = currentPaid + amount;
      final newBalance = (amountDue - newPaid).clamp(0, amountDue);
      final newStatus = newBalance == 0 ? 'paid' : 'partial';

      tx.update(invRef, {
        'amountPaid': newPaid,
        'balance': newBalance,
        'status': newStatus,
      });

      tx.set(payRef, {
        'invoiceId': invoice.id,
        'tenantId': invoice.tenantId,
        'tenantName': invoice.tenantName,
        'month': invoice.month,
        'amount': amount,
        'mode': mode,
        'referenceNote': referenceNote.trim(),
        'paidAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
