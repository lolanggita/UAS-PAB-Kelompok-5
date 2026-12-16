import 'package:cloud_firestore/cloud_firestore.dart';

/// Dokumen challenges/{id}: title, description, durationDays, targetReductionPct, points.
class Challenge {
  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.durationDays,
    required this.targetReductionPct,
    required this.points,
  });

  final String id;
  final String title;
  final String description;
  final int durationDays;

  /// Persentase pengurangan dari target harian pengguna.
  /// Contoh 20 => emisi harian harus <= 80% target harian.
  final int targetReductionPct;
  final int points;

  factory Challenge.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Challenge(
      id: doc.id,
      title: d['title'] as String? ?? '',
      description: d['description'] as String? ?? '',
      durationDays: (d['durationDays'] as num?)?.toInt() ?? 7,
      targetReductionPct: (d['targetReductionPct'] as num?)?.toInt() ?? 0,
      points: (d['points'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Status tantangan yang diikuti pengguna.
class ChallengeStatus {
  ChallengeStatus._();
  static const active = 'active';
  static const completed = 'completed';
  static const failed = 'failed';

  static String label(String s) => switch (s) {
        active => 'Berjalan',
        completed => 'Selesai',
        failed => 'Gagal',
        _ => s,
      };
}

/// Dokumen users/{uid}/userChallenges/{challengeId}:
/// challengeId, startDate, status, progress (0.0 - 1.0).
class UserChallenge {
  const UserChallenge({
    required this.challengeId,
    required this.startDate,
    required this.status,
    required this.progress,
  });

  final String challengeId;
  final DateTime startDate;
  final String status;
  final double progress;

  factory UserChallenge.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return UserChallenge(
      challengeId: d['challengeId'] as String? ?? doc.id,
      startDate: (d['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: d['status'] as String? ?? ChallengeStatus.active,
      progress: (d['progress'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Dokumen badges/{id}: name, criteria, icon.
/// [criteria] berupa kode aturan yang dievaluasi GamificationEngine,
/// misalnya "first_activity", "activities_10", "streak_7".
class BadgeDef {
  const BadgeDef({
    required this.id,
    required this.name,
    required this.criteria,
    required this.icon,
    this.description = '',
  });

  final String id;
  final String name;
  final String criteria;

  /// Emoji sederhana agar mudah dikelola dari Firebase Console.
  final String icon;
  final String description;

  factory BadgeDef.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return BadgeDef(
      id: doc.id,
      name: d['name'] as String? ?? '',
      criteria: d['criteria'] as String? ?? '',
      icon: d['icon'] as String? ?? '🏅',
      description: d['description'] as String? ?? '',
    );
  }
}

/// Dokumen users/{uid}/userBadges/{badgeId}: badgeId, earnedAt.
class UserBadge {
  const UserBadge({required this.badgeId, this.earnedAt});

  final String badgeId;
  final DateTime? earnedAt;

  factory UserBadge.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return UserBadge(
      badgeId: d['badgeId'] as String? ?? doc.id,
      earnedAt: (d['earnedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Dokumen leaderboard/{uid}: nickname, totalPoints.
/// Dipisah dari users/{uid} agar email dan data pribadi tidak terbaca
/// pengguna lain (TC-13), sementara papan peringkat tetap bisa ditampilkan.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.uid,
    required this.nickname,
    required this.totalPoints,
  });

  final String uid;
  final String nickname;
  final int totalPoints;

  factory LeaderboardEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return LeaderboardEntry(
      uid: doc.id,
      nickname: d['nickname'] as String? ?? 'Pengguna',
      totalPoints: (d['totalPoints'] as num?)?.toInt() ?? 0,
    );
  }
}
