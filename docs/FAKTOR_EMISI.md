# Tabel Faktor Emisi JejakKarbon

Penanggung jawab: **Anggota 3** (Kalkulator Emisi dan Dashboard).

Rumus: `Emisi (kg CO2e) = Data Aktivitas x Faktor Emisi` (Bab II.1 proposal).

> Nilai di bawah adalah estimasi awal dari sumber publik. Sebelum laporan akhir, Anggota 3 wajib memverifikasi ulang setiap nilai ke dokumen sumber terbaru, lalu memperbarui `tool/seed/data/emission_factors.json` dan koleksi `emission_factors` di Firebase Console. Aplikasi selalu memakai nilai dari Firestore bila tersedia; nilai bawaan hanya cadangan.

| ID (type) | Kategori | Aktivitas | Faktor (kg CO2e) | Satuan | Sumber |
|---|---|---|---|---|---|
| `motor` | transportasi | Sepeda motor | 0.113 | per km | DESNZ/DEFRA UK GHG Conversion Factors 2023 (per penumpang-km) |
| `ojek_online` | transportasi | Ojek online (motor) | 0.113 | per km | DESNZ/DEFRA UK GHG Conversion Factors 2023 (per penumpang-km) |
| `mobil_bensin` | transportasi | Mobil pribadi (bensin) | 0.164 | per km | DESNZ/DEFRA UK GHG Conversion Factors 2023 (per penumpang-km) |
| `mobil_diesel` | transportasi | Mobil pribadi (diesel) | 0.168 | per km | DESNZ/DEFRA UK GHG Conversion Factors 2023 (per penumpang-km) |
| `taksi` | transportasi | Taksi / taksi online | 0.149 | per km | DESNZ/DEFRA UK GHG Conversion Factors 2023 (per penumpang-km) |
| `bus` | transportasi | Bus / TransJakarta / angkot | 0.102 | per km | DESNZ/DEFRA UK GHG Conversion Factors 2023 (per penumpang-km) |
| `kereta` | transportasi | Kereta / KRL / MRT / LRT | 0.035 | per km | DESNZ/DEFRA UK GHG Conversion Factors 2023 (per penumpang-km) |
| `sepeda` | transportasi | Sepeda | 0.0 | per km | Tanpa emisi langsung |
| `jalan_kaki` | transportasi | Jalan kaki | 0.0 | per km | Tanpa emisi langsung |
| `listrik_pln` | listrik | Listrik PLN (rumah tangga) | 0.87 | per kWh | Ditjen Ketenagalistrikan KESDM - Faktor Emisi GRK Sistem Interkoneksi Jawa-Madura-Bali 2019 (wajib diverifikasi nilai terbaru) |
| `daging_sapi` | makanan | Daging sapi (100 g) | 9.95 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `daging_kambing` | makanan | Daging kambing (100 g) | 3.97 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `daging_ayam` | makanan | Daging ayam (100 g) | 0.99 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `ikan` | makanan | Ikan budidaya (100 g) | 1.36 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `telur` | makanan | Telur (2 butir, ±100 g) | 0.47 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `tahu_tempe` | makanan | Tahu / tempe (100 g) | 0.32 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `nasi` | makanan | Nasi (1 porsi, ±100 g beras) | 0.45 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `sayur_buah` | makanan | Sayur / buah (100 g) | 0.05 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |
| `susu` | makanan | Susu sapi (1 gelas 250 ml) | 0.79 | per porsi | Poore & Nemecek (2018), Science; via Our World in Data (per 100 g) |

Catatan: faktor transportasi adalah per penumpang-km. Untuk mobil pribadi yang ditumpangi beberapa orang, pengguna dapat membagi jarak dengan jumlah penumpang.
