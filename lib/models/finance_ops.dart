import 'package:cloud_firestore/cloud_firestore.dart';

class RentInvoice {
  const RentInvoice({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.tenantPhone,
    required this.bedId,
    required this.roomNumber,
    required this.month,
    required this.amountDue,
    required this.amountPaid,
    required this.balance,
    required this.status,
  });

  final String id;
  final String tenantId;
  final String tenantName;
  final String tenantPhone;
  final String bedId;
  final String roomNumber;
  final String month;
  final num amountDue;
  final num amountPaid;
  final num balance;
  final String status; // 'unpaid' | 'partial' | 'paid'

  factory RentInvoice.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? <String, dynamic>{};
    return RentInvoice(
      id: doc.id,
      tenantId: (d['tenantId'] as String?) ?? '',
      tenantName: (d['tenantName'] as String?) ?? '',
      tenantPhone: (d['tenantPhone'] as String?) ?? '',
      bedId: (d['bedId'] as String?) ?? '',
      roomNumber: (d['roomNumber'] as String?) ?? '',
      month: (d['month'] as String?) ?? '',
      amountDue: (d['amountDue'] as num?) ?? 0,
      amountPaid: (d['amountPaid'] as num?) ?? 0,
      balance: (d['balance'] as num?) ?? 0,
      status: (d['status'] as String?) ?? 'unpaid',
    );
  }
}

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.invoiceId,
    required this.tenantId,
    required this.tenantName,
    required this.month,
    required this.amount,
    required this.mode,
    required this.referenceNote,
    required this.paidAt,
  });

  final String id;
  final String invoiceId;
  final String tenantId;
  final String tenantName;
  final String month;
  final num amount;
  final String mode; // 'cash' | 'upi'
  final String referenceNote;
  final DateTime paidAt;

  factory PaymentRecord.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? <String, dynamic>{};
    final ts = d['paidAt'];
    return PaymentRecord(
      id: doc.id,
      invoiceId: (d['invoiceId'] as String?) ?? '',
      tenantId: (d['tenantId'] as String?) ?? '',
      tenantName: (d['tenantName'] as String?) ?? '',
      month: (d['month'] as String?) ?? '',
      amount: (d['amount'] as num?) ?? 0,
      mode: (d['mode'] as String?) ?? 'cash',
      referenceNote: (d['referenceNote'] as String?) ?? '',
      paidAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

class ExpenseItem {
  const ExpenseItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.note,
  });

  final String id;
  final String title;
  final String category;
  final num amount;
  final DateTime date;
  final String note;

  factory ExpenseItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? <String, dynamic>{};
    final ts = d['date'];
    return ExpenseItem(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      category: (d['category'] as String?) ?? 'Other',
      amount: (d['amount'] as num?) ?? 0,
      date: ts is Timestamp ? ts.toDate() : DateTime.now(),
      note: (d['note'] as String?) ?? '',
    );
  }
}

class ComplaintItem {
  const ComplaintItem({
    required this.id,
    required this.tenantId,
    required this.tenantName,
    required this.roomNumber,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String tenantId;
  final String tenantName;
  final String roomNumber;
  final String title;
  final String description;
  final String status; // 'open' | 'in_progress' | 'resolved'
  final DateTime createdAt;

  factory ComplaintItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? <String, dynamic>{};
    final ts = d['createdAt'];
    return ComplaintItem(
      id: doc.id,
      tenantId: (d['tenantId'] as String?) ?? '',
      tenantName: (d['tenantName'] as String?) ?? '',
      roomNumber: (d['roomNumber'] as String?) ?? '',
      title: (d['title'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      status: (d['status'] as String?) ?? 'open',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

class PgNotice {
  const PgNotice({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;

  factory PgNotice.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final ts = d['createdAt'];
    return PgNotice(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      message: (d['message'] as String?) ?? '',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}
