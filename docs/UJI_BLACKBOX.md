# Skenario Uji Black Box (Sprint 5)

Penanggung jawab: **Anggota 4** (Koordinator QA), dibantu semua anggota. Mengacu Tabel VII.1. Isi kolom *Hasil aktual*, *Perangkat*, dan *Status* saat pengujian, lalu lampirkan tangkapan layar di laporan.

Perangkat uji minimal (VII.2): Android 8.0, Android 11, Android 13+ dan emulator.

| ID | Skenario | Langkah | Hasil yang diharapkan | Hasil aktual | Perangkat | Status |
|---|---|---|---|---|---|---|
| TC-01 | Registrasi dengan data valid | Daftar → isi nama, email baru, sandi ≥ 6 → Daftar | Akun terbuat, masuk ke Beranda, dokumen `users/{uid}` ada di Firestore | | | |
| TC-02 | Registrasi email yang sudah terdaftar | Daftar memakai email TC-01 | Muncul "Email sudah terdaftar. Silakan masuk atau gunakan email lain." | | | |
| TC-03 | Login kata sandi salah | Login email benar + sandi salah | Ditolak, muncul "Email atau kata sandi salah." | | | |
| TC-04 | Catat transportasi valid | + Catat → Transportasi → Sepeda motor → 10 km → Simpan | Tersimpan; emisi 1,13 kg (10 × 0,113); muncul di Riwayat & Beranda | | | |
| TC-05 | Jumlah kosong / negatif | + Catat → kosongkan jumlah / isi -5 → Simpan | Pesan validasi tampil, data tidak tersimpan | | | |
| TC-06 | Ubah aktivitas | Riwayat → ketuk aktivitas TC-04 → ubah 10 → 20 km → Simpan | Emisi menjadi 2,26 kg; total Beranda ikut berubah | | | |
| TC-07 | Hapus aktivitas | Riwayat → geser kiri → Hapus | Hilang dari Riwayat; total emisi berkurang | | | |
| TC-08 | Dashboard & statistik | Catat beberapa aktivitas berbeda hari → buka Beranda & Statistik (Harian/Mingguan/Bulanan) | Angka & grafik sesuai data tersimpan; pie sesuai porsi kategori | | | |
| TC-09 | Tantangan | Tantangan → Ikut "Tiga Hari Rendah Emisi" → catat aktivitas di bawah batas | Progres bertambah 1/3 per hari berhasil | | | |
| TC-10 | Badge | Catat aktivitas pertama | Badge "Langkah Pertama" terbuka di Profil, poin +20 | | | |
| TC-11 | Pengingat harian | Profil → Pengaturan → aktifkan pengingat → set jam 2 menit ke depan | Notifikasi muncul pada jam tersebut | | | |
| TC-12 | Offline lalu online | Mode pesawat → catat aktivitas → cek Riwayat (ikon awan) → matikan mode pesawat | Data tampil saat offline; setelah online tersinkron ke Firestore, tidak ada duplikasi | | | |
| TC-13 | Akses data pengguna lain | Firebase Console → Firestore → **Rules Playground**: simulasikan `get` ke `/users/<uid-B>` dengan auth uid A | Ditolak (Simulated read denied) | | | |

## Uji otomatis pendukung

```bash
flutter test
```

| Berkas | Cakupan |
|---|---|
| `test/emission_service_test.dart` | Rumus emisi, validasi tipe & jumlah (FR-07, TC-04, TC-05) |
| `test/emission_accuracy_test.dart` | Semua faktor emisi bawaan × beberapa jumlah (kriteria penerimaan VII.3) |
| `test/aggregation_service_test.dart` | Agregasi harian/mingguan/bulanan/kategori (TC-08) |
| `test/gamification_engine_test.dart` | Progres tantangan, streak, poin, kriteria badge (TC-09, TC-10) |
| `test/validators_test.dart`, `test/widget_test.dart` | Validasi input (NFR-07, TC-05) |

## Kriteria penerimaan (VII.3)

- [ ] Semua kasus uji fitur *Must* (TC-01–TC-08, TC-12, TC-13) Pass.
- [ ] Tidak ada bug kritis (force close / data hilang) pada versi akhir.
- [ ] `flutter test` lulus seluruhnya.
- [ ] Aplikasi berjalan di seluruh perangkat uji.

## Log bug

| No | Tanggal | Modul | Deskripsi | Langkah reproduksi | PIC | Status |
|---|---|---|---|---|---|---|
| 1 | | Pencatatan | Pesan validasi tertutup keyboard saat menekan Simpan | Isi jumlah kosong, tekan Simpan dengan keyboard terbuka | Anggota 1 | Diperbaiki (Sprint 5) |
| 2 | | Gamifikasi | Hari terlewat tidak langsung membuat tantangan gagal sampai ada aktivitas baru | Ikut tantangan, tidak membuka aplikasi sehari, buka lagi | Anggota 4 | Diperbaiki (Sprint 5) |
