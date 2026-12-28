import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { admin, owner, staff, tenant }

enum AccountStatus { pending, approved, blocked }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.emailLower,
    required this.name,
    required this.phone,
    required this.role,
    required this.status,
    this.ownerId,
    this.branchIds = const [],
    this.tenantId,
    this.createdAt,
  });

  final String uid;
  final String email;
  final String emailLower;
  final String name;
  final String phone;
  final UserRole role;
  final AccountStatus status;
  final String? ownerId;
  final List<String> branchIds;
  final String? tenantId;
  final DateTime? createdAt;

  static UserRole parseRole(String? raw) {
    switch (raw) {
      case 'admin':
        return UserRole.admin;
      case 'staff':
        return UserRole.staff;
      case 'tenant':
        return UserRole.tenant;
      case 'owner':
      default:
        return UserRole.owner;
    }
  }

  static AccountStatus parseStatus(String? raw) {
    switch (raw) {
      case 'approved':
        return AccountStatus.approved;
      case 'blocked':
        return AccountStatus.blocked;
      case 'pending':
      default:
        return AccountStatus.pending;
    }
  }

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final ts = data['createdAt'];
    final rawBranches = data['branchIds'];
    return AppUser(
      uid: doc.id,
      email: (data['email'] as String?) ?? '',
      emailLower: (data['emailLower'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      role: parseRole(data['role'] as String?),
      status: parseStatus(data['status'] as String?),
      ownerId: data['ownerId'] as String?,
      branchIds: rawBranches is List
          ? rawBranches.whereType<String>().toList()
          : const [],
      tenantId: data['tenantId'] as String?,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }
}
