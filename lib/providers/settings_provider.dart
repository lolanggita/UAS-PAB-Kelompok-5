import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';

/// Pengaturan lokal perangkat: mode tampilan (FR-14)
/// dan jam pengingat harian (FR-12, UC-09)
/// disimpan di SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs) {
    final mode = _prefs.getString(_kTheme);
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == mode,
      orElse: () => ThemeMode.system,
    );
    _reminderEnabled = _prefs.getBool(_kReminderOn) ?? false;
    final minutes = _prefs.getInt(_kReminderMinutes) ?? (19 * 60);
    _reminderTime = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  static const _kTheme = 'theme_mode';
  static const _kReminderOn = 'reminder_enabled';
  static const _kReminderMinutes = 'reminder_minutes';

  final SharedPreferences _prefs;
  late ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_kTheme, mode.name);
  }

  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;

  bool get reminderEnabled => _reminderEnabled;
  TimeOfDay get reminderTime => _reminderTime;

  /// Aktifkan/ubah pengingat. Mengembalikan false bila izin notifikasi ditolak.
  Future<bool> setReminder({required bool enabled, TimeOfDay? time}) async {
    final t = time ?? _reminderTime;
    if (enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return false;
      await NotificationService.instance.scheduleDailyReminder(t);
    } else {
      await NotificationService.instance.cancelDailyReminder();
    }
    _reminderEnabled = enabled;
    _reminderTime = t;
    notifyListeners();
    await _prefs.setBool(_kReminderOn, enabled);
    await _prefs.setInt(_kReminderMinutes, t.hour * 60 + t.minute);
    return true;
  }
}
