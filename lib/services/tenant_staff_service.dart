import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_bed.dart';
import '../models/tenant_staff.dart';

class TenantStaffService {
  TenantStaffService({FirebaseFirestore? firestore})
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

  Stream<List<Tenant>> watchTenants(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('tenants')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(Tenant.fromFirestore).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Stream<Tenant?> watchSingleTenant(
    String ownerId,
    String branchId,
    String tenantId,
  ) {
    return _branchDoc(ownerId, branchId)
        .collection('tenants')
        .doc(tenantId)
        .snapshots()
        .map((doc) => doc.exists ? Tenant.fromFirestore(doc) : null);
  }

  Stream<List<BedHistoryItem>> watchBedHistory(
    String ownerId,
    String branchId,
    String tenantId,
  ) {
    return _branchDoc(ownerId, branchId)
        .collection('tenants')
        .doc(tenantId)
        .collection('bedHistory')
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(BedHistoryItem.fromFirestore).toList();
      list.sort((a, b) => b.startDate.compareTo(a.startDate));
      return list;
    });
  }

  /// Enforces 1 active tenant per bed via Firestore transaction.
  Future<void> addTenantAndAssignBed({
    required String ownerId,
    required String branchId,
    required String name,
    required String phone,
    required String email,
    required String emergencyContact,
    required DateTime joiningDate,
    required num depositAmount,
    required Bed bed,
    bool sendAppInvite = false,
  }) async {
    final branch = _branchDoc(ownerId, branchId);
    final bedRef = branch.collection('beds').doc(bed.id);
    final tenantRef = branch.collection('tenants').doc();

    await _firestore.runTransaction((tx) async {
      final bedSnap = await tx.get(bedRef);
      if (!bedSnap.exists) {
        throw Exception('Selected bed no longer exists.');
      }
      final bedData = bedSnap.data()!;
      if (bedData['status'] != 'vacant' || bedData['activeTenantId'] != null) {
        throw Exception('This bed already has an active tenant.');
      }

      tx.set(tenantRef, {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'emergencyContact': emergencyContact.trim(),
        'joiningDate': Timestamp.fromDate(joiningDate),
        'depositAmount': depositAmount,
        'depositStatus': depositAmount > 0 ? 'held' : 'none',
        'status': 'active',
        'currentRoomId': bed.roomId,
        'currentRoomNumber': bed.roomNumber,
        'currentBedId': bed.id,
        'currentBedLabel': bed.bedLabel,
        'monthlyRent': bed.monthlyRent,
        'createdAt': FieldValue.serverTimestamp(),
      });

      tx.update(bedRef, {
        'status': 'occupied',
        'activeTenantId': tenantRef.id,
        'activeTenantName': name.trim(),
      });

      tx.set(tenantRef.collection('bedHistory').doc(), {
        'bedId': bed.id,
        'roomId': bed.roomId,
        'roomNumber': bed.roomNumber,
        'bedLabel': bed.bedLabel,
        'action': 'assigned',
        'startDate': Timestamp.fromDate(joiningDate),
        'endDate': null,
      });

      if (depositAmount > 0) {
        tx.set(branch.collection('deposits').doc(), {
          'tenantId': tenantRef.id,
          'tenantName': name.trim(),
          'type': 'collected',
          'amount': depositAmount,
          'note': 'Security deposit on joining',
          'date': Timestamp.fromDate(joiningDate),
        });
      }
    });

    if (sendAppInvite && email.trim().isNotEmpty) {
      final emailLower = email.trim().toLowerCase();
      await _firestore.collection('invites').doc(emailLower).set({
        'email': email.trim(),
        'emailLower': emailLower,
        'name': name.trim(),
        'role': 'tenant',
        'status': 'pending',
        'ownerId': ownerId,
        'branchIds': [branchId],
        'tenantId': tenantRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> shiftBed({
    required String ownerId,
    required String branchId,
    required Tenant tenant,
    required Bed newBed,
  }) async {
    final branch = _branchDoc(ownerId, branchId);
    final tenantRef = branch.collection('tenants').doc(tenant.id);
    final newBedRef = branch.collection('beds').doc(newBed.id);
    final oldBedRef = tenant.currentBedId != null
        ? branch.collection('beds').doc(tenant.currentBedId)
        : null;

    await _firestore.runTransaction((tx) async {
      final newBedSnap = await tx.get(newBedRef);
      if (!newBedSnap.exists) {
        throw Exception('Target bed not found.');
      }
      final newData = newBedSnap.data()!;
      if (newData['status'] != 'vacant' || newData['activeTenantId'] != null) {
        throw Exception('Target bed is not vacant.');
      }

      if (oldBedRef != null) {
        tx.update(oldBedRef, {
          'status': 'vacant',
          'activeTenantId': null,
          'activeTenantName': null,
        });
      }

      tx.update(newBedRef, {
        'status': tenant.status == TenantStatus.notice ? 'notice' : 'occupied',
        'activeTenantId': tenant.id,
        'activeTenantName': tenant.name,
      });

      tx.update(tenantRef, {
        'currentRoomId': newBed.roomId,
        'currentRoomNumber': newBed.roomNumber,
        'currentBedId': newBed.id,
        'currentBedLabel': newBed.bedLabel,
        'monthlyRent': newBed.monthlyRent,
      });

      tx.set(tenantRef.collection('bedHistory').doc(), {
        'bedId': newBed.id,
        'roomId': newBed.roomId,
        'roomNumber': newBed.roomNumber,
        'bedLabel': newBed.bedLabel,
        'action': 'shifted',
        'startDate': FieldValue.serverTimestamp(),
        'endDate': null,
      });
    });
  }

  Future<void> markNoticePeriod({
    required String ownerId,
    required String branchId,
    required Tenant tenant,
  }) async {
    final branch = _branchDoc(ownerId, branchId);
    final batch = _firestore.batch();
    batch.update(branch.collection('tenants').doc(tenant.id), {
      'status': 'notice',
      'noticeDate': FieldValue.serverTimestamp(),
    });
    if (tenant.currentBedId != null) {
      batch.update(branch.collection('beds').doc(tenant.currentBedId), {
        'status': 'notice',
      });
    }
    await batch.commit();
  }

  Future<void> vacateTenant({
    required String ownerId,
    required String branchId,
    required Tenant tenant,
    required num deductionAmount,
    required num refundAmount,
    required String settlementNotes,
  }) async {
    final branch = _branchDoc(ownerId, branchId);
    final tenantRef = branch.collection('tenants').doc(tenant.id);
    final bedRef = tenant.currentBedId != null
        ? branch.collection('beds').doc(tenant.currentBedId)
        : null;

    await _firestore.runTransaction((tx) async {
      if (bedRef != null) {
        tx.update(bedRef, {
          'status': 'vacant',
          'activeTenantId': null,
          'activeTenantName': null,
        });
      }

      tx.update(tenantRef, {
        'status': 'vacated',
        'depositStatus': 'settled',
        'vacatedDate': FieldValue.serverTimestamp(),
        'settlementNotes': settlementNotes.trim(),
      });

      tx.set(tenantRef.collection('bedHistory').doc(), {
        'bedId': tenant.currentBedId ?? '',
        'roomId': tenant.currentRoomId ?? '',
        'roomNumber': tenant.currentRoomNumber ?? '',
        'bedLabel': tenant.currentBedLabel ?? '',
        'action': 'vacated',
        'startDate': FieldValue.serverTimestamp(),
        'endDate': FieldValue.serverTimestamp(),
      });

      if (deductionAmount > 0) {
        tx.set(branch.collection('deposits').doc(), {
          'tenantId': tenant.id,
          'tenantName': tenant.name,
          'type': 'deduction',
          'amount': deductionAmount,
          'note': settlementNotes.trim(),
          'date': FieldValue.serverTimestamp(),
        });
      }
      if (refundAmount > 0) {
        tx.set(branch.collection('deposits').doc(), {
          'tenantId': tenant.id,
          'tenantName': tenant.name,
          'type': 'refund',
          'amount': refundAmount,
          'note': settlementNotes.trim(),
          'date': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Stream<List<StaffMember>> watchStaff(String ownerId, String branchId) {
    return _branchDoc(ownerId, branchId)
        .collection('staff')
        .snapshots()
        .map((snap) => snap.docs.map(StaffMember.fromFirestore).toList());
  }

  Future<void> inviteStaff({
    required String ownerId,
    required String branchId,
    required String name,
    required String email,
    required String phone,
  }) async {
    final emailLower = email.trim().toLowerCase();
    final batch = _firestore.batch();

    batch.set(_firestore.collection('invites').doc(emailLower), {
      'email': email.trim(),
      'emailLower': emailLower,
      'name': name.trim(),
      'role': 'staff',
      'status': 'pending',
      'ownerId': ownerId,
      'branchIds': [branchId],
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.set(_branchDoc(ownerId, branchId).collection('staff').doc(), {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'branchIds': [branchId],
      'status': 'invited',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
