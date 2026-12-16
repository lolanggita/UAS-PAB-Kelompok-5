import '../core/utils/formatters.dart';
import '../data/models/activity.dart';

/// Satu titik data deret waktu (awal periode + total emisi).
class SeriesPoint {
  const SeriesPoint(this.start, this.kg);
  final DateTime start;
  final double kg;
}

/// Periode statistik (FR-08).
enum StatPeriod { harian, mingguan, bulanan }

/// Logika agregasi emisi per hari, minggu, bulan, dan kategori (Anggota 3).
/// Semua fungsi murni (tanpa Firebase) agar mudah diuji dengan unit test.
class AggregationService {
  AggregationService._();

  static double _r(double v) => (v * 1000).roundToDouble() / 1000;

  /// Total emisi per tanggal lokal.
  static Map<DateTime, double> dailyTotals(Iterable<Activity> activities) {
    final map = <DateTime, double>{};
    for (final a in activities) {
      final day = DateX.dateOnly(a.date);
      map[day] = (map[day] ?? 0) + a.emissionKg;
    }
    return map.map((k, v) => MapEntry(k, _r(v)));
  }

  /// Total emisi pada rentang [from]..[to] (tanggal, inklusif).
  static double totalBetween(
    Iterable<Activity> activities,
    DateTime from,
    DateTime to,
  ) {
    final f = DateX.dateOnly(from);
    final t = DateX.dateOnly(to);
    var sum = 0.0;
    for (final a in activities) {
      final d = DateX.dateOnly(a.date);
      if (!d.isBefore(f) && !d.isAfter(t)) sum += a.emissionKg;
    }
    return _r(sum);
  }

  static double totalOn(Iterable<Activity> activities, DateTime day) =>
      totalBetween(activities, day, day);

  /// Total emisi per kategori pada rentang opsional.
  static Map<String, double> byCategory(
    Iterable<Activity> activities, {
    DateTime? from,
    DateTime? to,
  }) {
    final map = {for (final c in ActivityCategory.all) c: 0.0};
    for (final a in activities) {
      final d = DateX.dateOnly(a.date);
      if (from != null && d.isBefore(DateX.dateOnly(from))) continue;
      if (to != null && d.isAfter(DateX.dateOnly(to))) continue;
      map[a.category] = (map[a.category] ?? 0) + a.emissionKg;
    }
    return map.map((k, v) => MapEntry(k, _r(v)));
  }

  /// [n] hari terakhir s.d. [today], urut dari terlama.
  static List<SeriesPoint> lastDays(
    Iterable<Activity> activities,
    int n,
    DateTime today,
  ) {
    final totals = dailyTotals(activities);
    final end = DateX.dateOnly(today);
    return List.generate(n, (i) {
      final day = DateTime(end.year, end.month, end.day - (n - 1 - i));
      return SeriesPoint(day, totals[day] ?? 0);
    });
  }

  /// [n] minggu terakhir (Senin-Minggu) s.d. minggu berjalan.
  static List<SeriesPoint> lastWeeks(
    Iterable<Activity> activities,
    int n,
    DateTime today,
  ) {
    final thisWeek = DateX.startOfWeek(today);
    return List.generate(n, (i) {
      final start = DateTime(
        thisWeek.year,
        thisWeek.month,
        thisWeek.day - 7 * (n - 1 - i),
      );
      final end = DateTime(start.year, start.month, start.day + 6);
      return SeriesPoint(start, totalBetween(activities, start, end));
    });
  }

  /// [n] bulan terakhir s.d. bulan berjalan.
  static List<SeriesPoint> lastMonths(
    Iterable<Activity> activities,
    int n,
    DateTime today,
  ) {
    return List.generate(n, (i) {
      final start = DateTime(today.year, today.month - (n - 1 - i));
      final end = DateTime(start.year, start.month + 1, 0);
      return SeriesPoint(start, totalBetween(activities, start, end));
    });
  }

  static List<SeriesPoint> series(
    Iterable<Activity> activities,
    StatPeriod period,
    DateTime today,
  ) =>
      switch (period) {
        StatPeriod.harian => lastDays(activities, 7, today),
        StatPeriod.mingguan => lastWeeks(activities, 8, today),
        StatPeriod.bulanan => lastMonths(activities, 6, today),
      };

  /// Rentang tanggal yang diwakili deret [period] (untuk perbandingan kategori).
  static DateTime periodStart(StatPeriod period, DateTime today) {
    final s = series(const [], period, today);
    return s.first.start;
  }
}
