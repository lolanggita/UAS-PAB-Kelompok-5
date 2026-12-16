# Panduan Anggota 1 — Pencatatan Aktivitas

Kebutuhan: **FR-03, FR-04, FR-05, FR-06** · Cabang Git: `feature/pencatatan`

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
   git checkout -b feature/pencatatan
   ```
3. Ekstrak `JejakKarbon_Anggota1_Pencatatan.zip`, lalu salin **isi** folder `jejak_karbon/` ke folder repo (pilih *Replace* bila ditanya). Paket ini hanya berisi berkas milikmu, jadi tidak ada berkas anggota lain yang tertimpa.
4. Commit dan push:
   ```bash
   git add .
   git status
   git commit -m "feat(pencatatan): modul Pencatatan Aktivitas"
   git push -u origin feature/pencatatan
   ```
5. Di GitHub: **Compare & pull request** → base `develop` ← compare `feature/pencatatan` → tulis ringkasan → **Create pull request**. Minta Anggota 2 (atau anggota lain) me-review dan **Merge**.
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

Modul ini tidak punya unit test sendiri; logika validasinya diuji di `test/validators_test.dart` dan `test/widget_test.dart` (TC-05).

```bash
flutter test test/validators_test.dart test/widget_test.dart
flutter test        # semua test kelompok
```

Output yang diharapkan di akhir: `All tests passed!` (semua test: `+99`).

### Uji manual di HP (black box)

| ID | Langkah | Hasil yang diharapkan |
|---|---|---|
| TC-04 | + Catat → Transportasi → Sepeda motor → 10 km → Simpan | Pratinjau & riwayat **1,13 kg CO₂e**; dokumen baru di `users/{uid}/activities` |
| TC-05 | Jumlah kosong, `0`, `-5`, atau `5000` km → Simpan | Pesan validasi tampil, tidak ada dokumen baru |
| TC-06 | Riwayat → ketuk aktivitas → ubah 10 → 20 km | **2,26 kg CO₂e**, `emissionKg` di Firestore ikut berubah |
| TC-07 | Riwayat → geser kiri → Hapus | Hilang dari riwayat & Firestore, total Beranda berkurang |
| TC-12 | Mode pesawat → catat → online lagi | Langsung tampil dengan ikon ☁️ + banner, lalu tersinkron satu kali |
| — | Riwayat → ikon filter → pilih kategori / rentang tanggal | Daftar hanya berisi aktivitas yang cocok, muncul chip "Hapus filter" |

Isi kolom *Hasil aktual*, *Perangkat*, dan *Status* di `docs/UJI_BLACKBOX.md`.

## 5. Screenshot yang perlu kamu ambil

Simpan dengan nama persis seperti di bawah ke folder `docs/screenshots/`, lalu commit di cabangmu. Gambar otomatis tampil di README bagian 6 *Hasil output*.

- `docs/screenshots/05_tambah_motor.png`
- `docs/screenshots/06_validasi.png`
- `docs/screenshots/07_riwayat.png`
- `docs/screenshots/15_offline.png`
- `docs/screenshots/17_firestore_data.png`

```bash
git checkout -b feature/pencatatan-screenshot
git add docs/screenshots
git commit -m "docs: screenshot hasil uji anggota 1"
git push -u origin feature/pencatatan-screenshot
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

## Berkas milikmu (10 berkas)

- `docs/MOCKUP.md`
- `docs/PRODUCT_BACKLOG.md`
- `docs/SKEMA_DATA.md`
- `docs/modul/ANGGOTA_1_PENCATATAN.md`
- `docs/panduan/PANDUAN_ANGGOTA_1.md`
- `lib/data/models/activity.dart`
- `lib/data/repositories/activity_repository.dart`
- `lib/features/activity/add_activity_screen.dart`
- `lib/features/activity/history_screen.dart`
- `lib/providers/activity_provider.dart`
