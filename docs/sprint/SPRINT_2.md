# Catatan Sprint 2 (Minggu 12)

Isi zip ini adalah **kondisi proyek di akhir Sprint 2** (kumulatif: semua pekerjaan Sprint 1 s.d. 2).

## Pekerjaan sprint ini (Tabel VI.3)

| Anggota | Hasil |
|---|---|
| Anggota 1 | Layar Tambah Aktivitas (transportasi, listrik, makanan) dengan validasi, simpan ke users/{uid}/activities |
| Anggota 2 | Profil (nama panggilan, target harian), onboarding 3 slide, navigasi + tombol Catat |
| Anggota 3 | Integrasi kalkulator ke form (pratinjau emisi + sumber), faktor emisi dari Firestore, unit test |
| Anggota 4 | Layar Tantangan (ikut + progres + status) dan poin |

## Yang bisa diuji/didemokan

Onboarding, catat aktivitas (cek data di Firestore Console), ubah profil/target, ikut tantangan, poin bertambah. Riwayat & Beranda masih placeholder (Sprint 3).

## Pesan commit yang disarankan

```
Sprint 2: pencatatan tiga kategori, profil, onboarding, tantangan & poin
```

Cara menjalankan dan mengunggah ke repository: lihat PANDUAN.md.

## File baru pada sprint ini

- `lib/data/repositories/activity_repository.dart`
- `lib/data/repositories/emission_factor_repository.dart`
- `lib/data/repositories/gamification_repository.dart`
- `lib/data/repositories/user_repository.dart`
- `lib/features/activity/add_activity_screen.dart`
- `lib/features/gamification/challenges_screen.dart`
- `lib/features/onboarding/onboarding_screen.dart`
- `lib/features/profile/profile_screen.dart`
- `lib/providers/activity_provider.dart`
- `lib/providers/emission_provider.dart`
- `lib/providers/gamification_provider.dart`
- `lib/providers/profile_provider.dart`
- `lib/services/gamification_engine.dart`
- `test/emission_service_test.dart`
- `test/gamification_engine_test.dart`
- `test/validators_test.dart`

File lain yang sudah ada juga diperbarui; lihat CHANGELOG.md.
