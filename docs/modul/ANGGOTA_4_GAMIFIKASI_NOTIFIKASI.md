# Modul Anggota 4 — Gamifikasi & Notifikasi

| | |
|---|---|
| Peran | Anggota 4 |
| Kebutuhan fungsional | FR-09, FR-10, FR-12, FR-13 |
| Cabang Git | `feature/gamifikasi-notifikasi` |

## Tanggung jawab

Tantangan hemat karbon (ikut, progres, status), poin, badge otomatis, notifikasi pengingat harian terjadwal, papan peringkat, serta koordinasi QA (lembar uji black box, log bug, naskah video demo).

## Berkas milik modul ini

- `docs/GAMIFIKASI.md`
- `docs/NASKAH_DEMO.md`
- `docs/UJI_BLACKBOX.md`
- `docs/modul/ANGGOTA_4_GAMIFIKASI_NOTIFIKASI.md`
- `docs/panduan/PANDUAN_ANGGOTA_4.md`
- `lib/data/models/gamification_models.dart`
- `lib/data/repositories/gamification_repository.dart`
- `lib/data/seed/default_gamification.dart`
- `lib/features/gamification/challenges_screen.dart`
- `lib/features/gamification/leaderboard_screen.dart`
- `lib/providers/gamification_provider.dart`
- `lib/services/gamification_engine.dart`
- `lib/services/notification_service.dart`
- `test/gamification_engine_test.dart`
- `tool/seed/data/badges.json`
- `tool/seed/data/challenges.json`

## Keterkaitan dengan modul lain

- **Memakai:** `ActivityProvider.allActivities` (Anggota 1) untuk menghitung progres; `ProfileProvider` (Anggota 2) untuk target harian & poin.
- **Dipakai oleh:** Satu-satunya yang menulis `users/{uid}.totalPoints`; poin & badge ditampilkan di Profil (Anggota 2).

## Cara menguji modul ini

> Jalankan setelah keempat paket anggota digabung di `develop` (lihat README bagian 4 untuk setup).

### Unit test (di laptop, HP tidak perlu tersambung)

`test/gamification_engine_test.dart` (12 test: progres tantangan, streak, poin, kriteria badge).

```bash
flutter test test/gamification_engine_test.dart
```

Output yang diharapkan di akhir: `All tests passed!`

### Uji manual di HP (black box)

| ID | Langkah | Hasil yang diharapkan |
|---|---|---|
| TC-09 | Tantangan → Ikut "Tiga Hari Rendah Emisi" → catat ≤ 9 kg hari ini | Status *Berjalan*, progres 1/3 |
| TC-10 | Catat aktivitas pertama → Profil | Badge **Langkah Pertama** 🌱 (+ **Hari Hemat** 💚 bila ≤ target) terbuka |
| — | Lihat poin di Tantangan/Profil setelah hari pertama | **45 poin** (5 hari tercatat + 20 + 20 badge) |
| TC-11 | Pengaturan → aktifkan pengingat 2–3 menit ke depan / Kirim notifikasi uji | Notifikasi muncul (Xiaomi bisa terlambat beberapa menit) |
| — | Tantangan → ikon 🏆 | Papan peringkat: nickname + poin, baris "(kamu)" disorot |

Catat hasil aktual dan status di `docs/UJI_BLACKBOX.md`, simpan screenshot di `docs/screenshots/`.
