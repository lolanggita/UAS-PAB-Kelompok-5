# JejakKarbon 🌱

**JejakKarbon** adalah aplikasi mobile Android yang membantu mahasiswa dan masyarakat umum di Indonesia **mencatat, menghitung, dan memantau estimasi jejak karbon** dari aktivitas sehari-hari.

Setiap perjalanan dengan kendaraan bermotor, pemakaian listrik di rumah, dan makanan yang dikonsumsi menghasilkan emisi gas rumah kaca. Namun, kebanyakan orang tidak tahu seberapa besar kontribusinya karena emisi itu tidak terlihat. JejakKarbon menjadikannya terlihat: pengguna cukup memasukkan aktivitasnya, lalu aplikasi menghitung emisinya dalam satuan **kg CO₂e** dan menampilkan perkembangannya dari hari ke hari.

**Bagaimana aplikasi bekerja**

1. Pengguna mencatat aktivitas dalam tiga kategori: **transportasi** (km), **listrik rumah tangga** (kWh), dan **makanan** (porsi).
2. Aplikasi menghitung estimasi emisi dengan rumus:
   ```
   Emisi (kg CO₂e) = Data Aktivitas × Faktor Emisi
   ```
   Faktor emisi dirujuk dari sumber resmi dan dapat diperbarui lewat Firebase Console.
3. Hasilnya tampil di **dashboard** dan **grafik** harian, mingguan, dan bulanan, dibandingkan dengan target emisi harian pengguna.
4. **Tantangan, poin, badge, pengingat harian,** dan **papan peringkat** mendorong pengguna mencatat secara konsisten dan mengurangi emisinya.

**Sasaran:** mendukung **SDG 13** (Penanganan Perubahan Iklim, target 13.3 tentang edukasi dan kesadaran) dan **SDG 12** (Konsumsi dan Produksi yang Bertanggung Jawab, target 12.8 tentang gaya hidup berkelanjutan).

**Batasan:** platform Android 8.0 ke atas, antarmuka berbahasa Indonesia, input manual (tanpa GPS/sensor), backend Firebase paket gratis (Spark). Angka yang dihasilkan adalah **estimasi** untuk edukasi, bukan alat audit atau sertifikasi karbon.

Tugas Besar **Pengembangan Aplikasi Bergerak (BBK4DBB3)** — Kelompok 5, S1 Sistem Informasi, Fakultas Rekayasa Industri, Universitas Telkom.

---

## 1. Struktur proyek

Keterangan: A1–A4 = Anggota 1–4 pemilik berkas/folder.

```
jejak_karbon/
├── lib/
│   ├── main.dart, app.dart        # inisialisasi Firebase & daftar Provider          (A2)
│   ├── firebase_options.dart      # dibuat oleh flutterfire configure                (A2)
│   ├── core/                      # tema, formatter, validator, widget umum          (A2)
│   ├── data/
│   │   ├── models/                # model koleksi Firestore (Tabel IV.1)             (semua)
│   │   ├── repositories/          # akses Firebase per modul                         (semua)
│   │   └── seed/                  # konten bawaan / fallback offline                 (A2, A3, A4)
│   ├── services/                  # logika murni: emisi, agregasi, gamifikasi, notif (A3, A4)
│   ├── providers/                 # state management (Provider)                      (semua)
│   └── features/
│       ├── auth/ onboarding/ shell/ profile/ tips/                                   (A2)
│       ├── activity/                                                                 (A1)
│       ├── dashboard/                                                                (A3)
│       └── gamification/                                                             (A4)
├── test/                          # unit test & widget test
├── tool/patch_android.dart        # penyesuaian folder android/                       (A2)
├── tool/seed/                     # pengisi konten Firestore                          (A2, A3, A4)
├── docs/                          # backlog, skema data, faktor emisi, pengujian, modul per anggota
└── firestore.rules                # Security Rules (NFR-03)                           (A2)
```

---

## 2. Pembagian modul

Setiap anggota memegang satu modul dari antarmuka sampai penyimpanan data (Tabel VI.1 proposal).

| Peran | Modul | Kebutuhan | Folder/berkas utama |
|---|---|---|---|
| Anggota 1 | Pencatatan Aktivitas | FR-03, FR-04, FR-05, FR-06 | `lib/features/activity/`, `activity_*` |
| Anggota 2 | Akun, Profil, Edukasi + kerangka aplikasi | FR-01, FR-02, FR-11, FR-14 | `lib/main.dart`, `lib/app.dart`, `lib/core/`, `lib/features/{auth,onboarding,shell,profile,tips}/`, `firestore.rules` |
| Anggota 3 | Kalkulator Emisi & Dashboard | FR-07, FR-08 | `lib/services/emission_service.dart`, `aggregation_service.dart`, `lib/features/dashboard/` |
| Anggota 4 | Gamifikasi & Notifikasi | FR-09, FR-10, FR-12, FR-13 | `lib/features/gamification/`, `gamification_*`, `notification_service.dart` |

### Data anggota

| No | Nama | NIM | Peran |
|---|---|---|---|
| 1 | Fairuzia Meyla Fatinah | 102022300147 | Anggota 1 |
| 2 | Lola Anggita Citrawilis | 102022300151 | Anggota 2 |
| 3 | Meisya Ayu SashiPramesuari | 102022300245 | Anggota 3 |
| 4 | I Gusti Ngurah Rai Iswarabhawa | 102022300405 | Anggota 4 |

Rincian berkas dan cara uji per modul ada di [`docs/modul/`](docs/modul/). Panduan menjalankan untuk setiap anggota ada di [`docs/panduan/`](docs/panduan/).

---

## 3. Fitur

| Fitur | Kebutuhan | Modul |
|---|---|---|
| Registrasi, login, logout, lupa kata sandi | FR-01 | Anggota 2 |
| Onboarding 3 slide | — | Anggota 2 |
| Profil: nama panggilan & target emisi harian | FR-02 | Anggota 2 |
| Catat transportasi, listrik, makanan + validasi + pratinjau emisi | FR-03/04/05, FR-07 | Anggota 1 & 3 |
| Tantangan hemat karbon + poin | FR-09 | Anggota 4 |
| Riwayat: lihat per tanggal, ketuk untuk ubah, geser untuk hapus | FR-06 | Anggota 1 |
| Beranda: emisi hari ini, progres target, ringkasan 7 hari | FR-08 | Anggota 3 |
| Badge otomatis di Profil | FR-10 | Anggota 4 |
| Tips ramah lingkungan per kategori | FR-11 | Anggota 2 |
| Mode gelap | FR-14 | Anggota 2 |
| Statistik: grafik harian, mingguan, bulanan + perbandingan kategori | FR-08 | Anggota 3 |
| Pencatatan offline + indikator sinkronisasi + filter riwayat | NFR-04 | Anggota 1 |
| Notifikasi pengingat harian | FR-12 | Anggota 4 |
| Papan peringkat (nickname + poin) | FR-13 | Anggota 4 |

---

## 4. Teknologi & prasyarat

**Teknologi:** Flutter (Dart) · Firebase Authentication · Cloud Firestore (offline persistence) · Firestore Security Rules · Provider
· fl_chart · flutter_local_notifications

**Prasyarat di laptop:**

| Kebutuhan | Cek / keterangan |
|---|---|
| Flutter SDK **3.35+** | `flutter --version`, perbarui dengan `flutter upgrade` |
| Android Studio | Android SDK, emulator, Gradle. Jalankan `flutter doctor --android-licenses` sekali |
| Node.js LTS | Untuk Firebase CLI: `node -v` |
| Git | `git --version` |
| Perangkat uji | HP Android **8.0 (API 26)** ke atas, atau emulator |

Pastikan `flutter doctor` sudah centang hijau untuk *Flutter*, *Android toolchain*, dan *Android Studio*.

---

## 5. Cara menjalankan

> Langkah 5.1–5.4 cukup dilakukan **sekali** oleh Anggota 2. Kalau folder `android/` dan `lib/firebase_options.dart` hasil konfigurasi sudah ada di repository, anggota lain cukup `git clone`, lalu langsung ke **5.5**.

### 5.1 Siapkan Firebase Console (sekali per kelompok)

1. <https://console.firebase.google.com> → **Add project** (mis. `jejakkarbon-kel5`), paket **Spark** (gratis).
2. **Security → Authentication → Get started → Sign-in method → Email/Password → Enable → Save**.
3. **Databases & Storage → Firestore → Create database** → edition *Standard* → lokasi `asia-southeast2 (Jakarta)` → *production mode*.
4. Firestore → tab **Rules** → hapus isinya → tempel seluruh isi [`firestore.rules`](firestore.rules) → **Publish**.
5. **Settings → Users and permissions → Add member** → email anggota lain → role **Editor**.

Jangan klik **Add app**. Aplikasi Android didaftarkan otomatis oleh FlutterFire di langkah 5.3.

### 5.2 Buat folder platform Android

Jalankan dari root proyek (folder yang berisi `pubspec.yaml`). Lewati langkah ini kalau folder `android/` sudah ada.

```bash
flutter create --platforms=android --project-name jejak_karbon .
```

Perintah ini hanya menambah folder `android/`, tidak menimpa `lib/` atau `pubspec.yaml`. Package name yang dihasilkan adalah `com.example.jejak_karbon`. **Jangan diubah** setelah langkah 5.3.

### 5.3 Hubungkan ke Firebase

```bash
npm install -g firebase-tools
firebase login                 # akun Google yang punya akses ke project
firebase projects:list         # pastikan project kelompok muncul
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --project=jejakkarbon-kel5 --platforms=android --yes
```

Langkah ini berhasil kalau `lib/firebase_options.dart` berisi `apiKey`, `appId`, dan `projectId`, bukan lagi tulisan *"Firebase belum dikonfigurasi"*.

### 5.4 Sesuaikan konfigurasi Android

```bash
dart run tool/patch_android.dart
```

Skrip ini mengatur `minSdk = 26` (Android 8.0), core library desugaring, izin dan receiver notifikasi, serta nama aplikasi **JejakKarbon**. Aman dijalankan berulang.

### 5.5 Jalankan

```bash
flutter pub get
flutter devices      # HP/emulator harus muncul
flutter run
```

Pilih salah satu perangkat berikut.

**a. Emulator.** Android Studio → **Device Manager → Create device** (API 26 ke atas) → ▶. Setelah emulator menyala, jalankan `flutter run`.

**b. HP lewat kabel USB.**
1. **Setelan → Tentang ponsel →** ketuk **Nomor bentukan** 7× (Xiaomi: *Versi HyperOS/MIUI*).
2. **Opsi pengembang →** aktifkan **USB debugging**. Di Xiaomi, aktifkan juga **Instal melalui USB** dan **USB debugging (Setelan keamanan)**. Keduanya butuh akun Mi dan kartu SIM.
3. Colok kabel data, lalu ketuk **Izinkan** di HP.
4. Jalankan `flutter run`. Di Xiaomi, ketuk **Instal** pada pop-up di HP sebelum hitungan mundur habis.

**c. HP lewat Wi-Fi (Android 11+, satu jaringan dengan laptop).** Bluetooth tidak didukung.

```bash
# sekali saja: Opsi pengembang → Debugging nirkabel → "Sambungkan perangkat dengan kode penyambungan"
adb pair <IP>:<port-di-pop-up>          # lalu masukkan kode 6 digit
# setiap sesi: pakai port di baris "Alamat IP & port" (berbeda dari port pairing)
adb connect <IP>:<port-halaman-utama>
flutter run
```

Kalau `adb` tidak dikenal di Git Bash:
```bash
echo 'export PATH="$PATH:/c/Users/<NAMA>/AppData/Local/Android/Sdk/platform-tools"' >> ~/.bashrc
source ~/.bashrc
```

**d. File APK** (untuk demo atau dibagikan):
```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk → salin ke HP → instal
```

**Perintah selama `flutter run` berjalan:** `r` untuk hot reload, `R` untuk hot restart, `q` untuk berhenti.

### 5.6 (Opsional) Isi konten ke Firestore

Aplikasi sudah membawa faktor emisi, tantangan, badge, dan tips bawaan. Agar konten tersebut bisa diubah admin lewat Console (UC-10), isi koleksinya sekali:

1. Console → **Project settings → Service accounts → Generate new private key** → simpan sebagai `tool/seed/serviceAccountKey.json`. **Jangan di-commit.**
2. Jalankan:
   ```bash
   cd tool/seed && npm install && npm run seed && cd ../..
   ```

Output yang diharapkan:
```
✔ badges: 6 dokumen
✔ challenges: 4 dokumen
✔ emission_factors: 19 dokumen
✔ tips: 13 dokumen
Selesai.
```

---

## 6. Pengujian (testing)

Proposal (VII.1) menetapkan tiga pendekatan: **unit test**, **black box testing**, dan **uji perangkat**.

### 6.1 Unit test & widget test (otomatis, di laptop)

`flutter test` berjalan di laptop memakai mesin uji Flutter. **HP tidak perlu tersambung** dan tidak ada data yang dikirim ke Firebase.

```bash
flutter test                                   # semua test
flutter test test/emission_service_test.dart   # satu file
flutter test --reporter expanded               # tampilkan nama setiap test
```

| File | Pemilik | Yang diuji |
|---|---|---|
| `test/emission_service_test.dart` | Anggota 3 | Rumus emisi, pembulatan, tipe tidak dikenal, jumlah 0/negatif (FR-07, TC-04, TC-05) |
| `test/validators_test.dart` | Anggota 2 | Validasi email, sandi, jumlah, target harian (NFR-07) |
| `test/gamification_engine_test.dart` | Anggota 4 | Progres tantangan, streak, poin, kriteria badge (TC-09, TC-10) |
| `test/aggregation_service_test.dart` | Anggota 3 | Total harian, mingguan, bulanan, per kategori (TC-08) |
| `test/emission_accuracy_test.dart` | Anggota 3 | Semua 19 faktor emisi × 3 nilai + skenario gabungan (kriteria penerimaan VII.3) |
| `test/widget_test.dart` | Anggota 2 | Tampilan kosong, form menolak jumlah negatif (TC-05) |

**Output yang diharapkan** (angka waktu bisa berbeda):
```
00:04 +99: All tests passed!
```
Total 99 test: 9 (emission_service) + 8 (validators) + 7 (aggregation) + 12 (gamification) + 61 (emission_accuracy) + 2 (widget).

Kalau ada yang gagal, output menampilkan `[E]` atau `FAILED` beserta nama test, nilai *Expected*, dan *Actual*. Catat di log bug pada `docs/UJI_BLACKBOX.md`.

### 6.2 Black box testing (manual, di HP)

Skenario lengkap beserta kolom hasil ada di [`docs/UJI_BLACKBOX.md`](docs/UJI_BLACKBOX.md). Jalankan berurutan dengan akun baru:

| ID | Langkah singkat | Hasil yang diharapkan |
|---|---|---|
| TC-01 | Daftar akun baru | Masuk ke Beranda "Halo, <nama>" |
| TC-02 | Keluar → daftar lagi dengan email yang sama | "Email sudah terdaftar. Silakan masuk atau gunakan email lain." |
| TC-03 | Login dengan sandi salah | "Email atau kata sandi salah." |
| TC-04 | + Catat → Sepeda motor → 10 km | **1,13 kg CO₂e** |
| TC-05 | Jumlah kosong / `-5` → Simpan | Pesan validasi, data tidak tersimpan |
| TC-06 | Riwayat → ketuk motor → ubah ke 20 km | **2,26 kg CO₂e**, total Beranda ikut berubah |
| TC-07 | Riwayat → geser kiri → Hapus | Hilang dari riwayat, total berkurang |
| TC-08 | Catat beberapa aktivitas di tanggal berbeda → Statistik | Grafik sesuai data |
| TC-09 | Tantangan → Ikut → catat aktivitas di bawah batas | Progres +1 hari |
| TC-10 | Catat aktivitas pertama → Profil | Badge **Langkah Pertama** 🌱 terbuka |
| TC-11 | Pengaturan → aktifkan pengingat 2–3 menit ke depan | Notifikasi muncul (Xiaomi bisa terlambat beberapa menit) |
| TC-12 | Mode pesawat → catat → online lagi | Tampil dengan ikon ☁️, lalu tersinkron tanpa duplikasi |
| TC-13 | Console → Firestore → Rules → **Develop & Test**: `get /users/<uid-B>` dengan auth uid A | **Simulated read denied** |

### 6.3 Uji perangkat

Uji di minimal tiga perangkat/emulator dengan versi Android berbeda (mis. Android 8.0, 11, dan 13+). Catat tampilan, kecepatan, dan kestabilan di tabel `docs/UJI_BLACKBOX.md`.

### 6.4 Kriteria lulus (VII.3)

- [ ] Semua kasus uji fitur *Must* (TC-01–TC-08, TC-12, TC-13) **Pass**
- [ ] `flutter test` → `All tests passed!`
- [ ] Tidak ada force close atau data hilang
- [ ] Hasil emisi sesuai rumus dan faktor emisi di [`docs/FAKTOR_EMISI.md`](docs/FAKTOR_EMISI.md)
- [ ] Berjalan di seluruh perangkat uji

---

## 7. Hasil output

Simpan screenshot hasil uji di folder [`docs/screenshots/`](docs/screenshots/) dengan nama berkas sesuai kolom kedua. Gambar akan tampil otomatis di tabel ini setelah berkasnya di-push.

| Nama fitur | Bukti screenshot | Penjelasan layar yang tampil |
|---|---|---|
| Splash | <img src="docs/screenshots/01_splash.png" width="180" alt="Splash"> | Latar hijau dengan ikon daun dan tulisan "JejakKarbon" saat aplikasi memeriksa status login. |
| Onboarding | <img src="docs/screenshots/02_onboarding.png" width="180" alt="Onboarding"> | Tiga slide pengantar: *Catat aktivitas harian*, *Lihat estimasi emisimu*, *Tantang dirimu*; tombol Lewati/Lanjut/Mulai. |
| Registrasi | <img src="docs/screenshots/03_daftar.png" width="180" alt="Registrasi"> | Form nama panggilan, email, kata sandi, dan ulangi kata sandi. Berhasil → langsung masuk ke Beranda (TC-01). |
| Validasi akun | <img src="docs/screenshots/04_email_terdaftar.png" width="180" alt="Validasi akun"> | Pesan "Email sudah terdaftar…" (TC-02) dan "Email atau kata sandi salah." (TC-03). |
| Tambah aktivitas | <img src="docs/screenshots/05_tambah_motor.png" width="180" alt="Tambah aktivitas"> | Pilihan kategori, jenis, jumlah + satuan, tanggal, catatan, dan kartu **Pratinjau emisi**. Contoh: Sepeda motor 10 km → **1,13 kg CO₂e** (10 × 0,113), lengkap dengan faktor & sumbernya (TC-04). |
| Validasi input | <img src="docs/screenshots/06_validasi.png" width="180" alt="Validasi input"> | Jumlah kosong/0/negatif/terlalu besar ditolak dengan pesan merah di bawah kolom; data tidak tersimpan (TC-05). |
| Riwayat | <img src="docs/screenshots/07_riwayat.png" width="180" alt="Riwayat"> | Aktivitas dikelompokkan per tanggal dengan total harian. Ketuk untuk ubah (10 → 20 km menjadi **2,26 kg**, TC-06), geser kiri untuk hapus (TC-07). |
| Beranda (dashboard) | <img src="docs/screenshots/08_beranda.png" width="180" alt="Beranda (dashboard)"> | Emisi hari ini, bilah progres terhadap target harian (merah bila melebihi), rincian per kategori, ringkasan 7 hari, dan jumlah poin. |
| Statistik | <img src="docs/screenshots/09_statistik.png" width="180" alt="Statistik"> | Grafik batang Harian (7 hari) / Mingguan (8 minggu) / Bulanan (6 bulan) dengan garis batas target merah putus-putus, serta diagram lingkaran perbandingan kategori (TC-08). |
| Tantangan | <img src="docs/screenshots/10_tantangan.png" width="180" alt="Tantangan"> | Total poin, daftar tantangan dengan durasi, batas emisi per hari, poin hadiah, tombol Ikut, bilah progres, dan status Berjalan/Selesai/Gagal (TC-09). |
| Badge & profil | <img src="docs/screenshots/11_badge.png" width="180" alt="Badge & profil"> | Nama, email, poin, target harian, dan koleksi badge (terbuka berwarna, terkunci pudar). Hari pertama mencatat ≤ target → badge Langkah Pertama 🌱 + Hari Hemat 💚, total **45 poin** (TC-10). |
| Tips | <img src="docs/screenshots/12_tips.png" width="180" alt="Tips"> | Kartu tips ramah lingkungan yang bisa difilter per kategori; tetap tampil saat offline. |
| Pengaturan & mode gelap | <img src="docs/screenshots/13_mode_gelap.png" width="180" alt="Pengaturan & mode gelap"> | Pilihan tampilan Sistem/Terang/Gelap, pengingat harian + jam, dan tombol kirim notifikasi uji. |
| Notifikasi pengingat | <img src="docs/screenshots/14_notifikasi.png" width="180" alt="Notifikasi pengingat"> | Notifikasi "Sudah catat jejak karbonmu hari ini? 🌱" muncul pada jam yang dipilih (TC-11). |
| Mode offline | <img src="docs/screenshots/15_offline.png" width="180" alt="Mode offline"> | Aktivitas yang dicatat saat offline langsung tampil dengan ikon ☁️ dan banner "akan disinkronkan"; setelah online tersimpan ke Firestore satu kali (TC-12). |
| Papan peringkat | <img src="docs/screenshots/16_leaderboard.png" width="180" alt="Papan peringkat"> | Daftar nickname dan poin, urut tertinggi, medali 🥇🥈🥉, baris akun sendiri disorot "(kamu)". |
| Data di Firestore | <img src="docs/screenshots/17_firestore_data.png" width="180" alt="Data di Firestore"> | Firebase Console menampilkan `users/{uid}` (nickname, dailyTarget, totalPoints) dan `users/{uid}/activities` (category, type, amount, unit, emissionKg, date). |
| Keamanan data | <img src="docs/screenshots/18_rules_denied.png" width="180" alt="Keamanan data"> | Rules Playground: membaca data pengguna lain menghasilkan **Simulated read denied** (TC-13). |
| Unit test | <img src="docs/screenshots/19_flutter_test.png" width="180" alt="Unit test"> | Terminal `flutter test` diakhiri `All tests passed!`. |

---

## 8. Alur kerja Git

| Cabang | Fungsi |
|---|---|
| `main` | Versi stabil per akhir sprint |
| `develop` | Integrasi semua modul |
| `feature/akun-profil` | Anggota 2 |
| `feature/pencatatan` | Anggota 1 |
| `feature/kalkulator-dashboard` | Anggota 3 |
| `feature/gamifikasi-notifikasi` | Anggota 4 |

```bash
git checkout develop && git pull
git checkout -b feature/pencatatan        # sesuai modul
# ubah kode → flutter test
git add . && git commit -m "feat(pencatatan): filter riwayat per kategori"
git push -u origin feature/pencatatan
# buka Pull Request ke develop di GitHub → review → merge
```

**Jangan di-commit:** `tool/seed/serviceAccountKey.json`, `build/`, `.dart_tool/` (sudah ada di `.gitignore`).

---

## 9. Masalah yang sering muncul

| Gejala | Penyebab & solusi |
|---|---|
| `flutterfire: command not found` | Folder Pub belum masuk PATH. Pakai `dart pub global run flutterfire_cli:flutterfire configure ...` (5.3) |
| Layar putih, atau halaman **"Aplikasi gagal dimulai: Firebase belum dikonfigurasi"** | `lib/firebase_options.dart` masih placeholder. Ulangi 5.3 dan pastikan ada pesan *generated successfully* |
| `INSTALL_FAILED_USER_RESTRICTED` (Xiaomi) | Aktifkan **Instal melalui USB**, lalu ketuk **Instal** di pop-up HP |
| `adb: command not found` | Tambahkan folder `platform-tools` ke PATH (5.5c) |
| `adb connect` error 10060/10061 | Port Wi-Fi debugging berubah. Lihat port baru di **Alamat IP & port**. Pairing ulang hanya bila laptop tidak ada di daftar perangkat |
| `Lost connection to device` | Layar HP terkunci atau Wi-Fi putus. Buka layar, lalu `adb connect` lagi |
| `operation-not-allowed` saat daftar | Email/Password belum diaktifkan (5.1 no. 2) |
| `PERMISSION_DENIED` / data tidak muncul | Rules belum di-*Publish* (5.1 no. 4) |
| `No matching client found for package name` | Package name berubah setelah konfigurasi. Ulangi 5.3 |
| `minSdkVersion ... cannot be smaller` / `requires core library desugaring` | `dart run tool/patch_android.dart`, lalu `flutter clean` |
| Peringatan *Kotlin Gradle Plugin (KGP)* / *28 packages have newer versions* | Hanya peringatan, aman diabaikan |
| Notifikasi tidak muncul | Izinkan notifikasi, matikan penghemat baterai untuk aplikasi, coba **Kirim notifikasi uji** |
