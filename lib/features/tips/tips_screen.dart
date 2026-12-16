import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/models/activity.dart';
import '../../data/models/tip.dart';
import '../../data/repositories/tip_repository.dart';
import '../../data/seed/default_tips.dart';

/// Tips ramah lingkungan terfilter per kategori (FR-11), milik Anggota 2.
class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  final _stream = TipRepository().watchAll();
  String? _category;

  static const _categories = [...ActivityCategory.all, 'umum'];

  static String _label(String c) =>
      c == 'umum' ? 'Umum' : ActivityCategory.label(c);

  static IconData _icon(String c) => switch (c) {
        ActivityCategory.transportasi => Icons.directions_bus,
        ActivityCategory.listrik => Icons.bolt,
        ActivityCategory.makanan => Icons.restaurant,
        _ => Icons.eco,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tips Ramah Lingkungan')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Semua'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in _categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(_icon(c), size: 18),
                      label: Text(_label(c)),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Tip>>(
              stream: _stream,
              builder: (context, snap) {
                // Saat offline/eror tetap tampilkan tips bawaan.
                final all = snap.data ?? defaultTips;
                final tips = _category == null
                    ? all
                    : all.where((t) => t.category == _category).toList();
                if (tips.isEmpty) {
                  return const EmptyState(
                    icon: Icons.lightbulb_outline,
                    message: 'Belum ada tips untuk kategori ini.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: tips.length,
                  itemBuilder: (context, i) {
                    final t = tips[i];
                    final color = AppTheme.categoryColor(t.category);
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.15),
                          child: Icon(_icon(t.category), color: color),
                        ),
                        title: Text(
                          t.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(t.content),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
