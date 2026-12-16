import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // NFR-04: cache offline Firestore. Data yang sudah dimuat tetap bisa dibaca
    // tanpa koneksi, dan penulisan akan disinkronkan saat online kembali.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    await initializeDateFormatting('id_ID');
    final prefs = await SharedPreferences.getInstance();

    // Notifikasi tidak boleh menghentikan aplikasi bila gagal diinisialisasi.
    try {
      await NotificationService.instance.init();
    } catch (e) {
      debugPrint('Notifikasi gagal diinisialisasi: $e');
    }

    runApp(JejakKarbonApp(prefs: prefs));
  } catch (e, st) {
    // Tampilkan pesan error di layar, bukan layar putih.
    debugPrint('Gagal memulai aplikasi: $e\n$st');
    runApp(StartupErrorApp(error: e));
  }
}

/// Ditampilkan bila inisialisasi gagal (mis. Firebase belum dikonfigurasi).
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Aplikasi gagal dimulai',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SelectableText('$error'),
                const SizedBox(height: 16),
                const Text(
                  'Lihat README.md bagian "Masalah yang sering muncul".',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
