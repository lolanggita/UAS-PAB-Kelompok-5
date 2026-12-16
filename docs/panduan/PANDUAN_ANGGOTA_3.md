# Panduan Anggota 3 — Kalkulator Emisi & Dashboard

Kebutuhan: **FR-07, FR-08** · Cabang Git: `feature/kalkulator-dashboard`

**Alur kelompok:** Anggota 2 push dasar proyek ke `develop` → Anggota 1, 3, 4 push modul lewat Pull Request → setelah keempatnya di-merge, setiap anggota bisa menjalankan dan menguji aplikasi utuh.

## 1. Prasyarat di laptop

| Kebutuhan | Cara cek |
|---|---|
| Flutter SDK 3.35+ | `flutter --version` (perbarui: `flutter upgrade`) |
| Android Studio + Android SDK | `flutter doctor` → centang hijau di *Android toolchain* |
| Git | `git --version` |
| Akses ke repository GitHub kelompok | Diundang Anggota 2 sebagai *Collaborator* (cek email undangan GitHub) |

Jalankan `flutter doctor --android-licenses` sekali bila diminta.

## 2. Push modulmu

1. Tunggu kabar dari Anggota 2 bahwa cabang `develop` sudah berisi dasar proyek.
2. Clone repo dan buat cabang fitur:
   ```bash
   git clone <URL-REPO> repo-jejakkarbon     # lewati bila sudah pernah clone
   cd repo-jejakkarbon
   git checkout develop
   git pull
   git checkout -b feature/kalkulator-dashboard
   ```
3. Ekstrak `JejakKarbon_Anggota3_KalkulatorDashboard.zip`, lalu salin **isi** folder `jejak_karbon/` ke folder repo (pilih *Replace* bila ditanya). Paket ini hanya berisi berkas milikmu, jadi tidak ada berkas anggota lain yang tertimpa.
4. Commit dan push:
   ```bash
   git add .
   git status
   git commit -m "feat(kalkulator-dashboard): modul Kalkulator Emisi & Dashboard"
   git push -u origin feature/kalkulator-dashboard
   ```
5. Di GitHub: **Compare & pull request** → base `develop` ← compare `feature/kalkulator-dashboard` → tulis ringkasan → **Create pull request**. Minta Anggota 2 (atau anggota lain) me-review dan **Merge**.
6. Setelah merge, kembali ke `develop`:
   ```bash
   git checkout develop
   git pull
   ```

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

`test/emission_service_test.dart` (9 test), `test/aggregation_service_test.dart` (7 test), `test/emission_accuracy_test.dart` (61 test).

```bash
flutter test test/emission_service_test.dart test/aggregation_service_test.dart test/emission_accuracy_test.dart
flutter test        # semua test kelompok
```

Output yang diharapkan di akhir: `All tests passed!` (semua test: `+99`).

### Uji manual di HP (black box)

| ID | Langkah | Hasil yang diharapkan |
|---|---|---|
| TC-04 | Catat Sepeda motor 10 km | Pratinjau **1,13 kg CO₂e** + faktor 0,113 & sumber |
| — | Catat Listrik PLN 5 kWh dan Daging sapi 2 porsi | **4,35 kg** dan **19,9 kg CO₂e** |
| TC-08 | Catat di beberapa tanggal berbeda → Beranda & Statistik | Total hari ini, progres target, batang 7 hari, grafik Harian/Mingguan/Bulanan dan diagram kategori sesuai data |
| — | Ubah nilai faktor `motor` di Firestore Console → catat ulang | Pratinjau memakai nilai baru (faktor dari Firestore) |

Isi kolom *Hasil aktual*, *Perangkat*, dan *Status* di `docs/UJI_BLACKBOX.md`.

## 5. Screenshot yang perlu kamu ambil

Simpan dengan nama persis seperti di bawah ke folder `docs/screenshots/`, lalu commit di cabangmu. Gambar otomatis tampil di README bagian 6 *Hasil output*.

- `docs/screenshots/08_beranda.png`
- `docs/screenshots/09_statistik.png`

```bash
git checkout -b feature/kalkulator-dashboard-screenshot
git add docs/screenshots
git commit -m "docs: screenshot hasil uji anggota 3"
git push -u origin feature/kalkulator-dashboard-screenshot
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

## Berkas milikmu (15 berkas)

- `docs/FAKTOR_EMISI.md`
- `docs/modul/ANGGOTA_3_KALKULATOR_DASHBOARD.md`
- `docs/panduan/PANDUAN_ANGGOTA_3.md`
- `lib/data/models/emission_factor.dart`
- `lib/data/repositories/emission_factor_repository.dart`
- `lib/data/seed/default_emission_factors.dart`
- `lib/features/dashboard/home_screen.dart`
- `lib/features/dashboard/statistics_screen.dart`
- `lib/providers/emission_provider.dart`
- `lib/services/aggregation_service.dart`
- `lib/services/emission_service.dart`
- `test/aggregation_service_test.dart`
- `test/emission_accuracy_test.dart`
- `test/emission_service_test.dart`
- `tool/seed/data/emission_factors.json`
