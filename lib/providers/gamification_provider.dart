import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/formatters.dart';
import '../data/models/activity.dart';
import '../data/models/gamification_models.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/gamification_repository.dart';
import '../data/seed/default_gamification.dart';
import '../services/gamification_engine.dart';

/// Modul gamifikasi (FR-09, FR-10, FR-13), milik Anggota 4.
///
/// Membaca perubahan data activities (Tabel VI.2), lalu memperbarui progres
/// tantangan, memberikan badge, dan menulis totalPoints.
class GamificationProvider extends ChangeNotifier {
  GamificationProvider(this._repo);

  final GamificationRepository _repo;
  final List<StreamSubscription<dynamic>> _subs = [];

  String? _uid;
  UserProfile? _profile;
  List<Activity>? _activities;

  List<Challenge> _challenges = defaultChallenges;
  Map<String, UserChallenge> _userChallenges = {};
  bool _userChallengesLoaded = false;
  List<BadgeDef> _badges = defaultBadges;
  Map<String, UserBadge> _userBadges = {};
  bool _userBadgesLoaded = false;
  String? _syncedNickname;
  int? _syncedPoints;

  bool _scheduled = false;

  // ---------- Getter untuk UI ----------

  List<Challenge> get challenges => _challenges;
  UserChallenge? userChallengeOf(String challengeId) =>
      _userChallenges[challengeId];
  int get totalPoints => _profile?.totalPoints ?? 0;
  int get completedChallengeCount => _userChallenges.values
      .where((u) => u.status == ChallengeStatus.completed)
      .length;
  List<BadgeDef> get badges => _badges;
  bool isEarned(String badgeId) => _userBadges.containsKey(badgeId);
  DateTime? earnedAt(String badgeId) => _userBadges[badgeId]?.earnedAt;
  int get earnedCount =>
      _badges.where((b) => _userBadges.containsKey(b.id)).length;

  Stream<List<LeaderboardEntry>> watchLeaderboard() =>
      _repo.watchLeaderboard();

  // ---------- Pengikatan dependensi (dipanggil ProxyProvider) ----------

  void bindDependencies({
    required String? uid,
    required UserProfile? profile,
    required List<Activity>? activities,
  }) {
    if (uid != _uid) {
      _uid = uid;
      _resetSubscriptions();
      if (uid != null) _subscribe(uid);
    }
    final changed = !identical(activities, _activities) ||
        profile?.dailyTarget != _profile?.dailyTarget ||
        profile?.totalPoints != _profile?.totalPoints ||
        profile?.nickname != _profile?.nickname;
    _profile = profile;
    _activities = activities;
    if (changed) _scheduleRecompute();
  }

  void _resetSubscriptions() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _challenges = defaultChallenges;
    _userChallenges = {};
    _userChallengesLoaded = false;
    _badges = defaultBadges;
    _userBadges = {};
    _userBadgesLoaded = false;
    _syncedNickname = null;
    _syncedPoints = null;
  }

  void _subscribe(String uid) {
    _subs.add(_repo.watchChallenges().listen((list) {
      _challenges = list.isEmpty ? defaultChallenges : list;
      _onDataChanged();
    }, onError: _logError));

    _subs.add(_repo.watchUserChallenges(uid).listen((list) {
      _userChallenges = {for (final u in list) u.challengeId: u};
      _userChallengesLoaded = true;
      _onDataChanged();
    }, onError: _logError));

    _subs.add(_repo.watchBadges().listen((list) {
      _badges = list.isEmpty ? defaultBadges : list;
      _onDataChanged();
    }, onError: _logError));

    _subs.add(_repo.watchUserBadges(uid).listen((list) {
      _userBadges = {for (final b in list) b.badgeId: b};
      _userBadgesLoaded = true;
      _onDataChanged();
    }, onError: _logError));
  }

  void _onDataChanged() {
    notifyListeners();
    _scheduleRecompute();
  }

  void _logError(Object e) => debugPrint('Gamifikasi: $e');

  // Recompute dijadwalkan di microtask karena bindDependencies dipanggil saat
  // build; notifyListeners tidak boleh dipanggil langsung di sana.
  void _scheduleRecompute() {
    if (_scheduled) return;
    _scheduled = true;
    scheduleMicrotask(() {
      _scheduled = false;
      _recompute();
    });
  }

  /// Penulisan tidak di-await agar tidak menggantung saat offline.
  void _write(Future<void> op) => op.catchError(_logError);

  // ---------- Aksi pengguna ----------

  /// Hitung ulang progres (mis. saat aplikasi kembali dibuka setelah lewat
  /// tengah malam, agar hari yang terlewat langsung dinilai).
  void refresh() => _scheduleRecompute();

  /// Ikut tantangan (atau ulangi tantangan yang gagal/selesai).
  void joinChallenge(String challengeId) {
    final uid = _uid;
    if (uid == null) return;
    _write(_repo.joinChallenge(uid, challengeId, DateX.today()));
  }

  // ---------- Inti logika ----------

  void _recompute() {
    final uid = _uid;
    final profile = _profile;
    final activities = _activities;
    if (uid == null || profile == null || activities == null) return;
    if (!_userChallengesLoaded) return;
    if (!_userBadgesLoaded) return;

    final daily = <DateTime, double>{};
    for (final a in activities) {
      final d = DateX.dateOnly(a.date);
      daily[d] = (daily[d] ?? 0) + a.emissionKg;
    }
    final today = DateX.today();

    // Progres tantangan aktif.
    var completedPoints = 0;
    var completedCount = 0;
    for (final uc in _userChallenges.values) {
      final challenge = _challengeById(uc.challengeId);
      if (challenge == null) continue;
      var status = uc.status;
      if (status == ChallengeStatus.active) {
        final ev = GamificationEngine.evaluateChallenge(
          challenge: challenge,
          startDate: uc.startDate,
          dailyTotals: daily,
          dailyTarget: profile.dailyTarget,
          today: today,
        );
        status = ev.status;
        if ((ev.progress - uc.progress).abs() > 0.0005 ||
            ev.status != uc.status) {
          _write(_repo.updateUserChallenge(
            uid,
            uc.challengeId,
            progress: ev.progress,
            status: ev.status,
          ));
        }
      }
      if (status == ChallengeStatus.completed) {
        completedPoints += challenge.points;
        completedCount++;
      }
    }

    // Poin dasar.
    var badgeCount = 0;
    badgeCount = _badges.where((b) => _userBadges.containsKey(b.id)).length;
    var points = GamificationEngine.computePoints(
      loggedDays: daily.length,
      completedChallengePoints: completedPoints,
      badgeCount: badgeCount,
    );

    // Badge baru.
    final ctx = BadgeContext(
      activityCount: activities.length,
      maxStreak: GamificationEngine.maxStreak(daily.keys),
      hasUnderTargetDay: daily.values.any((v) => v <= profile.dailyTarget),
      completedChallenges: completedCount,
      totalPoints: points,
    );
    for (final badge in _badges) {
      if (_userBadges.containsKey(badge.id)) continue;
      if (GamificationEngine.meetsCriteria(badge.criteria, ctx)) {
        _write(_repo.awardBadge(uid, badge.id));
        points += GamificationEngine.pointsPerBadge;
      }
    }

    // Simpan total poin (hanya modul ini yang menulis totalPoints).
    if (points != profile.totalPoints) {
      _write(_repo.setTotalPoints(uid, points));
    }

    // Cermin ke leaderboard (hanya nickname + poin).
    if (points != _syncedPoints || profile.nickname != _syncedNickname) {
      _syncedPoints = points;
      _syncedNickname = profile.nickname;
      _write(_repo.upsertLeaderboard(uid, profile.nickname, points));
    }
  }

  Challenge? _challengeById(String id) {
    for (final c in _challenges) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  void dispose() {
    _resetSubscriptions();
    super.dispose();
  }
}
