# Rancangan Gamifikasi (Anggota 4)

Ringkasan riset Sprint 1: elemen poin, badge, dan tantangan dipakai untuk menjaga konsistensi pencatatan (Douglas & Brauer, 2021; Biørn-Hansen et al., 2022). Aturan dibuat sederhana, transparan, dan dapat dihitung ulang dari data aktivitas sehingga tidak bisa "dicurangi" dengan mencatat berulang-ulang.

## Poin

| Sumber | Poin |
|---|---|
| Setiap **hari** yang memiliki minimal satu catatan aktivitas | +5 |
| Menyelesaikan tantangan | sesuai field `points` tantangan |
| Setiap badge yang diperoleh | +20 |

`totalPoints` selalu dihitung ulang (deterministik) dari data, lalu ditulis ke `users/{uid}` hanya oleh `GamificationProvider` (Tabel VI.2).

## Tantangan

- Pengguna menekan **Ikut**; tanggal mulai = hari ini.
- Batas emisi harian = `dailyTarget × (1 − targetReductionPct / 100)`.
- Setiap hari selama `durationDays`, pengguna harus mencatat aktivitas **dan** total emisi hari itu ≤ batas.
- `progress` = hari berhasil / `durationDays`.
- Status `completed` bila semua hari berhasil; `failed` bila ada hari terlewat tanpa catatan atau melebihi batas; selain itu `active`. Tantangan selesai/gagal dapat diulang.

| id | Judul | Durasi | Pengurangan | Poin |
|---|---|---|---|---|
| `tiga_hari_rendah` | Tiga Hari Rendah Emisi | 3 | 10% | 40 |
| `lima_hari_sesuai_target` | Lima Hari Sesuai Target | 5 | 0% | 50 |
| `seminggu_hemat` | Seminggu Hemat Karbon | 7 | 20% | 100 |
| `dua_minggu_hijau` | Dua Minggu Gaya Hidup Hijau | 14 | 30% | 250 |

## Badge

Field `criteria` berisi kode aturan yang dievaluasi `GamificationEngine.meetsCriteria`. Pola generik `activities_N`, `streak_N`, `points_N`, `challenge_N` memungkinkan admin menambah badge baru dari Firebase Console tanpa mengubah kode.

| id | Nama | criteria | Ikon |
|---|---|---|---|
| `langkah_pertama` | Langkah Pertama | `first_activity` | 🌱 |
| `pencatat_rajin` | Pencatat Rajin | `activities_10` | 📒 |
| `hari_hemat` | Hari Hemat | `under_target_day` | 💚 |
| `konsisten_7` | Konsisten 7 Hari | `streak_7` | 🔥 |
| `penakluk_tantangan` | Penakluk Tantangan | `challenge_1` | 🏆 |
| `kolektor_poin` | Kolektor Poin | `points_300` | ⭐ |

## Leaderboard (opsional)

Koleksi `leaderboard/{uid}` berisi `nickname` dan `totalPoints` saja, diperbarui otomatis setiap poin berubah. Query: `orderBy('totalPoints', descending: true).limit(20)`.
