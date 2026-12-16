# Modul Anggota 1 — Pencatatan Aktivitas

| | |
|---|---|
| Peran | Anggota 1 (Product Owner) |
| Kebutuhan fungsional | FR-03, FR-04, FR-05, FR-06 |
| Cabang Git | `feature/pencatatan_aktivitas` |

## Tanggung jawab

Product Backlog, mockup, skema data, pencatatan aktivitas harian (transportasi, listrik, makanan) dengan pratinjau emisi otomatis, riwayat aktivitas per tanggal, ubah dan hapus aktivitas, filter kategori/rentang tanggal, serta dukungan pencatatan offline (sinkronisasi Firestore otomatis).

## Berkas milik modul ini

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

## Keterkaitan dengan modul lain

- **Memakai:** `AuthProvider.uid` (Anggota 2), utilitas `AppTheme`, `Fmt`, `Validators`, dan `common.dart` (Anggota 2), serta `EmissionProvider` dan `EmissionFactor` untuk pratinjau dan perhitungan emisi (Anggota 3).
- **Dipakai oleh:** `HomeShell` dan `JejakKarbonApp` (Anggota 2), `ActivityRepository.fetchRange` dan `ActivityProvider.allActivities` untuk Beranda/Statistik (Anggota 3), serta `GamificationProvider` untuk evaluasi tantangan, poin, dan badge (Anggota 4).

## Cara menguji modul ini

> Jalankan setelah keempat paket anggota digabung di cabang utama (lihat README bagian 5 untuk setup).

### Unit test (di laptop, HP tidak perlu tersambung)

Logika validasi jumlah input diuji di `test/validators_test.dart` dan `test/widget_test.dart` (TC-05).

```bash
flutter test test/validators_test.dart test/widget_test.dart
```

Output yang diharapkan di akhir: `All tests passed!`

### Uji manual di HP (black box)

| ID | Langkah | Hasil yang diharapkan |
|---|---|---|
| TC-04 | + Catat → Transportasi → Sepeda motor → 10 km → Simpan | Pratinjau & riwayat **1,13 kg CO₂e**; dokumen baru di `users/{uid}/activities` |
| TC-05 | Jumlah kosong, `0`, `-5`, atau `5000` km → Simpan | Pesan validasi tampil, tidak ada dokumen baru |
| TC-06 | Riwayat → ketuk aktivitas → ubah 10 → 20 km | **2,26 kg CO₂e**, `emissionKg` di Firestore ikut berubah |
| TC-07 | Riwayat → geser kiri → Hapus | Hilang dari riwayat & Firestore, total Beranda berkurang |
| TC-12 | Mode pesawat → catat → online lagi | Langsung tampil dengan ikon ☁️ + banner, lalu tersinkron satu kali |
| — | Riwayat → ikon filter → pilih kategori / rentang tanggal | Daftar hanya berisi aktivitas yang cocok, muncul chip "Hapus filter" |

Catat hasil aktual dan status di `docs/UJI_BLACKBOX.md`, simpan screenshot di `docs/screenshots/`.
