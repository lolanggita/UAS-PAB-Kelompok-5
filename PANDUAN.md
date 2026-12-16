# Panduan Menjalankan JejakKarbon & Menghubungkan ke Repository

Panduan ini ditulis untuk Windows + Git Bash + VS Code/Android Studio, tetapi langkahnya sama di macOS/Linux.

---

## Bagian A — Menjalankan aplikasi

### A1. Prasyarat (sekali saja)

| Kebutuhan | Keterangan |
|---|---|
| Flutter SDK **3.35 atau lebih baru** | cek dengan `flutter --version`; perbarui dengan `flutter upgrade` |
| Android Studio | untuk Android SDK, emulator (API 26 / Android 8.0 ke atas), dan Gradle |
| VS Code + ekstensi *Flutter* & *Dart* | opsional, bisa juga langsung di Android Studio |
| Git | sudah ada bila memakai Git Bash |
| Node.js LTS | untuk Firebase CLI (dibutuhkan FlutterFire) dan seeder data |
| Akun Google | untuk Firebase Console |

Pastikan semua tanda di `flutter doctor` sudah centang hijau untuk **Flutter**, **Android toolchain**, dan **Android Studio**. Bila ada lisensi yang belum disetujui: `flutter doctor --android-licenses`.

### A2. Siapkan folder proyek

1. Ekstrak zip (mis. `JejakKarbon_Final.zip`). Di dalamnya ada folder `jejak_karbon/`.
2. Buka Git Bash di dalam folder `jejak_karbon/` (klik kanan → *Open Git Bash here*).
3. Buat folder platform Android (zip sengaja tidak menyertakan `android/` agar cocok dengan versi Flutter di laptop masing-masing):

   ```bash
   flutter create --platforms=android --org id.ac.telkomuniversity --project-name jejak_karbon .
   ```

   Perintah ini **tidak menimpa** file yang sudah ada (`lib/`, `pubspec.yaml`, `test/`), hanya menambah `android/` dan file pendukung.

### A3. Buat proyek Firebase (cukup satu orang, biasanya Anggota 2)

1. Buka <https://console.firebase.google.com> → **Add project** → beri nama, mis. `jejakkarbon-kel5` (Google Analytics boleh dimatikan).
2. **Build → Authentication → Get started → Sign-in method → Email/Password → Enable → Save.**
3. **Build → Firestore Database → Create database** → pilih lokasi `asia-southeast2 (Jakarta)` → mode *production*.
4. Di Firestore, buka tab **Rules**, hapus isinya, tempel seluruh isi file `firestore.rules` dari proyek ini, lalu **Publish**.
5. **Project settings → Users and permissions → Add member**: undang email anggota lain sebagai *Editor* agar semua bisa menjalankan `flutterfire configure`.

### A4. Hubungkan aplikasi ke Firebase (setiap anggota di laptop masing-masing)

```bash
npm install -g firebase-tools        # Firebase CLI
firebase login                       # login dengan akun Google yang punya akses proyek
dart pub global activate flutterfire_cli
flutterfire configure --project=<id-proyek-firebase> --platforms=android
```

- `<id-proyek-firebase>` terlihat di Firebase Console → Project settings (mis. `jejakkarbon-kel5`).
- Perintah ini menimpa `lib/firebase_options.dart` dan membuat `android/app/google-services.json`.
- Jika muncul `flutterfire: command not found`, tambahkan folder berikut ke PATH Windows lalu buka ulang Git Bash: `%LOCALAPPDATA%\Pub\Cache\bin`.

### A5. Sesuaikan konfigurasi Android

```bash
dart run tool/patch_android.dart
```

Skrip ini mengatur `minSdk = 26` (Android 8.0), mengaktifkan *core library desugaring* (wajib untuk notifikasi), menambah izin & receiver notifikasi di `AndroidManifest.xml`, dan mengganti nama aplikasi menjadi **JejakKarbon**. Aman dijalankan berulang.

### A6. Jalankan

```bash
flutter pub get
flutter run
```

Pilih emulator atau HP Android (aktifkan *USB debugging*). Build pertama bisa memakan waktu 3–10 menit.

Alur uji cepat: daftar akun → isi onboarding → **+ Catat** (mis. Sepeda motor 10 km = 1,13 kg CO₂e) → lihat Beranda, Riwayat, Statistik → ikut tantangan → cek badge di Profil.

### A7. (Opsional) Isi konten ke Firestore

Aplikasi sudah membawa faktor emisi, tantangan, badge, dan tips bawaan, jadi tetap berjalan tanpa langkah ini. Agar konten bisa dikelola admin lewat Firebase Console (UC-10), isi koleksinya sekali:

1. Firebase Console → **Project settings → Service accounts → Generate new private key**. Simpan file sebagai `tool/seed/serviceAccountKey.json` (**jangan di-commit**, sudah ada di `.gitignore`).
2. Jalankan:

   ```bash
   cd tool/seed
   npm install
   npm run seed
   cd ../..
   ```

Setelah itu, ubah nilai faktor emisi atau tambah tantangan/badge/tips langsung di Firestore; aplikasi memakai data terbaru secara otomatis.

### A8. Menjalankan pengujian

```bash
flutter test
```

### A9. Masalah yang sering muncul

| Gejala | Solusi |
|---|---|
| Layar merah *"Firebase belum dikonfigurasi"* | Langkah A4 belum dijalankan (`lib/firebase_options.dart` masih placeholder). |
| `operation-not-allowed` saat daftar | Email/Password belum diaktifkan (A3 no. 2). |
| `PERMISSION_DENIED` / data tidak muncul | Rules belum di-*publish* (A3 no. 4) atau belum login. |
| `minSdkVersion 21 cannot be smaller than version 23` | Jalankan `dart run tool/patch_android.dart`. |
| `Dependency ... requires core library desugaring` | Jalankan `dart run tool/patch_android.dart`, lalu `flutter clean`. |
| Error versi NDK saat build | Salin versi NDK yang diminta pesan error ke `android/app/build.gradle.kts`, mis. `ndkVersion = "27.0.12077973"`. |
| Notifikasi tidak muncul | Izinkan notifikasi saat diminta; di HP tertentu matikan *battery optimization* untuk aplikasi; coba tombol **Kirim notifikasi uji** di Pengaturan. |
| `flutter pub get` gagal karena versi paket | Pastikan Flutter ≥ 3.35 (`flutter upgrade`). |

---

## Bagian B — Menghubungkan ke repository GitHub yang sudah ada

Ganti `<URL-REPO>` dengan alamat repo kelompok, mis. `https://github.com/<akun>/<nama-repo>.git`.

### B1. Struktur cabang (sesuai Tabel VI.5, mitigasi risiko no. 3)

| Cabang | Fungsi |
|---|---|
| `main` | versi stabil per akhir sprint (diberi tag `sprint-1` … `sprint-5`) |
| `develop` | tempat integrasi semua modul |
| `feature/akun-profil` | Anggota 2 |
| `feature/pencatatan` | Anggota 1 |
| `feature/kalkulator-dashboard` | Anggota 3 |
| `feature/gamifikasi-notifikasi` | Anggota 4 |

### B2. Kasus 1 — Repo masih kosong / hanya berisi README

```bash
git clone <URL-REPO>
cd <nama-repo>
git checkout -b develop
```

Salin **seluruh isi** folder `jejak_karbon/` dari zip ke dalam folder repo (termasuk file tersembunyi `.gitignore`). Bila README lama bentrok, pilih timpa. Lalu:

```bash
git add .
git commit -m "chore: inisialisasi proyek JejakKarbon"
git push -u origin develop
```

Folder `android/` hasil langkah A2 boleh ikut di-commit agar anggota lain tidak perlu `flutter create` lagi.

### B3. Kasus 2 — Repo sudah berisi proyek Flutter

1. `git clone <URL-REPO>` lalu `git checkout develop` (atau buat: `git checkout -b develop`).
2. Salin dan **timpa** dari zip: `lib/`, `test/`, `tool/`, `docs/`, `pubspec.yaml`, `analysis_options.yaml`, `firestore.rules`, `README.md`, `PANDUAN.md`, `CHANGELOG.md`, `.gitignore`.
3. **Jangan** hapus folder `android/` yang sudah ada; cukup jalankan `dart run tool/patch_android.dart`.
4. Biarkan `name: jejak_karbon` di `pubspec.yaml` (test memakai `package:jejak_karbon/...`). Nama ini tidak mengubah applicationId Android.
5. Jalankan `flutter pub get && flutter test`, lalu commit dan push seperti Kasus 1.

### B4. Mengunggah riwayat per sprint (memakai zip Sprint 1–5)

Setiap zip sprint bersifat **kumulatif** (Sprint 2 = Sprint 1 + pekerjaan Sprint 2, dan seterusnya) dan tidak ada file yang dihapus antarsprint. Jadi riwayat commit bisa dibangun dengan menimpa isi repo secara berurutan:

```bash
git checkout develop

# Sprint 1: salin isi jejak_karbon/ dari JejakKarbon_Sprint1.zip ke repo (timpa)
git add .
git commit -m "Sprint 1: setup, autentikasi, skema data, faktor emisi"
git push
git checkout main && git merge develop && git tag sprint-1 && git push origin main --tags
git checkout develop

# Sprint 2: salin isi dari JejakKarbon_Sprint2.zip (timpa), lalu
git add .
git commit -m "Sprint 2: pencatatan, profil, onboarding, tantangan & poin"
# ... ulangi pola yang sama sampai Sprint 5
```

Pesan commit yang disarankan untuk tiap sprint ada di file `SPRINT_NOTES.md` di dalam masing-masing zip.

Cara cepat menyalin isi zip lewat terminal (bila perintah `unzip` tersedia di Git Bash):

```bash
unzip -o ../JejakKarbon_Sprint2.zip -d /tmp/jk2 && cp -r /tmp/jk2/jejak_karbon/. .
```

Atau lewat PowerShell: `Expand-Archive ..\JejakKarbon_Sprint2.zip -DestinationPath $env:TEMP\jk2 -Force` lalu salin isi folder `jejak_karbon` ke repo. Cara paling mudah tetap ekstrak lewat File Explorer lalu *copy–paste* dan pilih *Replace*.

### B5. Alur kerja harian tiap anggota

```bash
git checkout develop && git pull
git checkout -b feature/pencatatan          # sesuai modul
# ... ubah kode, jalankan flutter test ...
git add .
git commit -m "feat(pencatatan): filter riwayat per kategori"
git push -u origin feature/pencatatan
```

Buka **Pull Request** `feature/...` → `develop` di GitHub, minta review minimal satu anggota, lalu *merge*. Di akhir sprint, Scrum Master menggabungkan `develop` → `main` dan memberi tag.

### B6. Apa yang boleh dan tidak boleh di-commit

| File | Commit? |
|---|---|
| `lib/firebase_options.dart`, `android/app/google-services.json` | Boleh untuk repo privat kelompok (bukan kunci rahasia; data dilindungi Security Rules). Untuk repo publik, tambahkan ke `.gitignore` dan bagikan lewat grup. |
| `tool/seed/serviceAccountKey.json` | **Tidak pernah** (kunci admin penuh). |
| `build/`, `.dart_tool/`, `android/.gradle/`, `local.properties` | Tidak (sudah di `.gitignore`). |
