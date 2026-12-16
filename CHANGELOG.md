# Changelog JejakKarbon

Format mengikuti rencana sprint pada Tabel VI.3 proposal.

## Sprint 5 — Minggu 15: Pengujian & finalisasi
- **Anggota 1**: perbaikan bug modul pencatatan (keyboard ditutup sebelum validasi/simpan agar pesan tidak tertutup).
- **Anggota 2**: kerangka laporan akhir (`docs/LAPORAN_AKHIR_KERANGKA.md`), README final.
- **Anggota 3**: uji akurasi perhitungan untuk semua faktor emisi (`test/emission_accuracy_test.dart`).
- **Anggota 4**: skenario uji black box TC-01 s.d. TC-13 (`docs/UJI_BLACKBOX.md`), naskah video demo (`docs/NASKAH_DEMO.md`); perbaikan bug progres tantangan & Beranda yang tidak dihitung ulang saat aplikasi dibuka kembali setelah lewat tengah malam.

## Sprint 4 — Minggu 14
- **Anggota 1**: pencatatan offline (penulisan tidak menunggu server, id dokumen dari klien sehingga tidak ada duplikasi), indikator "menunggu sinkronisasi", filter riwayat per kategori dan rentang tanggal.
- **Anggota 2**: penyempurnaan UI, README lengkap (daftar fitur + struktur proyek), pembaruan `PANDUAN.md`.
- **Anggota 3**: halaman Statistik dengan fl_chart (harian 7 hari, mingguan 8 minggu, bulanan 6 bulan, perbandingan kategori, garis batas target).
- **Anggota 4**: notifikasi pengingat harian (flutter_local_notifications + timezone), pengaturan jam pengingat, papan peringkat (koleksi `leaderboard`).

## Sprint 3 — Minggu 13
- **Anggota 1**: Riwayat aktivitas per tanggal, ketuk untuk ubah (emisi dihitung ulang), geser untuk hapus dengan konfirmasi.
- **Anggota 2**: layar Tips dengan filter kategori (koleksi `tips` + tips bawaan), Pengaturan mode tampilan (sistem/terang/gelap).
- **Anggota 3**: `AggregationService` (per hari, minggu, bulan, kategori) + unit test, halaman Beranda.
- **Anggota 4**: badge otomatis (`badges`, `userBadges`), koleksi badge di Profil, poin bonus badge.

## Sprint 2 — Minggu 12
- **Anggota 1**: layar Tambah Aktivitas untuk tiga kategori dengan validasi (kosong, negatif, batas satuan) dan simpan ke `users/{uid}/activities`.
- **Anggota 2**: Profil (nama panggilan, target harian), onboarding 3 slide, navigasi bawah + tombol Catat.
- **Anggota 3**: integrasi `EmissionService` ke form (pratinjau emisi + sumber faktor), faktor emisi dibaca dari Firestore, unit test kalkulator & validator.
- **Anggota 4**: layar Tantangan (ikut, progres, status) dan perhitungan poin (`GamificationEngine` + unit test).

## Sprint 1 — Minggu 11
- **Anggota 1**: skema data `activities` (`lib/data/models/activity.dart`, `docs/SKEMA_DATA.md`), mockup layar pencatatan, Product Backlog (`docs/PRODUCT_BACKLOG.md`).
- **Anggota 2**: setup proyek Flutter & Firebase, tema, kerangka navigasi, login/registrasi/logout, Security Rules awal, `tool/patch_android.dart`.
- **Anggota 3**: tabel faktor emisi bersumber (`docs/FAKTOR_EMISI.md`), kontrak & versi awal `EmissionService.hitung(tipe, jumlah)`.
- **Anggota 4**: riset gamifikasi, skema `challenges` & `badges`, mockup layar tantangan (`docs/GAMIFIKASI.md`, `docs/MOCKUP.md`).
