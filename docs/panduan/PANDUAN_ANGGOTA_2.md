# Panduan Anggota 2 — Akun, Profil, Edukasi + Kerangka Aplikasi

Kebutuhan: **FR-01, FR-02, FR-11, FR-14** · Cabang Git: `develop (dasar proyek), lalu feature/akun-profil`

**Alur kelompok:** Anggota 2 push dasar proyek ke `develop` → Anggota 1, 3, 4 push modul lewat Pull Request → setelah keempatnya di-merge, setiap anggota bisa menjalankan dan menguji aplikasi utuh.

## 1. Prasyarat di laptop

| Kebutuhan | Cara cek |
|---|---|
| Flutter SDK 3.35+ | `flutter --version` (perbarui: `flutter upgrade`) |
| Android Studio + Android SDK | `flutter doctor` → centang hijau di *Android toolchain* |
| Git | `git --version` |
| Akses ke repository GitHub kelompok | Diundang Anggota 2 sebagai *Collaborator* (cek email undangan GitHub) |
| Node.js LTS (hanya bila perlu `flutterfire`/seeder) | `node -v` |

Jalankan `flutter doctor --android-licenses` sekali bila diminta.

## 2. Menyiapkan repository dan push dasar proyek (PERTAMA)

> Kamu **tidak perlu mengulang** setup Firebase, `flutter create`, `flutterfire configure`, atau `patch_android`. Semua itu sudah ada di folder proyek lama yang tadi berhasil jalan di HP. Folder lama itu cukup dijadikan sumber `android/` dan `firebase_options.dart`.

1. **Undang anggota ke repo** (kalau repo privat): GitHub → repo → *Settings → Collaborators → Add people* → masukkan username GitHub Anggota 1, 3, 4.
2. **Clone repo ke folder BARU** (jangan di dalam folder proyek lama):
   ```bash
   cd /c/laragon/www/mobile/FLUTTER/UAS
   git clone <URL-REPO> repo-jejakkarbon
   cd repo-jejakkarbon
   git checkout -b develop
   ```
3. **Salin paket Anggota 2:** ekstrak `JejakKarbon_Anggota2_AkunProfilEdukasi.zip`, lalu salin **isi** folder `jejak_karbon/` (termasuk `.gitignore`) ke `repo-jejakkarbon/`.
4. **Salin hasil konfigurasi dari folder lama** (`/c/laragon/www/mobile/FLUTTER/UAS/jejak_karbon`):
   ```bash
   cp -r ../jejak_karbon/android .
   cp ../jejak_karbon/lib/firebase_options.dart lib/firebase_options.dart
   grep projectId lib/firebase_options.dart     # harus tampil projectId: 'jejakkarbon-kel5'
   ```
   Untuk repo **publik**, jangan commit `lib/firebase_options.dart` dan `android/app/google-services.json`; bagikan lewat grup.
5. **Commit dan push:**
   ```bash
   git add .
   git status          # pastikan tidak ada build/ atau serviceAccountKey.json
   git commit -m "feat(akun-profil): kerangka aplikasi, autentikasi, profil, tips, mode gelap"
   git push -u origin develop
   ```
6. **Kabari anggota lain** bahwa `develop` siap dan bagikan zip paket masing-masing.
7. **Review & merge** Pull Request dari Anggota 1, 3, dan 4 di GitHub (*Pull requests → Files changed → Merge pull request*).
8. Setelah semua di-merge, jalankan dan uji (bagian 3–4), lalu rilis ke `main`:
   ```bash
   git checkout develop && git pull
   git checkout -B main
   git merge develop
   git push -u origin main
   ```

Selama menunggu merge, kamu tetap bisa mencoba aplikasi di folder proyek lama.

## 3. Menjalankan aplikasi

> Baru bisa dilakukan **setelah keempat paket anggota di-merge ke `develop`**. Sebelum itu kode di repo belum lengkap.

1. Ambil kode terbaru:
   ```bash
   git checkout develop
   git pull
   flutter pub get
   ```
   Tidak perlu `flutter create` ataupun `flutterfire configure`: folder `android/` dan `lib/firebase_options.dart` sudah disiapkan Anggota 2 di repo.
2. Sambungkan perangkat, pilih salah satu:
   - **Emulator:** Android Studio → *Device Manager* → buat/jalankan emulator (API 26+).
   - **HP lewat kabel USB:** Setelan → Tentang ponsel → ketuk *Nomor bentukan* 7× → Opsi pengembang → aktifkan **USB debugging** (Xiaomi: juga **Instal melalui USB** dan **USB debugging (Setelan keamanan)**) → colok kabel → **Izinkan**.
   - **HP lewat Wi-Fi (Android 11+, satu jaringan):** Opsi pengembang → *Debugging nirkabel*:
     ```bash
     adb pair <IP>:<port-pop-up-kode>      # sekali, masukkan kode 6 digit
     adb connect <IP>:<port-"Alamat IP & port">
     ```
3. Jalankan:
   ```bash
   flutter devices     # perangkat harus muncul
   flutter run
   ```
   Build pertama 3–10 menit. Di HP Xiaomi, ketuk **Instal** pada pop-up sebelum hitungan mundur habis.
4. Aplikasi berhasil berjalan bila muncul **splash hijau → onboarding/login**. Selama `flutter run` aktif: `r` hot reload, `R` hot restart, `q` berhenti.

## 4. Menguji modulmu

### Unit test (di laptop, HP tidak perlu tersambung)

`test/validators_test.dart` (validasi email, sandi, jumlah, target) dan `test/widget_test.dart`.

```bash
flutter test test/validators_test.dart test/widget_test.dart
flutter test        # semua test kelompok
```

Output yang diharapkan di akhir: `All tests passed!` (semua test: `+99`).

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

Isi kolom *Hasil aktual*, *Perangkat*, dan *Status* di `docs/UJI_BLACKBOX.md`.

## 5. Screenshot yang perlu kamu ambil

Simpan dengan nama persis seperti di bawah ke folder `docs/screenshots/`, lalu commit di cabangmu. Gambar otomatis tampil di README bagian 7 *Hasil output*.

- `docs/screenshots/01_splash.png`
- `docs/screenshots/02_onboarding.png`
- `docs/screenshots/03_daftar.png`
- `docs/screenshots/04_email_terdaftar.png`
- `docs/screenshots/12_tips.png`
- `docs/screenshots/13_mode_gelap.png`
- `docs/screenshots/18_rules_denied.png`

```bash
git checkout -b feature/akun-profil-screenshot
git add docs/screenshots
git commit -m "docs: screenshot hasil uji anggota 2"
git push -u origin feature/akun-profil-screenshot
# lalu buat Pull Request ke develop
```

## 6. Masalah yang sering muncul

| Gejala | Solusi |
|---|---|
| Halaman **"Aplikasi gagal dimulai: Firebase belum dikonfigurasi"** / layar putih | `lib/firebase_options.dart` di repo masih placeholder. Minta Anggota 2 mem-push versi hasil `flutterfire configure`, lalu `git pull` |
| `INSTALL_FAILED_USER_RESTRICTED` (Xiaomi) | Aktifkan *Instal melalui USB*, ketuk **Instal** di pop-up HP |
| `adb: command not found` | `echo 'export PATH="$PATH:/c/Users/<NAMA>/AppData/Local/Android/Sdk/platform-tools"' >> ~/.bashrc && source ~/.bashrc` |
| `adb connect` error 10060/10061 | Port Wi-Fi debugging berubah; pakai port baru di *Alamat IP & port* |
| Error import / kelas tidak ditemukan saat build | Belum semua paket di-merge ke `develop`; tunggu lalu `git pull` |
| Peringatan *Kotlin Gradle Plugin* / *packages have newer versions* | Hanya peringatan, abaikan |

Masalah lain: README bagian 9.

## Berkas milikmu (46 berkas)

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
