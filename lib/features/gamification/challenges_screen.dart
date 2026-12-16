import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../data/models/gamification_models.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/profile_provider.dart';
import 'leaderboard_screen.dart';

/// Layar Tantangan (FR-09) milik Anggota 4: daftar, progres, tombol ikut.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GamificationProvider>();
    final target = context.watch<ProfileProvider>().dailyTarget;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tantangan'),
        actions: [
          IconButton(
            tooltip: 'Papan peringkat',
            icon: const Icon(Icons.leaderboard_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            color: scheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.stars, size: 40, color: scheme.onTertiaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${game.totalPoints} poin',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(color: scheme.onTertiaryContainer),
                        ),
                        Text(
                          '${game.completedChallengeCount} tantangan selesai • '
                          '+5 poin per hari mencatat',
                          style: TextStyle(color: scheme.onTertiaryContainer),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Batas emisi dihitung dari target harianmu (${Fmt.kg(target)}).',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          for (final c in game.challenges)
            _ChallengeCard(
              challenge: c,
              userChallenge: game.userChallengeOf(c.id),
              dailyTarget: target,
            ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.challenge,
    required this.userChallenge,
    required this.dailyTarget,
  });

  final Challenge challenge;
  final UserChallenge? userChallenge;
  final double dailyTarget;

  @override
  Widget build(BuildContext context) {
    final c = challenge;
    final uc = userChallenge;
    final scheme = Theme.of(context).colorScheme;
    final limit = dailyTarget * (1 - c.targetReductionPct / 100);

    Color statusColor(String s) => switch (s) {
          ChallengeStatus.completed => Colors.green,
          ChallengeStatus.failed => scheme.error,
          _ => scheme.primary,
        };

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(c.title,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                if (uc != null)
                  Chip(
                    label: Text(ChallengeStatus.label(uc.status)),
                    labelStyle: TextStyle(color: statusColor(uc.status)),
                    side: BorderSide(color: statusColor(uc.status)),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(c.description),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                _Info(Icons.timer_outlined, '${c.durationDays} hari'),
                _Info(Icons.trending_down, 'Maks. ${Fmt.kg(limit)}/hari'),
                _Info(Icons.stars_outlined, '+${c.points} poin'),
              ],
            ),
            if (uc != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: uc.progress,
                  minHeight: 8,
                  color: statusColor(uc.status),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(uc.progress * c.durationDays).round()} / ${c.durationDays} hari berhasil • '
                'mulai ${Fmt.dayShort(uc.startDate)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: _actionButton(context, uc),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context, UserChallenge? uc) {
    void join() {
      context.read<GamificationProvider>().joinChallenge(challenge.id);
      showSnack(context, 'Kamu mengikuti "${challenge.title}". Semangat!');
    }

    if (uc == null) {
      return FilledButton.tonalIcon(
        onPressed: join,
        icon: const Icon(Icons.flag),
        label: const Text('Ikut'),
      );
    }
    if (uc.status == ChallengeStatus.active) {
      return const Text('Catat aktivitas setiap hari ✨');
    }
    return OutlinedButton.icon(
      onPressed: join,
      icon: const Icon(Icons.replay),
      label: const Text('Ulangi'),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 4),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
