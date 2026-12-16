import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../data/models/activity.dart';
import '../../providers/activity_provider.dart';
import '../../providers/profile_provider.dart';
import '../../services/aggregation_service.dart';
import '../tips/tips_screen.dart';

/// Beranda / Dashboard (FR-08) milik Anggota 3:
/// total emisi hari ini, progres terhadap target, ringkasan mingguan.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});

  /// Pindah tab di HomeShell (2 = Statistik).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final activityProvider = context.watch<ActivityProvider>();
    final profile = context.watch<ProfileProvider>();
    final activities = activityProvider.allActivities;
    final today = DateX.today();

    final todayTotal = AggregationService.totalOn(activities, today);
    final todayByCat =
        AggregationService.byCategory(activities, from: today, to: today);
    final last7 = AggregationService.lastDays(activities, 7, today);
    final weekTotal = AggregationService.totalBetween(
      activities,
      DateX.startOfWeek(today),
      today,
    );
    final avg7 = last7.fold<double>(0, (s, p) => s + p.kg) / 7;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, ${profile.nickname} 👋'),
            Text(
              Fmt.dayLong(today),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: const Icon(Icons.stars, size: 18),
              label: Text('${profile.totalPoints} poin'),
            ),
          ),
        ],
      ),
      body: !activityProvider.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _TodayCard(
                  total: todayTotal,
                  target: profile.dailyTarget,
                  byCategory: todayByCat,
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Ringkasan 7 hari terakhir',
                  trailing: TextButton(
                    onPressed: () => onNavigate(2),
                    child: const Text('Statistik'),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _Metric(
                              label: 'Minggu ini',
                              value: Fmt.kg(weekTotal),
                            ),
                          ),
                          Expanded(
                            child: _Metric(
                              label: 'Rata-rata/hari',
                              value: Fmt.kg(avg7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _MiniBars(points: last7, target: profile.dailyTarget),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.lightbulb_outline),
                    title: const Text('Tips ramah lingkungan'),
                    subtitle:
                        const Text('Ide sederhana untuk mengurangi emisimu'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const TipsScreen()),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.total,
    required this.target,
    required this.byCategory,
  });

  final double total;
  final double target;
  final Map<String, double> byCategory;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = target <= 0 ? 0.0 : total / target;
    final over = ratio > 1;
    final barColor = over ? scheme.error : scheme.primary;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emisi hari ini',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 4),
            Text(
              Fmt.kg(total),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0),
                minHeight: 10,
                color: barColor,
                backgroundColor: scheme.surface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              over
                  ? 'Melebihi target ${Fmt.kg(target)} (${(ratio * 100).round()}%)'
                  : '${(ratio * 100).round()}% dari target harian ${Fmt.kg(target)}',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            const Divider(height: 24),
            for (final c in ActivityCategory.all)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.circle,
                        size: 10, color: AppTheme.categoryColor(c)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ActivityCategory.label(c),
                        style: TextStyle(color: scheme.onPrimaryContainer),
                      ),
                    ),
                    Text(
                      Fmt.kg(byCategory[c] ?? 0),
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

/// Grafik batang sederhana tanpa library (grafik lengkap ada di Statistik).
class _MiniBars extends StatelessWidget {
  const _MiniBars({required this.points, required this.target});

  final List<SeriesPoint> points;
  final double target;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxKg = points.fold<double>(target, (m, p) => p.kg > m ? p.kg : m);
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final p in points)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FractionallySizedBox(
                        heightFactor: maxKg <= 0 ? 0 : (p.kg / maxKg),
                        child: Container(
                          decoration: BoxDecoration(
                            color: p.kg > target
                                ? scheme.error
                                : scheme.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.weekday(p.start),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
