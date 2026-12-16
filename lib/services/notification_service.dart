import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Notifikasi pengingat harian (FR-12) milik Anggota 4.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _dailyReminderId = 1001;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(_guessIndonesianLocation());

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    _ready = true;
  }

  /// Zona waktu ditebak dari offset perangkat (WIB/WITA/WIT), cukup untuk
  /// target pengguna di Indonesia tanpa paket tambahan.
  tz.Location _guessIndonesianLocation() {
    final offset = DateTime.now().timeZoneOffset.inHours;
    final name = switch (offset) {
      8 => 'Asia/Makassar',
      9 => 'Asia/Jayapura',
      _ => 'Asia/Jakarta',
    };
    return tz.getLocation(name);
  }

  /// Minta izin notifikasi (wajib di Android 13+). Mengembalikan true bila diizinkan.
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  /// Jadwalkan pengingat setiap hari pada jam [time].
  Future<void> scheduleDailyReminder(TimeOfDay time) async {
    await init();
    await _plugin.cancel(_dailyReminderId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'pengingat_harian',
        'Pengingat Harian',
        channelDescription: 'Pengingat untuk mencatat aktivitas harian',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.zonedSchedule(
      _dailyReminderId,
      'Sudah catat jejak karbonmu hari ini? 🌱',
      'Luangkan 1 menit untuk mencatat perjalanan, listrik, dan makananmu.',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async {
    await init();
    await _plugin.cancel(_dailyReminderId);
  }

  /// Notifikasi langsung untuk menguji izin dan channel (dipakai di Pengaturan).
  Future<void> showTestNotification() async {
    await init();
    await _plugin.show(
      9999,
      'Notifikasi JejakKarbon aktif',
      'Pengingat harian akan muncul pada jam yang kamu pilih.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'pengingat_harian',
          'Pengingat Harian',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
