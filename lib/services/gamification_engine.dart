import '../core/utils/formatters.dart';
import '../data/models/gamification_models.dart';

/// Hasil evaluasi progres satu tantangan.
class ChallengeEvaluation {
  const ChallengeEvaluation(this.progress, this.status, this.successDays);
  final double progress;
  final String status;
  final int successDays;
}

/// Ringkasan pencapaian pengguna untuk menilai kriteria badge.
class BadgeContext {
  const BadgeContext({
    required this.activityCount,
    required this.maxStreak,
    required this.hasUnderTargetDay,
    required this.completedChallenges,
    required this.totalPoints,
  });

  final int activityCount;
  final int maxStreak;
  final bool hasUnderTargetDay;
  final int completedChallenges;
  final int totalPoints;
}

/// Aturan gamifikasi (Anggota 4). Murni tanpa Firebase agar mudah diuji.
class GamificationEngine {
  GamificationEngine._();

  /// Poin untuk setiap hari yang memiliki minimal satu catatan aktivitas.
  /// Dihitung per hari (bukan per aktivitas) agar tidak bisa "di-spam".
  static const int pointsPerLoggedDay = 5;

  /// Poin bonus untuk setiap badge yang diperoleh.
  static const int pointsPerBadge = 20;

  /// Aturan tantangan: setiap hari selama [Challenge.durationDays] sejak
  /// tanggal mulai, pengguna harus mencatat aktivitas dan total emisi
  /// hariannya <= target harian × (1 - targetReductionPct / 100).
  static ChallengeEvaluation evaluateChallenge({
    required Challenge challenge,
    required DateTime startDate,
    required Map<DateTime, double> dailyTotals,
    required double dailyTarget,
    required DateTime today,
  }) {
    final duration = challenge.durationDays <= 0 ? 1 : challenge.durationDays;
    final threshold = dailyTarget * (1 - challenge.targetReductionPct / 100);
    final start = DateX.dateOnly(startDate);
    final end = DateTime(start.year, start.month, start.day + duration - 1);
    final now = DateX.dateOnly(today);
    final last = now.isBefore(end) ? now : end;

    var success = 0;
    var failed = false;
    for (var d = start;
        !d.isAfter(last);
        d = DateTime(d.year, d.month, d.day + 1)) {
      final total = dailyTotals[d];
      final isToday = DateX.sameDay(d, now);
      if (total != null && total <= threshold + 1e-9) {
        success++;
      } else if (total != null && total > threshold) {
        // Emisi hari itu sudah melewati batas (emisi tidak bisa berkurang).
        failed = true;
      } else if (!isToday) {
        // Hari sudah lewat tanpa catatan.
        failed = true;
      }
    }

    final progress = (success / duration).clamp(0.0, 1.0);
    final String status;
    if (success >= duration) {
      status = ChallengeStatus.completed;
    } else if (failed || now.isAfter(end)) {
      status = ChallengeStatus.failed;
    } else {
      status = ChallengeStatus.active;
    }
    return ChallengeEvaluation(
      (progress * 1000).roundToDouble() / 1000,
      status,
      success,
    );
  }

  /// Jumlah hari berturut-turut terpanjang yang memiliki catatan.
  static int maxStreak(Iterable<DateTime> loggedDays) {
    final days = loggedDays.map(DateX.dateOnly).toSet().toList()..sort();
    var best = 0;
    var current = 0;
    DateTime? prev;
    for (final d in days) {
      if (prev != null &&
          DateX.sameDay(DateTime(prev.year, prev.month, prev.day + 1), d)) {
        current++;
      } else {
        current = 1;
      }
      if (current > best) best = current;
      prev = d;
    }
    return best;
  }

  /// Total poin = 5 × hari tercatat + poin tantangan selesai (+ 20 × badge).
  static int computePoints({
    required int loggedDays,
    required int completedChallengePoints,
    int badgeCount = 0,
  }) {
    var points = loggedDays * pointsPerLoggedDay + completedChallengePoints;
    points += badgeCount * pointsPerBadge;
    return points;
  }

  /// Menilai apakah kode [criteria] badge sudah terpenuhi.
  static bool meetsCriteria(String criteria, BadgeContext ctx) {
    switch (criteria) {
      case 'first_activity':
        return ctx.activityCount >= 1;
      case 'under_target_day':
        return ctx.hasUnderTargetDay;
      case 'challenge_1':
        return ctx.completedChallenges >= 1;
    }
    // Pola generik: activities_N, streak_N, points_N, challenge_N
    final m = RegExp(r'^(activities|streak|points|challenge)_(\d+)$')
        .firstMatch(criteria);
    if (m == null) return false;
    final n = int.parse(m.group(2)!);
    return switch (m.group(1)) {
      'activities' => ctx.activityCount >= n,
      'streak' => ctx.maxStreak >= n,
      'points' => ctx.totalPoints >= n,
      'challenge' => ctx.completedChallenges >= n,
      _ => false,
    };
  }
}
