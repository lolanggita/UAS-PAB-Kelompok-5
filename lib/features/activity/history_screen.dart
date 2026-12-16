import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../data/models/activity.dart';
import '../../providers/activity_provider.dart';
import '../../providers/emission_provider.dart';
import 'add_activity_screen.dart';

/// Layar Riwayat (FR-06): daftar per tanggal, geser untuk hapus, ketuk untuk ubah.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final items = provider.filteredActivities;
    final filter = provider.filter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
        actions: [
          IconButton(
            tooltip: 'Filter',
            icon: Badge(
              isLabelVisible: filter.isActive,
              child: const Icon(Icons.filter_list),
            ),
            onPressed: () => _openFilter(context),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (!provider.isLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return EmptyState(
              icon: Icons.error_outline,
              message: provider.error!,
            );
          }
          return Column(
            children: [
              if (provider.pendingCount > 0)
                _PendingBanner(count: provider.pendingCount),
              if (filter.isActive) _ActiveFilterBar(filter: filter),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.inbox_outlined,
                        message:
                            'Belum ada aktivitas.\nKetuk tombol "Catat" untuk menambahkan.',
                      )
                    : _GroupedList(items: items),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openFilter(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<ActivityProvider>(),
        child: const _FilterSheet(),
      ),
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList({required this.items});

  final List<Activity> items;

  @override
  Widget build(BuildContext context) {
    // Kelompokkan per tanggal (items sudah urut terbaru di atas).
    final groups = <DateTime, List<Activity>>{};
    for (final a in items) {
      groups.putIfAbsent(DateX.dateOnly(a.date), () => []).add(a);
    }
    final days = groups.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: days.length,
      itemBuilder: (context, i) {
        final day = days[i];
        final list = groups[day]!;
        final total = list.fold<double>(0, (s, a) => s + a.emissionKg);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      DateX.sameDay(day, DateX.today())
                          ? 'Hari ini'
                          : Fmt.dayLong(day),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    Fmt.kg(total),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
            ),
            for (final a in list) _ActivityTile(activity: a),
          ],
        );
      },
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final Activity activity;

  static IconData iconOf(String c) => switch (c) {
        ActivityCategory.transportasi => Icons.directions_bus,
        ActivityCategory.listrik => Icons.bolt,
        _ => Icons.restaurant,
      };

  Future<bool> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus aktivitas?'),
        content: const Text('Data yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final a = activity;
    final color = AppTheme.categoryColor(a.category);
    final label =
        context.watch<EmissionProvider>().service.factorOf(a.type)?.label ??
            a.type;
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(a.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) async {
        final messenger = ScaffoldMessenger.of(context);
        final error = await context.read<ActivityProvider>().delete(a.id);
        messenger.showSnackBar(
          SnackBar(content: Text(error ?? 'Aktivitas dihapus')),
        );
      },
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(iconOf(a.category), color: color),
        ),
        title: Text(label),
        subtitle: Text(
          [
            '${Fmt.number(a.amount)} ${a.unit}',
            if (a.note.isNotEmpty) a.note,
          ].join(' • '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (a.isPending)
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Tooltip(
                  message: 'Menunggu sinkronisasi',
                  child: Icon(Icons.cloud_upload_outlined, size: 18),
                ),
              ),
            Text(
              Fmt.kg(a.emissionKg),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddActivityScreen(initial: a),
          ),
        ),
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 18, color: scheme.onSecondaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$count aktivitas tersimpan di perangkat dan akan disinkronkan saat online.',
              style: TextStyle(color: scheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveFilterBar extends StatelessWidget {
  const _ActiveFilterBar({required this.filter});

  final ActivityFilter filter;

  @override
  Widget build(BuildContext context) {
    final range = filter.range;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          if (filter.category != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(ActivityCategory.label(filter.category!)),
              ),
            ),
          if (range != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  '${Fmt.dayShort(range.start)} – ${Fmt.dayShort(range.end)}',
                ),
              ),
            ),
          TextButton.icon(
            onPressed: () => context
                .read<ActivityProvider>()
                .setFilter(const ActivityFilter()),
            icon: const Icon(Icons.clear),
            label: const Text('Hapus filter'),
          ),
        ],
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  String? _category;
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    final f = context.read<ActivityProvider>().filter;
    _category = f.category;
    _range = f.range;
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: ActivityProvider.historyDays)),
      lastDate: now,
      initialDateRange: _range,
      helpText: 'Rentang tanggal',
    );
    if (picked != null) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter riwayat',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            const Text('Kategori'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final c in ActivityCategory.all)
                  ChoiceChip(
                    label: Text(ActivityCategory.label(c)),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.date_range),
              title: const Text('Rentang tanggal'),
              subtitle: Text(
                _range == null
                    ? 'Semua tanggal'
                    : '${Fmt.dayShort(_range!.start)} – ${Fmt.dayShort(_range!.end)}',
              ),
              trailing: _range == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _range = null),
                    ),
              onTap: _pickRange,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                context
                    .read<ActivityProvider>()
                    .setFilter(ActivityFilter(category: _category, range: _range));
                Navigator.pop(context);
              },
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }
}
