import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show DateTimeRange;

import '../core/utils/formatters.dart';
import '../data/models/activity.dart';
import '../data/repositories/activity_repository.dart';

/// Filter riwayat aktivitas (Sprint 4).
class ActivityFilter {
  const ActivityFilter({this.category, this.range});

  final String? category;
  final DateTimeRange? range;

  bool get isActive => category != null || range != null;

  bool matches(Activity a) {
    if (category != null && a.category != category) return false;
    if (range != null) {
      final d = DateX.dateOnly(a.date);
      if (d.isBefore(DateX.dateOnly(range!.start)) ||
          d.isAfter(DateX.dateOnly(range!.end))) {
        return false;
      }
    }
    return true;
  }
}

/// State pencatatan aktivitas (FR-03 s.d. FR-06), milik Anggota 1.
class ActivityProvider extends ChangeNotifier {
  ActivityProvider(this._repo);

  /// Rentang data yang disinkronkan ke perangkat (cukup untuk statistik bulanan).
  static const int historyDays = 400;

  final ActivityRepository _repo;
  StreamSubscription<List<Activity>>? _sub;
  String? _uid;

  List<Activity> _all = const [];

  /// Id yang baru dihapus: disembunyikan segera agar Dismissible tidak
  /// menampilkan item yang sudah digeser sebelum stream diperbarui.
  final Set<String> _removed = {};
  bool _loaded = false;
  String? _error;
  ActivityFilter _filter = const ActivityFilter();

  List<Activity> get allActivities => _all;
  bool get isLoaded => _loaded;
  String? get error => _error;

  ActivityFilter get filter => _filter;

  List<Activity> get filteredActivities =>
      _filter.isActive ? _all.where(_filter.matches).toList() : _all;

  /// Jumlah aktivitas yang masih menunggu sinkronisasi ke server.
  int get pendingCount => _all.where((a) => a.isPending).length;

  void setFilter(ActivityFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _all = const [];
    _removed.clear();
    _loaded = false;
    _error = null;
    if (uid == null) return;

    final from = DateX.today().subtract(const Duration(days: historyDays));
    _sub = _repo.watchSince(uid, from).listen(
      (list) {
        _removed.retainWhere((id) => list.any((a) => a.id == id));
        _all = _removed.isEmpty
            ? list
            : list.where((a) => !_removed.contains(a.id)).toList();
        _loaded = true;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = 'Gagal memuat aktivitas: $e';
        _loaded = true;
        notifyListeners();
      },
    );
  }

  /// Simpan aktivitas baru. Mengembalikan pesan error atau null.
  Future<String?> add(Activity activity) async {
    final uid = _uid;
    if (uid == null) return 'Sesi berakhir, silakan masuk kembali.';
    try {
      await _repo.add(uid, activity);
      return null;
    } catch (e) {
      return 'Gagal menyimpan aktivitas: $e';
    }
  }

  Future<String?> update(Activity activity) async {
    final uid = _uid;
    if (uid == null) return 'Sesi berakhir, silakan masuk kembali.';
    try {
      await _repo.update(uid, activity);
      return null;
    } catch (e) {
      return 'Gagal mengubah aktivitas: $e';
    }
  }

  Future<String?> delete(String activityId) async {
    final uid = _uid;
    if (uid == null) return 'Sesi berakhir, silakan masuk kembali.';
    _removed.add(activityId);
    _all = _all.where((a) => a.id != activityId).toList();
    notifyListeners();
    try {
      await _repo.delete(uid, activityId);
      return null;
    } catch (e) {
      return 'Gagal menghapus aktivitas: $e';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
