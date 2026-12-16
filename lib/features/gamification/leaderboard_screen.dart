import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../data/models/gamification_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/gamification_provider.dart';

/// Papan peringkat (FR-13, opsional) berdasarkan totalPoints.
/// Hanya menampilkan nickname (Batasan Pengembangan I.5).
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late final Stream<List<LeaderboardEntry>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<GamificationProvider>().watchLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    final myUid = context.watch<AuthProvider>().uid;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Papan Peringkat')),
      body: StreamBuilder<List<LeaderboardEntry>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              message: 'Gagal memuat papan peringkat.\n${snap.error}',
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.leaderboard_outlined,
              message: 'Belum ada data peringkat.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (context, i) {
              final e = list[i];
              final isMe = e.uid == myUid;
              final medal = switch (i) {
                0 => '🥇',
                1 => '🥈',
                2 => '🥉',
                _ => null,
              };
              return Card(
                color: isMe ? scheme.primaryContainer : null,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(medal ?? '${i + 1}'),
                  ),
                  title: Text(isMe ? '${e.nickname} (kamu)' : e.nickname),
                  trailing: Text(
                    '${e.totalPoints} poin',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
