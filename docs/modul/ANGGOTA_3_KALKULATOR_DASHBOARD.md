# Modul Anggota 3 — Kalkulator Emisi & Dashboard

| | |
|---|---|
| Peran | Anggota 3 |
| Kebutuhan fungsional | FR-07, FR-08 |
| Cabang Git | `feature/kalkulator-dashboard` |

## Tanggung jawab

`EmissionService.hitung(tipe, jumlah)` (emisi = jumlah × faktor), faktor emisi dari Firestore dengan cadangan lokal, agregasi harian/mingguan/bulanan/kategori, halaman Beranda, dan halaman Statistik (fl_chart).

## Berkas milik modul ini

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

## Keterkaitan dengan modul lain

- **Memakai:** Model `Activity` dan `ActivityProvider` (Anggota 1) sebagai sumber data; `ProfileProvider.dailyTarget` (Anggota 2) untuk garis target.
- **Dipakai oleh:** `EmissionProvider` dipakai form Tambah Aktivitas (Anggota 1).

## Cara menguji modul ini

> Jalankan setelah keempat paket anggota digabung di `develop` (lihat README bagian 4 untuk setup).

### Unit test (di laptop, HP tidak perlu tersambung)

`test/emission_service_test.dart` (9 test), `test/aggregation_service_test.dart` (7 test), `test/emission_accuracy_test.dart` (61 test).

```bash
flutter test test/emission_service_test.dart test/aggregation_service_test.dart test/emission_accuracy_test.dart
```

Output yang diharapkan di akhir: `All tests passed!`

### Uji manual di HP (black box)

| ID | Langkah | Hasil yang diharapkan |
|---|---|---|
| TC-04 | Catat Sepeda motor 10 km | Pratinjau **1,13 kg CO₂e** + faktor 0,113 & sumber |
| — | Catat Listrik PLN 5 kWh dan Daging sapi 2 porsi | **4,35 kg** dan **19,9 kg CO₂e** |
| TC-08 | Catat di beberapa tanggal berbeda → Beranda & Statistik | Total hari ini, progres target, batang 7 hari, grafik Harian/Mingguan/Bulanan dan diagram kategori sesuai data |
| — | Ubah nilai faktor `motor` di Firestore Console → catat ulang | Pratinjau memakai nilai baru (faktor dari Firestore) |

Catat hasil aktual dan status di `docs/UJI_BLACKBOX.md`, simpan screenshot di `docs/screenshots/`.
