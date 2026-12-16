import 'package:flutter_test/flutter_test.dart';
import 'package:jejak_karbon/data/models/gamification_models.dart';
import 'package:jejak_karbon/services/gamification_engine.dart';

void main() {
  const challenge = Challenge(
    id: 'c',
    title: 'Tiga hari',
    description: '',
    durationDays: 3,
    targetReductionPct: 20,
    points: 40,
  );
  // target 10 kg, pengurangan 20% => batas 8 kg per hari
  final start = DateTime(2026, 12, 1);

  ChallengeEvaluation eval(Map<DateTime, double> daily, DateTime today) =>
      GamificationEngine.evaluateChallenge(
        challenge: challenge,
        startDate: start,
        dailyTotals: daily,
        dailyTarget: 10,
        today: today,
      );

  group('Progres tantangan (FR-09, TC-09)', () {
    test('progres bertambah setiap hari yang memenuhi batas', () {
      final r = eval({DateTime(2026, 12, 1): 5}, DateTime(2026, 12, 1));
      expect(r.status, ChallengeStatus.active);
      expect(r.progress, closeTo(1 / 3, 0.001));
    });

    test('hari ini belum dicatat tidak langsung gagal', () {
      final r = eval({DateTime(2026, 12, 1): 5}, DateTime(2026, 12, 2));
      expect(r.status, ChallengeStatus.active);
    });

    test('selesai setelah semua hari memenuhi batas', () {
      final r = eval({
        DateTime(2026, 12, 1): 5,
        DateTime(2026, 12, 2): 8,
        DateTime(2026, 12, 3): 7.9,
      }, DateTime(2026, 12, 3));
      expect(r.status, ChallengeStatus.completed);
      expect(r.progress, 1.0);
    });

    test('gagal bila satu hari melebihi batas', () {
      final r = eval({
        DateTime(2026, 12, 1): 5,
        DateTime(2026, 12, 2): 9,
      }, DateTime(2026, 12, 2));
      expect(r.status, ChallengeStatus.failed);
    });

    test('gagal bila ada hari terlewat tanpa catatan', () {
      final r = eval({DateTime(2026, 12, 2): 5}, DateTime(2026, 12, 3));
      expect(r.status, ChallengeStatus.failed);
    });
  });

  group('Streak dan poin', () {
    test('maxStreak menghitung hari berturut-turut terpanjang', () {
      final days = [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 3),
        DateTime(2026, 12, 5),
        DateTime(2026, 12, 6),
      ];
      expect(GamificationEngine.maxStreak(days), 3);
    });

    test('maxStreak melewati akhir bulan', () {
      final days = [DateTime(2026, 11, 30), DateTime(2026, 12, 1)];
      expect(GamificationEngine.maxStreak(days), 2);
    });

    test('poin dasar: 5 per hari tercatat + poin tantangan', () {
      expect(
        GamificationEngine.computePoints(
          loggedDays: 4,
          completedChallengePoints: 40,
        ),
        60,
      );
    });
  });

  group('Kriteria badge (FR-10, TC-10)', () {
    const base = BadgeContext(
      activityCount: 0,
      maxStreak: 0,
      hasUnderTargetDay: false,
      completedChallenges: 0,
      totalPoints: 0,
    );

    test('first_activity', () {
      expect(GamificationEngine.meetsCriteria('first_activity', base), isFalse);
      const ctx = BadgeContext(
        activityCount: 1,
        maxStreak: 1,
        hasUnderTargetDay: true,
        completedChallenges: 0,
        totalPoints: 5,
      );
      expect(GamificationEngine.meetsCriteria('first_activity', ctx), isTrue);
      expect(GamificationEngine.meetsCriteria('under_target_day', ctx), isTrue);
    });

    test('kriteria generik activities_N / streak_N / points_N', () {
      const ctx = BadgeContext(
        activityCount: 10,
        maxStreak: 7,
        hasUnderTargetDay: false,
        completedChallenges: 1,
        totalPoints: 300,
      );
      expect(GamificationEngine.meetsCriteria('activities_10', ctx), isTrue);
      expect(GamificationEngine.meetsCriteria('activities_11', ctx), isFalse);
      expect(GamificationEngine.meetsCriteria('streak_7', ctx), isTrue);
      expect(GamificationEngine.meetsCriteria('points_300', ctx), isTrue);
      expect(GamificationEngine.meetsCriteria('challenge_1', ctx), isTrue);
    });

    test('kode tidak dikenal tidak pernah terpenuhi', () {
      expect(GamificationEngine.meetsCriteria('random', base), isFalse);
    });

    test('poin bonus 20 per badge', () {
      expect(
        GamificationEngine.computePoints(
          loggedDays: 2,
          completedChallengePoints: 0,
          badgeCount: 3,
        ),
        70,
      );
    });
  });
}
