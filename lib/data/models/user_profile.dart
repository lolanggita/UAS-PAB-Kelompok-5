import 'package:cloud_firestore/cloud_firestore.dart';

/// Dokumen users/{uid}: nickname, email, dailyTarget, totalPoints, createdAt.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.nickname,
    required this.email,
    required this.dailyTarget,
    required this.totalPoints,
    this.createdAt,
  });

  /// Target emisi harian bawaan (kg CO₂e) untuk akun baru.
  static const double defaultDailyTarget = 10;

  final String uid;
  final String nickname;
  final String email;
  final double dailyTarget;
  final int totalPoints;
  final DateTime? createdAt;

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return UserProfile(
      uid: doc.id,
      nickname: d['nickname'] as String? ?? 'Pengguna',
      email: d['email'] as String? ?? '',
      dailyTarget:
          (d['dailyTarget'] as num?)?.toDouble() ?? defaultDailyTarget,
      totalPoints: (d['totalPoints'] as num?)?.toInt() ?? 0,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
