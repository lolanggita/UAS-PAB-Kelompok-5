// FILE INI DIHASILKAN dari data yang sama dengan tool/seed/data/*.json.
// Dipakai sebagai cadangan (fallback) bila koleksi Firestore belum diisi
// atau perangkat sedang offline sebelum data pernah dimuat.
import '../models/tip.dart';

/// Tips bawaan (Anggota 2).
const List<Tip> defaultTips = [
  Tip(
    id: 't01',
    title: 'Gunakan transportasi umum',
    content: 'KRL, MRT, atau bus menghasilkan emisi per penumpang jauh lebih rendah dibanding mobil pribadi. Coba ganti satu perjalanan rutin per minggu.',
    category: 'transportasi',
  ),
  Tip(
    id: 't02',
    title: 'Jalan kaki atau bersepeda untuk jarak dekat',
    content: 'Perjalanan di bawah 2 km bisa ditempuh dengan jalan kaki atau sepeda tanpa emisi langsung, sekaligus menyehatkan.',
    category: 'transportasi',
  ),
  Tip(
    id: 't03',
    title: 'Berbagi kendaraan',
    content: 'Berangkat bersama teman satu arah (nebeng) membagi emisi satu kendaraan ke beberapa orang.',
    category: 'transportasi',
  ),
  Tip(
    id: 't04',
    title: 'Rawat tekanan ban',
    content: 'Ban yang kurang angin membuat kendaraan lebih boros bahan bakar. Cek tekanan ban setidaknya dua minggu sekali.',
    category: 'transportasi',
  ),
  Tip(
    id: 't05',
    title: 'Cabut charger yang tidak dipakai',
    content: 'Perangkat dalam mode siaga tetap mengonsumsi listrik. Cabut charger dan matikan stopkontak saat tidak digunakan.',
    category: 'listrik',
  ),
  Tip(
    id: 't06',
    title: 'Atur AC di 24-26 derajat',
    content: 'Setiap kenaikan 1 derajat suhu AC dapat menghemat konsumsi listrik. Gunakan mode timer saat tidur.',
    category: 'listrik',
  ),
  Tip(
    id: 't07',
    title: 'Ganti ke lampu LED',
    content: 'Lampu LED memakai listrik jauh lebih sedikit dibanding lampu pijar untuk terang yang sama dan lebih awet.',
    category: 'listrik',
  ),
  Tip(
    id: 't08',
    title: 'Manfaatkan cahaya alami',
    content: 'Buka tirai di siang hari agar tidak perlu menyalakan lampu di dalam ruangan.',
    category: 'listrik',
  ),
  Tip(
    id: 't09',
    title: 'Kurangi daging merah',
    content: 'Daging sapi memiliki jejak karbon tertinggi per porsi. Coba ganti dengan ayam, ikan, tahu, atau tempe beberapa kali seminggu.',
    category: 'makanan',
  ),
  Tip(
    id: 't10',
    title: 'Habiskan makananmu',
    content: 'Sisa makanan yang terbuang ikut membuang emisi dari proses produksinya. Ambil porsi secukupnya.',
    category: 'makanan',
  ),
  Tip(
    id: 't11',
    title: 'Pilih bahan pangan lokal',
    content: 'Bahan pangan lokal dan musiman umumnya membutuhkan transportasi dan penyimpanan yang lebih sedikit.',
    category: 'makanan',
  ),
  Tip(
    id: 't12',
    title: 'Catat aktivitas setiap hari',
    content: 'Pencatatan rutin membantu kamu melihat pola dan menemukan aktivitas yang paling banyak menyumbang emisi.',
    category: 'umum',
  ),
  Tip(
    id: 't13',
    title: 'Bawa botol minum sendiri',
    content: 'Mengurangi pembelian air kemasan berarti mengurangi plastik sekali pakai dan emisi dari produksinya.',
    category: 'umum',
  ),
];
