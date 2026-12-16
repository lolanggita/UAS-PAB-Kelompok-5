# Kerangka Laporan Akhir (Sprint 5 — Anggota 2)

Kerangka ini melanjutkan struktur proposal. Isi tiap bagian dengan hasil nyata, tangkapan layar, dan tautan repository.

1. **Pendahuluan** — ringkas dari proposal (latar belakang, rumusan masalah, tujuan, batasan).
2. **Ringkasan Pelaksanaan Scrum**
   - Tabel realisasi sprint 1–5 vs rencana (Tabel VI.3), ambil dari `CHANGELOG.md`.
   - Catatan Sprint Review & Retrospective tiap sprint.
   - Burndown/papan tugas (tangkapan layar GitHub Projects/Trello).
3. **Implementasi**
   - Arsitektur berlapis: Presentation (`lib/features`), Business Logic (`lib/providers`, `lib/services`), Data (`lib/data`, Firebase).
   - Struktur koleksi Firestore (`docs/SKEMA_DATA.md`) + tangkapan layar Firestore Console.
   - Security Rules (`firestore.rules`) dan penjelasan tiap blok.
   - Tabel faktor emisi beserta sumber (`docs/FAKTOR_EMISI.md`) — pastikan sudah diverifikasi.
   - Per modul (satu subbab per anggota): tangkapan layar, potongan kode inti, keputusan desain.
     - Pencatatan: validasi, penyimpanan offline, id dokumen dari klien.
     - Akun/Profil/Edukasi: alur autentikasi, onboarding, tips, mode gelap.
     - Kalkulator/Dashboard: `EmissionService`, `AggregationService`, grafik fl_chart.
     - Gamifikasi/Notifikasi: aturan poin/tantangan/badge (`docs/GAMIFIKASI.md`), notifikasi terjadwal, leaderboard.
4. **Pengujian**
   - Hasil black box TC-01–TC-13 (`docs/UJI_BLACKBOX.md`) dengan bukti.
   - Hasil `flutter test` (tangkapan layar terminal).
   - Uji perangkat: tabel perangkat, versi Android, hasil tampilan/kecepatan/kestabilan.
5. **Pembahasan** — ketercapaian FR/NFR, kendala dan cara mengatasinya, perbedaan dari proposal (mis. koleksi `leaderboard` terpisah demi privasi).
6. **Penutup** — kesimpulan dan saran (lihat VIII.2 proposal).
7. **Lampiran** — tautan repository, tautan video demo, pembagian kontribusi anggota.
