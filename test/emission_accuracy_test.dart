// Sprint 5 - Uji akurasi perhitungan (Anggota 3).
// Memastikan setiap faktor emisi dipakai persis sesuai rumus
// Emisi = Data Aktivitas x Faktor Emisi (Kriteria Penerimaan VII.3).
import 'package:flutter_test/flutter_test.dart';
import 'package:jejak_karbon/data/seed/default_emission_factors.dart';
import 'package:jejak_karbon/services/emission_service.dart';

void main() {
  final service = EmissionService();

  test('setiap faktor bawaan punya kategori, satuan, dan sumber', () {
    const units = {'transportasi': 'km', 'listrik': 'kWh', 'makanan': 'porsi'};
    for (final f in defaultEmissionFactors) {
      expect(units.containsKey(f.category), isTrue, reason: f.type);
      expect(f.unit, units[f.category], reason: f.type);
      expect(f.source, isNotEmpty, reason: f.type);
      expect(f.value, greaterThanOrEqualTo(0), reason: f.type);
    }
  });

  test('id faktor unik', () {
    final ids = defaultEmissionFactors.map((f) => f.type).toList();
    expect(ids.toSet().length, ids.length);
  });

  for (final f in defaultEmissionFactors) {
    for (final amount in [1.0, 2.5, 17.0]) {
      test('${f.type} x $amount ${f.unit}', () {
        final expected = (amount * f.value * 1000).roundToDouble() / 1000;
        expect(service.hitung(f.type, amount), closeTo(expected, 1e-9));
      });
    }
  }

  test('skenario TC-04: perjalanan 12,4 km dengan KRL', () {
    // 12,4 x 0,035 = 0,434 kg CO2e
    expect(service.hitung('kereta', 12.4), closeTo(0.434, 1e-9));
  });

  test('skenario harian gabungan', () {
    final total = service.hitung('motor', 15) + // 1,695
        service.hitung('listrik_pln', 4) + // 3,48
        service.hitung('nasi', 3) + // 1,35
        service.hitung('daging_ayam', 1); // 0,99
    expect(total, closeTo(7.515, 1e-9));
  });
}
