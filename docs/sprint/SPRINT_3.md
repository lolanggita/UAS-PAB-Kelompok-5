# Catatan Sprint 3 (Minggu 13)

Isi zip ini adalah **kondisi proyek di akhir Sprint 3** (kumulatif: semua pekerjaan Sprint 1 s.d. 3).

## Pekerjaan sprint ini (Tabel VI.3)

| Anggota | Hasil |
|---|---|
| Anggota 1 | Riwayat aktivitas: lihat per tanggal, ketuk untuk ubah, geser untuk hapus |
| Anggota 2 | Layar Tips terfilter kategori, Pengaturan mode tampilan |
| Anggota 3 | AggregationService + unit test, halaman Beranda |
| Anggota 4 | Badge otomatis + koleksi badge di Profil |

## Yang bisa diuji/didemokan

Riwayat (ubah/hapus), Beranda (emisi hari ini, progres target, 7 hari), Tips, mode gelap, badge di Profil. Statistik masih placeholder (Sprint 4).

## Pesan commit yang disarankan

```
Sprint 3: riwayat CRUD, beranda, tips, mode gelap, badge
```

Cara menjalankan dan mengunggah ke repository: lihat PANDUAN.md.

## File baru pada sprint ini

- `lib/data/models/tip.dart`
- `lib/data/repositories/tip_repository.dart`
- `lib/data/seed/default_tips.dart`
- `lib/features/activity/history_screen.dart`
- `lib/features/dashboard/home_screen.dart`
- `lib/features/profile/settings_screen.dart`
- `lib/features/tips/tips_screen.dart`
- `lib/providers/settings_provider.dart`
- `lib/services/aggregation_service.dart`
- `test/aggregation_service_test.dart`
- `tool/seed/data/tips.json`

File lain yang sudah ada juga diperbarui; lihat CHANGELOG.md.
