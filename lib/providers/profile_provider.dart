import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/user_profile.dart';
import '../data/repositories/user_repository.dart';

/// Profil pengguna dan target emisi harian (FR-02), milik Anggota 2.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repo);

  final UserRepository _repo;
  StreamSubscription<UserProfile?>? _sub;
  String? _uid;
  UserProfile? _profile;

  UserProfile? get profile => _profile;
  String get nickname => _profile?.nickname ?? 'Pengguna';
  double get dailyTarget =>
      _profile?.dailyTarget ?? UserProfile.defaultDailyTarget;
  int get totalPoints => _profile?.totalPoints ?? 0;

  /// Dipanggil oleh ProxyProvider setiap kali status login berubah.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _profile = null;
    if (uid == null) return;
    _sub = _repo.watch(uid).listen(
      (p) {
        _profile = p;
        notifyListeners();
      },
      onError: (Object e) => debugPrint('Profil gagal dimuat: $e'),
    );
  }

  // Penulisan tidak di-await agar tetap responsif saat offline;
  // cache Firestore langsung memperbarui stream profil.
  void updateNickname(String nickname) {
    final uid = _uid;
    if (uid == null) return;
    _repo.updateNickname(uid, nickname).catchError(
          (Object e) => debugPrint('Gagal ubah nickname: $e'),
        );
  }

  void updateDailyTarget(double target) {
    final uid = _uid;
    if (uid == null) return;
    _repo.updateDailyTarget(uid, target).catchError(
          (Object e) => debugPrint('Gagal ubah target: $e'),
        );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
