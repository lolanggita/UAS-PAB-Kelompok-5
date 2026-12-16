# Modul Anggota 2 — Akun, Profil, Edukasi + Kerangka Aplikasi

| | |
|---|---|
| Peran | Anggota 2 |
| Kebutuhan fungsional | FR-01, FR-02, FR-11, FR-14 |
| Cabang Git | `develop (dasar proyek), lalu feature/akun-profil` |

## Tanggung jawab

Kerangka aplikasi (inisialisasi Firebase, tema, navigasi bawah, daftar Provider), registrasi/login/logout/lupa sandi, onboarding, profil & target harian, tips per kategori, mode gelap, Security Rules, skrip `patch_android.dart`, README, dan laporan.

## Berkas milik modul ini

- `.gitignore`
- `CHANGELOG.md`
- `PANDUAN.md`
- `README.md`
- `analysis_options.yaml`
- `docs/LAPORAN_AKHIR_KERANGKA.md`
- `docs/modul/ANGGOTA_2_AKUN_PROFIL_EDUKASI.md`
- `docs/panduan/PANDUAN_ANGGOTA_2.md`
- `docs/screenshots/README.md`
- `docs/sprint/SPRINT_1.md`
- `docs/sprint/SPRINT_2.md`
- `docs/sprint/SPRINT_3.md`
- `docs/sprint/SPRINT_4.md`
- `docs/sprint/SPRINT_5.md`
- `firestore.rules`
- `lib/app.dart`
- `lib/core/theme/app_theme.dart`
- `lib/core/utils/formatters.dart`
- `lib/core/utils/validators.dart`
- `lib/core/widgets/common.dart`
- `lib/data/models/tip.dart`
- `lib/data/models/user_profile.dart`
- `lib/data/repositories/auth_repository.dart`
- `lib/data/repositories/tip_repository.dart`
- `lib/data/repositories/user_repository.dart`
- `lib/data/seed/default_tips.dart`
- `lib/features/auth/auth_gate.dart`
- `lib/features/auth/login_screen.dart`
- `lib/features/auth/register_screen.dart`
- `lib/features/onboarding/onboarding_screen.dart`
- `lib/features/profile/profile_screen.dart`
- `lib/features/profile/settings_screen.dart`
- `lib/features/shell/home_shell.dart`
- `lib/features/tips/tips_screen.dart`
- `lib/firebase_options.dart`
- `lib/main.dart`
- `lib/providers/auth_provider.dart`
- `lib/providers/profile_provider.dart`
- `lib/providers/settings_provider.dart`
- `pubspec.yaml`
- `test/validators_test.dart`
- `test/widget_test.dart`
- `tool/patch_android.dart`
- `tool/seed/data/tips.json`
- `tool/seed/package.json`
- `tool/seed/seed.mjs`

## Keterkaitan dengan modul lain

- **Memakai:** Tidak bergantung pada modul lain untuk autentikasi; `app.dart` dan `home_shell.dart` merangkai layar milik semua anggota sehingga aplikasi utuh baru bisa di-build setelah keempat paket digabung.
- **Dipakai oleh:** `AuthProvider.uid` dan `ProfileProvider` dipakai semua modul (Tabel VI.2).

## Cara menguji modul ini

> Jalankan setelah keempat paket anggota digabung di `develop` (lihat README bagian 5 untuk setup).

### Unit test (di laptop, HP tidak perlu tersambung)

`test/validators_test.dart` (validasi email, sandi, jumlah, target) dan `test/widget_test.dart`.

```bash
flutter test test/validators_test.dart test/widget_test.dart
```

Output yang diharapkan di akhir: `All tests passed!`

### Uji manual di HP (black box)

| ID | Langkah | Hasil yang diharapkan |
|---|---|---|
| TC-01 | Daftar dengan nama, email baru, sandi ≥ 6 | Masuk ke Beranda; muncul di Authentication → Users dan dokumen `users/{uid}` |
| TC-02 | Keluar → daftar lagi dengan email yang sama | "Email sudah terdaftar. Silakan masuk atau gunakan email lain." |
| TC-03 | Login dengan sandi salah | "Email atau kata sandi salah." |
| TC-13 | Rules Playground: `get /users/<uid-B>` dengan auth uid A | **Simulated read denied** |
| — | Profil → ubah nama panggilan & target harian | Tersimpan, Beranda memakai target baru |
| — | Profil → Tips → pilih kategori | Tips terfilter; tetap tampil saat offline |
| — | Pengaturan → Gelap | Seluruh aplikasi berganti tema dan tetap setelah dibuka ulang |

Catat hasil aktual dan status di `docs/UJI_BLACKBOX.md`, simpan screenshot di `docs/screenshots/`.
