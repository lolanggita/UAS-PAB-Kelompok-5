import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../services/notification_service.dart';
import '../../providers/settings_provider.dart';

/// Pengaturan: mode tampilan (FR-14, Anggota 2).
/// Termasuk jam pengingat harian (FR-12/UC-09, Anggota 4).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Tampilan', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto),
                label: Text('Sistem'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode),
                label: Text('Terang'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode),
                label: Text('Gelap'),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          Text('Pengingat', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Pengingat harian'),
                  subtitle: const Text('Notifikasi untuk mencatat aktivitas'),
                  value: settings.reminderEnabled,
                  onChanged: (v) async {
                    final ok = await settings.setReminder(enabled: v);
                    if (!context.mounted) return;
                    if (!ok) {
                      showSnack(
                        context,
                        'Izin notifikasi ditolak. Aktifkan di pengaturan Android.',
                        error: true,
                      );
                    } else if (v) {
                      showSnack(
                        context,
                        'Pengingat aktif setiap hari pukul ${settings.reminderTime.format(context)}',
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: settings.reminderEnabled,
                  leading: const Icon(Icons.schedule),
                  title: const Text('Jam pengingat'),
                  subtitle: Text(settings.reminderTime.format(context)),
                  trailing: const Icon(Icons.edit),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: settings.reminderTime,
                      helpText: 'Pilih jam pengingat',
                    );
                    if (picked == null) return;
                    await settings.setReminder(enabled: true, time: picked);
                    if (!context.mounted) return;
                    showSnack(
                      context,
                      'Pengingat diubah ke pukul ${picked.format(context)}',
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notification_add_outlined),
                  title: const Text('Kirim notifikasi uji'),
                  subtitle: const Text('Untuk memastikan notifikasi berfungsi'),
                  onTap: () async {
                    final granted =
                        await NotificationService.instance.requestPermission();
                    if (granted) {
                      await NotificationService.instance.showTestNotification();
                    } else if (context.mounted) {
                      showSnack(context, 'Izin notifikasi ditolak', error: true);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
