import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/repositories/auth_repository.dart';

/// State autentikasi (FR-01). Menyediakan uid untuk semua modul (Tabel VI.2).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo) {
    _sub = _repo.authStateChanges().listen((user) {
      _user = user;
      _initializing = false;
      notifyListeners();
    });
  }

  final AuthRepository _repo;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _initializing = true;
  bool _busy = false;

  User? get user => _user;
  String? get uid => _user?.uid;
  String get email => _user?.email ?? '';
  bool get isInitializing => _initializing;
  bool get isLoggedIn => _user != null;
  bool get isBusy => _busy;

  /// Mengembalikan pesan error (bahasa Indonesia) atau null jika berhasil.
  Future<String?> login(String email, String password) =>
      _run(() => _repo.login(email: email, password: password));

  Future<String?> register(String nickname, String email, String password) =>
      _run(() => _repo.register(
            nickname: nickname,
            email: email,
            password: password,
          ));

  Future<String?> sendPasswordReset(String email) =>
      _run(() => _repo.sendPasswordReset(email));

  Future<void> logout() => _repo.logout();

  Future<String?> _run(Future<void> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return messageFor(e.code);
    } on FirebaseException catch (e) {
      return 'Terjadi kesalahan server (${e.code}). Coba lagi.';
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Pemetaan kode error Firebase Auth ke pesan yang jelas (TC-02, TC-03).
  static String messageFor(String code) => switch (code) {
        'email-already-in-use' =>
          'Email sudah terdaftar. Silakan masuk atau gunakan email lain.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'INVALID_LOGIN_CREDENTIALS' =>
          'Email atau kata sandi salah.',
        'invalid-email' => 'Format email tidak valid.',
        'weak-password' => 'Kata sandi terlalu lemah (minimal 6 karakter).',
        'user-disabled' => 'Akun ini telah dinonaktifkan.',
        'too-many-requests' =>
          'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.',
        'network-request-failed' =>
          'Tidak ada koneksi internet. Periksa jaringanmu.',
        'operation-not-allowed' =>
          'Login email/kata sandi belum diaktifkan di Firebase Console.',
        _ => 'Autentikasi gagal ($code).',
      };

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
