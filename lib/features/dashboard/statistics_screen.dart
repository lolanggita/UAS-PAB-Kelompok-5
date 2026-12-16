import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../data/models/activity.dart';
import '../../providers/activity_provider.dart';
import '../../providers/profile_provider.dart';
import '../../services/aggregation_service.dart';

/// Halaman Statistik (FR-08) milik Anggota 3: grafik harian, mingguan,
/// bulanan, serta perbandingan kategori (fl_chart).
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  StatPeriod _period = StatPeriod.harian;

  String _labelFor(SeriesPoint p) => switch (_period) {
        StatPeriod.harian => Fmt.weekday(p.start),
        StatPeriod.mingguan => Fmt.dayShort(p.start),
        StatPeriod.bulanan => Fmt.month(p.start),
      };

  String get _periodTitle => switch (_period) {
        StatPeriod.harian => '7 hari terakhir',
        StatPeriod.mingguan => '8 minggu terakhir',
        StatPeriod.bulanan => '6 bulan terakhir',
      };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final target = context.watch<ProfileProvider>().dailyTarget;
    final activities = provider.allActivities;
    final today = DateX.today();

    final series = AggregationService.series(activities, _period, today);
    final from = series.first.start;
    final byCat =
        AggregationService.byCategory(activities, from: from, to: today);
    final total = byCat.values.fold<double>(0, (s, v) => s + v);
    final avg = total / series.length;

    // Garis acuan target sesuai periode.
    final refLine = switch (_period) {
      StatPeriod.harian => target,
      StatPeriod.mingguan => target * 7,
      StatPeriod.bulanan => target * 30,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Emisi')),
      body: !provider.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<StatPeriod>(
                  segments: const [
                    ButtonSegment(
                        value: StatPeriod.harian, label: Text('Harian')),
                    ButtonSegment(
                        value: StatPeriod.mingguan, label: Text('Mingguan')),
                    ButtonSegment(
                        value: StatPeriod.bulanan, label: Text('Bulanan')),
                  ],
                  selected: {_period},
                  onSelectionChanged: (s) => setState(() => _period = s.first),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: 'Total emisi • $_periodTitle',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Fmt.kg(total)}  (rata-rata ${Fmt.kg(avg)} per ${_period == StatPeriod.harian ? 'hari' : _period == StatPeriod.mingguan ? 'minggu' : 'bulan'})',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 220,
                        child: _EmissionBarChart(
                          series: series,
                          labelFor: _labelFor,
                          reference: refLine,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 16,
                            height: 2,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Batas target (${Fmt.kg(refLine)})',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Perbandingan kategori • $_periodTitle',
                  child: total <= 0
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text('Belum ada data pada periode ini.'),
                          ),
                        )
                      : Row(
                          children: [
                            SizedBox(
                              width: 140,
                              height: 140,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 32,
                                  sections: [
                                    for (final c in ActivityCategory.all)
                                      if ((byCat[c] ?? 0) > 0)
                                        PieChartSectionData(
                                          value: byCat[c]!,
                                          color: AppTheme.categoryColor(c),
                                          radius: 36,
                                          title:
                                              '${((byCat[c]! / total) * 100).round()}%',
                                          titleStyle: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final c in ActivityCategory.all)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4),
                                      child: Row(
                                        children: [
                                          Icon(Icons.circle,
                                              size: 12,
                                              color: AppTheme.categoryColor(c)),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                                ActivityCategory.label(c)),
                                          ),
                                          Text(Fmt.kg(byCat[c] ?? 0)),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}

class _EmissionBarChart extends StatelessWidget {
  const _EmissionBarChart({
    required this.series,
    required this.labelFor,
    required this.reference,
  });

  final List<SeriesPoint> series;
  final String Function(SeriesPoint) labelFor;
  final double reference;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxKg =
        series.fold<double>(reference, (m, p) => p.kg > m ? p.kg : m);
    final maxY = maxKg <= 0 ? 1.0 : maxKg * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        minY: 0,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: reference,
              color: scheme.error,
              strokeWidth: 1.5,
              dashArray: [6, 4],
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: maxY / 4,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  value.toStringAsFixed(value < 10 ? 1 : 0),
                  style: const TextStyle(fontSize: 10),
                  textAlign: TextAlign.right,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= series.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    labelFor(series[i]),
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < series.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: series[i].kg,
                  width: 14,
                  color: series[i].kg > reference
                      ? scheme.error
                      : scheme.primary,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
