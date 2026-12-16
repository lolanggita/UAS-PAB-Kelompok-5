# Screenshot Hasil Uji

Simpan tangkapan layar di folder ini dengan nama berkas **persis** seperti tabel di bawah. Gambar otomatis tampil di README bagian 7 *Hasil output* setelah di-push.

Tips: ambil screenshot di HP (tombol power + volume bawah), kirim ke laptop, ganti nama, lalu taruh di sini.

| Berkas | Fitur | Yang perlu terlihat |
|---|---|---|
| `01_splash.png` | Splash | Latar hijau dengan ikon daun dan tulisan "JejakKarbon" saat aplikasi memeriksa status login. |
| `02_onboarding.png` | Onboarding | Tiga slide pengantar: *Catat aktivitas harian*, *Lihat estimasi emisimu*, *Tantang dirimu*; tombol Lewati/Lanjut/Mulai. |
| `03_daftar.png` | Registrasi | Form nama panggilan, email, kata sandi, dan ulangi kata sandi. Berhasil → langsung masuk ke Beranda (TC-01). |
| `04_email_terdaftar.png` | Validasi akun | Pesan "Email sudah terdaftar…" (TC-02) dan "Email atau kata sandi salah." (TC-03). |
| `05_tambah_motor.png` | Tambah aktivitas | Pilihan kategori, jenis, jumlah + satuan, tanggal, catatan, dan kartu **Pratinjau emisi**. Contoh: Sepeda motor 10 km → **1,13 kg CO₂e** (10 × 0,113), lengkap dengan faktor & sumbernya (TC-04). |
| `06_validasi.png` | Validasi input | Jumlah kosong/0/negatif/terlalu besar ditolak dengan pesan merah di bawah kolom; data tidak tersimpan (TC-05). |
| `07_riwayat.png` | Riwayat | Aktivitas dikelompokkan per tanggal dengan total harian. Ketuk untuk ubah (10 → 20 km menjadi **2,26 kg**, TC-06), geser kiri untuk hapus (TC-07). |
| `08_beranda.png` | Beranda (dashboard) | Emisi hari ini, bilah progres terhadap target harian (merah bila melebihi), rincian per kategori, ringkasan 7 hari, dan jumlah poin. |
| `09_statistik.png` | Statistik | Grafik batang Harian (7 hari) / Mingguan (8 minggu) / Bulanan (6 bulan) dengan garis batas target merah putus-putus, serta diagram lingkaran perbandingan kategori (TC-08). |
| `10_tantangan.png` | Tantangan | Total poin, daftar tantangan dengan durasi, batas emisi per hari, poin hadiah, tombol Ikut, bilah progres, dan status Berjalan/Selesai/Gagal (TC-09). |
| `11_badge.png` | Badge & profil | Nama, email, poin, target harian, dan koleksi badge (terbuka berwarna, terkunci pudar). Hari pertama mencatat ≤ target → badge Langkah Pertama 🌱 + Hari Hemat 💚, total **45 poin** (TC-10). |
| `12_tips.png` | Tips | Kartu tips ramah lingkungan yang bisa difilter per kategori; tetap tampil saat offline. |
| `13_mode_gelap.png` | Pengaturan & mode gelap | Pilihan tampilan Sistem/Terang/Gelap, pengingat harian + jam, dan tombol kirim notifikasi uji. |
| `14_notifikasi.png` | Notifikasi pengingat | Notifikasi "Sudah catat jejak karbonmu hari ini? 🌱" muncul pada jam yang dipilih (TC-11). |
| `15_offline.png` | Mode offline | Aktivitas yang dicatat saat offline langsung tampil dengan ikon ☁️ dan banner "akan disinkronkan"; setelah online tersimpan ke Firestore satu kali (TC-12). |
| `16_leaderboard.png` | Papan peringkat | Daftar nickname dan poin, urut tertinggi, medali 🥇🥈🥉, baris akun sendiri disorot "(kamu)". |
| `17_firestore_data.png` | Data di Firestore | Firebase Console menampilkan `users/{uid}` (nickname, dailyTarget, totalPoints) dan `users/{uid}/activities` (category, type, amount, unit, emissionKg, date). |
| `18_rules_denied.png` | Keamanan data | Rules Playground: membaca data pengguna lain menghasilkan **Simulated read denied** (TC-13). |
| `19_flutter_test.png` | Unit test | Terminal `flutter test` diakhiri `All tests passed!`. |
