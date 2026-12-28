import 'package:cloud_firestore/cloud_firestore.dart';

class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.contact,
    required this.isArchived,
    this.createdAt,
  });

  final String id;
  final String name;
  final String address;
  final String contact;
  final bool isArchived;
  final DateTime? createdAt;

  factory Branch.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final ts = data['createdAt'];
    return Branch(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      address: (data['address'] as String?) ?? '',
      contact: (data['contact'] as String?) ?? '',
      isArchived: (data['isArchived'] as bool?) ?? false,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name.trim(),
      'address': address.trim(),
      'contact': contact.trim(),
      'isArchived': isArchived,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
