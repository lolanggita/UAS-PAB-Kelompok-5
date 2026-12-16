# Skema Data Firestore & Kontrak Antarmodul

Sesuai Tabel IV.1 (ERD berbasis koleksi Firestore) dan Tabel VI.2 (integrasi antarmodul).

## Koleksi

| Koleksi | Field | Pemilik modul | Akses (Security Rules) |
|---|---|---|---|
| `users/{uid}` | `nickname` (string), `email` (string), `dailyTarget` (number, kg CO₂e), `totalPoints` (int), `createdAt` (timestamp) | Anggota 2 (`totalPoints` ditulis Anggota 4) | hanya pemilik |
| `users/{uid}/activities/{id}` | `category` (`transportasi`/`listrik`/`makanan`), `type` (id faktor emisi), `amount` (number > 0), `unit` (`km`/`kWh`/`porsi`), `emissionKg` (number), `date` (timestamp), `note` (string ≤ 100), `createdAt` (timestamp) | Anggota 1 | hanya pemilik, tervalidasi |
| `users/{uid}/userChallenges/{challengeId}` | `challengeId`, `startDate` (timestamp), `status` (`active`/`completed`/`failed`), `progress` (0.0–1.0) | Anggota 4 | hanya pemilik |
| `users/{uid}/userBadges/{badgeId}` | `badgeId`, `earnedAt` (timestamp) | Anggota 4 | hanya pemilik |
| `challenges/{id}` | `title`, `description`, `durationDays`, `targetReductionPct`, `points` | Admin (Console) | baca saja |
| `badges/{id}` | `name`, `criteria` (kode aturan), `icon` (emoji), `description` | Admin (Console) | baca saja |
| `tips/{id}` | `title`, `content`, `category` | Admin (Console) | baca saja |
| `emission_factors/{id}` | `category`, `type`, `label`, `value`, `unit`, `source`, `updatedAt` | Admin / Anggota 3 | baca saja |
| `leaderboard/{uid}` *(tambahan)* | `nickname`, `totalPoints`, `updatedAt` | Anggota 4 | baca: semua pengguna login; tulis: pemilik |

**Catatan `leaderboard`.** Proposal merencanakan query leaderboard langsung dari `users` berdasarkan `totalPoints`. Karena dokumen `users` berisi email dan Security Rules tidak bisa membatasi field yang dibaca, pengguna lain tidak boleh membaca `users/{uid}` (TC-13). Maka dibuat koleksi cermin `leaderboard/{uid}` yang hanya berisi nickname dan poin.

**Id dokumen tetap.** `userChallenges` memakai `challengeId` dan `userBadges` memakai `badgeId` sebagai id dokumen, sehingga satu tantangan/badge tidak pernah tercatat ganda. `activities` memakai id acak yang dibuat di sisi klien (`collection.doc()`), sehingga penyimpanan ulang saat offline tidak menimbulkan duplikasi (TC-12).

## Relasi

- `users` 1 : N `activities`
- `users` N : M `challenges` melalui `userChallenges`
- `users` N : M `badges` melalui `userBadges`
- `activities.type` → `emission_factors/{type}`

## Kontrak antarmodul (Tabel VI.2)

| Dari → Ke | Kontrak di kode |
|---|---|
| Anggota 3 → Anggota 1 | `EmissionService.hitung(String tipe, double jumlah) → double` (kg CO₂e, 3 desimal) di `lib/services/emission_service.dart`; diakses lewat `EmissionProvider` |
| Anggota 1 → Anggota 3 | `ActivityRepository.fetchRange(uid, from, to)` dan `ActivityProvider.allActivities` (hanya baca) |
| Anggota 1 → Anggota 4 | `GamificationProvider` menerima `ActivityProvider.allActivities` lewat `ChangeNotifierProxyProvider3` dan menghitung ulang progres saat data berubah |
| Anggota 2 → Semua | `AuthProvider.uid`, `ProfileProvider.profile`, kerangka `HomeShell` |
| Anggota 4 → Anggota 2 | Hanya `GamificationRepository.setTotalPoints` yang menulis `users/{uid}.totalPoints`; Profil hanya membaca |
