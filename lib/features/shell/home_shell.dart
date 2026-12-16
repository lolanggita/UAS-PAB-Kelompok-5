import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/gamification_provider.dart';

import '../activity/add_activity_screen.dart';
import '../gamification/challenges_screen.dart';
import '../profile/profile_screen.dart';
import '../activity/history_screen.dart';
import '../dashboard/home_screen.dart';
import '../dashboard/statistics_screen.dart';

/// Kerangka aplikasi dengan navigasi bawah (Anggota 2).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Perbaikan Sprint 5: saat aplikasi dibuka kembali (mis. keesokan hari),
  /// Beranda dan progres tantangan dihitung ulang dengan tanggal terbaru.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<GamificationProvider>().refresh();
      setState(() {});
    }
  }

  void _goTo(int index) => setState(() => _index = index);

  void _openAddActivity() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddActivityScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onNavigate: _goTo),
      const HistoryScreen(),
      const StatisticsScreen(),
      const ChallengesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: _index <= 1
          ? FloatingActionButton.extended(
              heroTag: 'fab-catat',
              onPressed: _openAddActivity,
              icon: const Icon(Icons.add),
              label: const Text('Catat'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Tantangan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
