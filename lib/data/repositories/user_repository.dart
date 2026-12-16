import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

/// Akses dokumen users/{uid} untuk profil dan target harian (Anggota 2).
///
/// Catatan integrasi (Tabel VI.2): field totalPoints HANYA ditulis oleh
/// modul gamifikasi (GamificationRepository), tidak oleh repository ini.
class UserRepository {
  UserRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  Stream<UserProfile?> watch(String uid) => _doc(uid).snapshots().map(
        (s) => s.exists ? UserProfile.fromDoc(s) : null,
      );

  Future<void> updateNickname(String uid, String nickname) =>
      _doc(uid).update({'nickname': nickname.trim()});

  Future<void> updateDailyTarget(String uid, double target) =>
      _doc(uid).update({'dailyTarget': target});
}
