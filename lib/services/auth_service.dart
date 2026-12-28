import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Stream<AppUser?> watchUserProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    });
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final trimmedEmail = email.trim();
    final emailLower = trimmedEmail.toLowerCase();

    final credential = await _auth.createUserWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) return;

    await user.updateDisplayName(name.trim());
    await user.sendEmailVerification();

    // Check if an owner invited this email as staff or tenant.
    final inviteRef = _firestore.collection('invites').doc(emailLower);
    final inviteSnap = await inviteRef.get();

    if (inviteSnap.exists && (inviteSnap.data()?['status'] == 'pending')) {
      final invite = inviteSnap.data()!;
      final invitedRole = invite['role'] as String?;
      final ownerId = invite['ownerId'] as String?;
      final branchIds = invite['branchIds'] is List
          ? List<String>.from(invite['branchIds'] as List)
          : <String>[];
      final tenantId = invite['tenantId'] as String?;

      if ((invitedRole == 'staff' || invitedRole == 'tenant') &&
          ownerId != null &&
          ownerId.isNotEmpty) {
        final batch = _firestore.batch();
        batch.set(_firestore.collection('users').doc(user.uid), {
          'email': trimmedEmail,
          'emailLower': emailLower,
          'name': name.trim(),
          'phone': phone.trim(),
          'role': invitedRole,
          'status': 'approved',
          'ownerId': ownerId,
          'branchIds': branchIds,
          if (tenantId != null) 'tenantId': tenantId,
          'createdAt': FieldValue.serverTimestamp(),
        });
        batch.update(inviteRef, {'status': 'claimed'});
        await batch.commit();
        return;
      }
    }

    // Default self-signup: Owner waiting for Admin approval.
    final batch = _firestore.batch();
    batch.set(_firestore.collection('users').doc(user.uid), {
      'email': trimmedEmail,
      'emailLower': emailLower,
      'name': name.trim(),
      'phone': phone.trim(),
      'role': 'owner',
      'status': 'pending',
      'ownerId': user.uid,
      'branchIds': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_firestore.collection('owners').doc(user.uid), {
      'email': trimmedEmail,
      'name': name.trim(),
      'phone': phone.trim(),
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  Future<bool> reloadAndCheckVerified() async {
    await _auth.currentUser?.reload();
    final verified = _auth.currentUser?.emailVerified ?? false;
    if (verified) {
      // Force-refresh ID token so Firestore rules see email_verified == true.
      await _auth.currentUser?.getIdToken(true);
    }
    return verified;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
