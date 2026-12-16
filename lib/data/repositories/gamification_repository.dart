import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gamification_models.dart';

/// Repository modul gamifikasi (Anggota 4): challenges, userChallenges,
/// badges, userBadges, totalPoints, dan leaderboard.
class GamificationRepository {
  GamificationRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);

  // ---------- Tantangan ----------

  Stream<List<Challenge>> watchChallenges() => _db
      .collection('challenges')
      .snapshots()
      .map((s) => s.docs.map(Challenge.fromDoc).toList());

  Stream<List<UserChallenge>> watchUserChallenges(String uid) => _user(uid)
      .collection('userChallenges')
      .snapshots()
      .map((s) => s.docs.map(UserChallenge.fromDoc).toList());

  /// Ikut (atau ulangi) tantangan. Id dokumen = challengeId.
  Future<void> joinChallenge(String uid, String challengeId, DateTime start) {
    return _user(uid).collection('userChallenges').doc(challengeId).set({
      'challengeId': challengeId,
      'startDate': Timestamp.fromDate(start),
      'status': ChallengeStatus.active,
      'progress': 0.0,
    });
  }

  Future<void> updateUserChallenge(
    String uid,
    String challengeId, {
    required double progress,
    required String status,
  }) {
    return _user(uid).collection('userChallenges').doc(challengeId).update({
      'progress': progress,
      'status': status,
    });
  }

  // ---------- Poin ----------

  /// Satu-satunya tempat yang menulis users/{uid}.totalPoints (Tabel VI.2).
  Future<void> setTotalPoints(String uid, int points) =>
      _user(uid).update({'totalPoints': points});

  // ---------- Badge ----------

  Stream<List<BadgeDef>> watchBadges() => _db
      .collection('badges')
      .snapshots()
      .map((s) => s.docs.map(BadgeDef.fromDoc).toList());

  Stream<List<UserBadge>> watchUserBadges(String uid) => _user(uid)
      .collection('userBadges')
      .snapshots()
      .map((s) => s.docs.map(UserBadge.fromDoc).toList());

  /// Id dokumen = badgeId sehingga badge tidak pernah tercatat dua kali.
  Future<void> awardBadge(String uid, String badgeId) {
    return _user(uid).collection('userBadges').doc(badgeId).set({
      'badgeId': badgeId,
      'earnedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------- Leaderboard (FR-13, opsional) ----------

  Future<void> upsertLeaderboard(String uid, String nickname, int points) {
    return _db.collection('leaderboard').doc(uid).set({
      'nickname': nickname,
      'totalPoints': points,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<LeaderboardEntry>> watchLeaderboard({int limit = 20}) => _db
      .collection('leaderboard')
      .orderBy('totalPoints', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => s.docs.map(LeaderboardEntry.fromDoc).toList());
}
