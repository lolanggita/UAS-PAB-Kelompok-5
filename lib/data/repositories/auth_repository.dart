import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';

/// Akses Firebase Authentication + pembuatan dokumen users/{uid} (Anggota 2).
class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> register({
    required String nickname,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(nickname.trim());
    await _db.collection('users').doc(user.uid).set({
      'nickname': nickname.trim(),
      'email': email.trim(),
      'dailyTarget': UserProfile.defaultDailyTarget,
      'totalPoints': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> login({required String email, required String password}) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _ensureProfile(cred.user!);
  }

  /// Membuat dokumen profil bila belum ada (mis. akun dibuat lewat Console).
  Future<void> _ensureProfile(User user) async {
    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;
    final email = user.email ?? '';
    await ref.set({
      'nickname': user.displayName ?? email.split('@').first,
      'email': email,
      'dailyTarget': UserProfile.defaultDailyTarget,
      'totalPoints': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> logout() => _auth.signOut();
}
