import 'package:flutter_test/flutter_test.dart';
import 'package:jejak_karbon/data/models/activity.dart';
import 'package:jejak_karbon/services/aggregation_service.dart';

Activity _a(String cat, double kg, DateTime date) => Activity(
      id: '${date.toIso8601String()}-$cat-$kg',
      category: cat,
      type: 'x',
      amount: 1,
      unit: 'km',
      emissionKg: kg,
      date: date,
    );

void main() {
  // Rabu, 9 Desember 2026
  final today = DateTime(2026, 12, 9);

  final data = [
    _a('transportasi', 1.5, DateTime(2026, 12, 9, 8)),
    _a('makanan', 2.0, DateTime(2026, 12, 9, 12)),
    _a('listrik', 4.35, DateTime(2026, 12, 8, 20)),
    _a('transportasi', 3.0, DateTime(2026, 12, 3, 7)), // minggu lalu
    _a('makanan', 10.0, DateTime(2026, 11, 20, 12)), // bulan lalu
  ];

  test('dailyTotals menjumlah per tanggal', () {
    final m = AggregationService.dailyTotals(data);
    expect(m[DateTime(2026, 12, 9)], closeTo(3.5, 1e-9));
    expect(m[DateTime(2026, 12, 8)], closeTo(4.35, 1e-9));
  });

  test('totalOn hari ini', () {
    expect(AggregationService.totalOn(data, today), closeTo(3.5, 1e-9));
  });

  test('byCategory pada rentang', () {
    final m = AggregationService.byCategory(
      data,
      from: DateTime(2026, 12, 1),
      to: today,
    );
    expect(m['transportasi'], closeTo(4.5, 1e-9));
    expect(m['makanan'], closeTo(2.0, 1e-9));
    expect(m['listrik'], closeTo(4.35, 1e-9));
  });

  test('lastDays mengembalikan 7 titik berurutan, hari ini terakhir', () {
    final s = AggregationService.lastDays(data, 7, today);
    expect(s.length, 7);
    expect(s.first.start, DateTime(2026, 12, 3));
    expect(s.last.start, today);
    expect(s.first.kg, closeTo(3.0, 1e-9));
    expect(s.last.kg, closeTo(3.5, 1e-9));
  });

  test('lastWeeks: minggu berjalan dimulai Senin 7 Des', () {
    final s = AggregationService.lastWeeks(data, 2, today);
    expect(s.last.start, DateTime(2026, 12, 7));
    expect(s.last.kg, closeTo(7.85, 1e-9));
    expect(s.first.start, DateTime(2026, 11, 30));
    expect(s.first.kg, closeTo(3.0, 1e-9));
  });

  test('lastMonths: Desember dan November', () {
    final s = AggregationService.lastMonths(data, 2, today);
    expect(s.last.start, DateTime(2026, 12));
    expect(s.last.kg, closeTo(10.85, 1e-9));
    expect(s.first.kg, closeTo(10.0, 1e-9));
  });

  test('lastMonths melewati pergantian tahun', () {
    final s = AggregationService.lastMonths(const [], 6, DateTime(2027, 2, 1));
    expect(s.first.start, DateTime(2026, 9));
    expect(s.last.start, DateTime(2027, 2));
  });
}
