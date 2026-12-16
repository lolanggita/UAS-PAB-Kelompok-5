import 'package:flutter_test/flutter_test.dart';
import 'package:jejak_karbon/data/models/emission_factor.dart';
import 'package:jejak_karbon/services/emission_service.dart';

void main() {
  group('EmissionService.hitung (FR-07)', () {
    final service = EmissionService();

    test('transportasi: 10 km motor = 10 x 0.113 = 1.13 kg', () {
      expect(service.hitung('motor', 10), closeTo(1.13, 1e-9));
    });

    test('listrik: 5 kWh = 5 x 0.87 = 4.35 kg', () {
      expect(service.hitung('listrik_pln', 5), closeTo(4.35, 1e-9));
    });

    test('makanan: 2 porsi daging sapi = 2 x 9.95 = 19.9 kg', () {
      expect(service.hitung('daging_sapi', 2), closeTo(19.9, 1e-9));
    });

    test('moda tanpa emisi menghasilkan 0', () {
      expect(service.hitung('sepeda', 12), 0);
    });

    test('hasil dibulatkan 3 desimal', () {
      expect(service.hitung('kereta', 3.4), closeTo(0.119, 1e-9));
    });

    test('tipe tidak dikenal melempar EmissionException', () {
      expect(() => service.hitung('pesawat', 10),
          throwsA(isA<EmissionException>()));
    });

    test('jumlah 0 atau negatif ditolak (TC-05)', () {
      expect(() => service.hitung('motor', 0),
          throwsA(isA<EmissionException>()));
      expect(() => service.hitung('motor', -5),
          throwsA(isA<EmissionException>()));
    });
  });

  group('EmissionService.updateFactors', () {
    test('faktor dari Firestore menimpa nilai bawaan', () {
      final service = EmissionService();
      service.updateFactors(const [
        EmissionFactor(
          type: 'motor',
          category: 'transportasi',
          label: 'Sepeda motor',
          value: 0.2,
          unit: 'km',
          source: 'uji',
        ),
      ]);
      expect(service.hitung('motor', 10), closeTo(2.0, 1e-9));
      // Tipe lain tetap memakai nilai bawaan.
      expect(service.hitung('listrik_pln', 1), closeTo(0.87, 1e-9));
    });

    test('factorsOf mengelompokkan per kategori', () {
      final service = EmissionService();
      expect(service.factorsOf('listrik').map((f) => f.type),
          contains('listrik_pln'));
      expect(
        service.factorsOf('makanan').every((f) => f.unit == 'porsi'),
        isTrue,
      );
    });
  });
}
