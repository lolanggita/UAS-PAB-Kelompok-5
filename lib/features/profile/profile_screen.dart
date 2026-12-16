import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/gamification_provider.dart';
import '../tips/tips_screen.dart';
import 'settings_screen.dart';
import '../gamification/leaderboard_screen.dart';

/// Layar Profil (FR-02) milik Anggota 2.
/// Termasuk koleksi badge (FR-10) dari Anggota 4.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editNickname(BuildContext context, String current) async {
    final result = await _inputDialog(
      context,
      title: 'Ubah nama panggilan',
      label: 'Nama panggilan',
      initial: current,
      validator: Validators.nickname,
    );
    if (result != null && context.mounted) {
      context.read<ProfileProvider>().updateNickname(result);
      showSnack(context, 'Nama panggilan diperbarui');
    }
  }

  Future<void> _editTarget(BuildContext context, double current) async {
    final result = await _inputDialog(
      context,
      title: 'Target emisi harian',
      label: 'Target (kg CO₂e per hari)',
      initial: Fmt.plain(current),
      validator: Validators.dailyTarget,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      helper: 'Mulai dari target bawaan 10 kg, lalu turunkan perlahan '
          'sesuai pola catatanmu agar tetap menantang namun realistis.',
    );
    if (result != null && context.mounted) {
      context
          .read<ProfileProvider>()
          .updateDailyTarget(Validators.parseNumber(result)!);
      showSnack(context, 'Target harian diperbarui');
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final email = context.watch<AuthProvider>().email;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  profile.nickname.isEmpty
                      ? '?'
                      : profile.nickname[0].toUpperCase(),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.nickname,
                        style: Theme.of(context).textTheme.titleLarge),
                    Text(email, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text('⭐ ${profile.totalPoints} poin'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Nama panggilan'),
                  subtitle: Text(profile.nickname),
                  trailing: const Icon(Icons.edit),
                  onTap: () => _editNickname(context, profile.nickname),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Target emisi harian'),
                  subtitle: Text(Fmt.kg(profile.dailyTarget)),
                  trailing: const Icon(Icons.edit),
                  onTap: () => _editTarget(context, profile.dailyTarget),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _BadgeSection(),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lightbulb_outline),
                  title: const Text('Tips ramah lingkungan'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TipsScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.leaderboard_outlined),
                  title: const Text('Papan peringkat'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const LeaderboardScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Pengaturan'),
                  subtitle: const Text('Mode tampilan dan pengingat harian'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }
}

/// Koleksi badge pada Profil (Anggota 4).
class _BadgeSection extends StatelessWidget {
  const _BadgeSection();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GamificationProvider>();
    final scheme = Theme.of(context).colorScheme;
    return SectionCard(
      title: 'Koleksi badge',
      trailing: Text('${game.earnedCount}/${game.badges.length}'),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.85,
        children: [
          for (final b in game.badges)
            Builder(builder: (context) {
              final earned = game.isEarned(b.id);
              final at = game.earnedAt(b.id);
              return Tooltip(
                message: earned
                    ? '${b.description}${at != null ? '\nDiperoleh ${Fmt.dayShort(at)}' : ''}'
                    : 'Terkunci: ${b.description}',
                triggerMode: TooltipTriggerMode.tap,
                child: Opacity(
                  opacity: earned ? 1 : 0.35,
                  child: Container(
                    decoration: BoxDecoration(
                      color: earned
                          ? scheme.secondaryContainer
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(b.icon, style: const TextStyle(fontSize: 32)),
                        const SizedBox(height: 4),
                        Text(
                          b.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

/// Dialog input teks sederhana dengan validasi.
Future<String?> _inputDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String initial,
  required String? Function(String?) validator,
  TextInputType? keyboardType,
  String? helper,
}) {
  final controller = TextEditingController(text: initial);
  final formKey = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          autofocus: true,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            helperText: helper,
            helperMaxLines: 4,
          ),
          validator: validator,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(ctx, controller.text.trim());
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}
