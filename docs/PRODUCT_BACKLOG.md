# Product Backlog JejakKarbon

Disusun oleh Anggota 1 (Product Owner). Prioritas MoSCoW mengikuti Tabel III.2.

| ID | User story | Prioritas | Sprint | Kriteria penerimaan |
|---|---|---|---|---|
| FR-01 | Sebagai pengguna, saya ingin mendaftar dan masuk dengan email & kata sandi agar data saya tersimpan di akun saya. | Must | 1 | Registrasi valid langsung masuk ke Beranda (TC-01); email terdaftar menampilkan pesan jelas (TC-02); kata sandi salah ditolak (TC-03); bisa keluar. |
| FR-02 | Sebagai pengguna, saya ingin mengubah nama panggilan dan target emisi harian. | Should | 2 | Nilai tersimpan di `users/{uid}`; target 0,5–100 kg; perubahan langsung terlihat di Beranda. |
| FR-03 | Sebagai pengguna, saya ingin mencatat perjalanan (moda + jarak km). | Must | 2 | Pilihan moda dari `emission_factors`; jarak > 0 dan ≤ 2000 km; emisi = jarak × faktor (TC-04). |
| FR-04 | Sebagai pengguna, saya ingin mencatat pemakaian listrik (kWh). | Must | 2 | kWh > 0 dan ≤ 1000; emisi = kWh × faktor listrik. |
| FR-05 | Sebagai pengguna, saya ingin mencatat makanan per porsi. | Must | 2 | Jenis makanan dari daftar; porsi > 0 dan ≤ 20. |
| FR-06 | Sebagai pengguna, saya ingin melihat, mengubah, dan menghapus riwayat aktivitas. | Must | 3 | Daftar per tanggal; ubah menghitung ulang emisi (TC-06); hapus mengurangi total (TC-07). |
| FR-07 | Sebagai pengguna, saya ingin emisi dihitung otomatis. | Must | 1–2 | Pratinjau muncul sebelum simpan; hasil sesuai rumus dan sumber faktor ditampilkan. |
| FR-08 | Sebagai pengguna, saya ingin melihat ringkasan dan grafik emisi. | Must | 3–4 | Beranda: total hari ini, progres target, 7 hari; Statistik: harian/mingguan/bulanan + kategori (TC-08). |
| FR-09 | Sebagai pengguna, saya ingin mengikuti tantangan hemat karbon. | Should | 2 | Tombol Ikut; progres bertambah tiap hari yang memenuhi batas (TC-09); status selesai/gagal. |
| FR-10 | Sebagai pengguna, saya ingin mendapat badge atas pencapaian. | Should | 3 | Badge terbuka otomatis saat kriteria terpenuhi dan tampil di Profil (TC-10). |
| FR-11 | Sebagai pengguna, saya ingin membaca tips ramah lingkungan. | Should | 3 | Tips bisa difilter per kategori; tetap tampil saat offline. |
| FR-12 | Sebagai pengguna, saya ingin pengingat harian untuk mencatat. | Should | 4 | Bisa diaktifkan/nonaktifkan dan diatur jamnya; notifikasi muncul sesuai jam (TC-11). |
| FR-13 | Sebagai pengguna, saya ingin melihat peringkat poin. | Could | 4 | Menampilkan nickname dan poin saja, urut tertinggi. |
| FR-14 | Sebagai pengguna, saya ingin memakai mode gelap. | Could | 3 | Pilihan sistem/terang/gelap tersimpan di perangkat. |
| NFR-03 | Sebagai pengguna, saya ingin data saya tidak bisa dibaca orang lain. | Must | 1 | Akses ke data uid lain ditolak Security Rules (TC-13). |
| NFR-04 | Sebagai pengguna, saya ingin tetap bisa mencatat saat offline. | Must | 4 | Data tampil langsung, tersinkron saat online tanpa duplikasi (TC-12). |

## Definition of Done

1. Fitur berjalan dari layar hingga Firestore pada emulator/perangkat Android 8.0+.
2. Input tervalidasi (NFR-07) dan pesan berbahasa Indonesia (NFR-01).
3. Unit test untuk logika murni (service) lulus: `flutter test`.
4. Kode lewat pull request ke `develop` dan direview minimal satu anggota lain.
5. Kasus uji terkait di `docs/UJI_BLACKBOX.md` berstatus Pass.
