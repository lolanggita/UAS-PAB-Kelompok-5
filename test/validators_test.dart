import 'package:flutter_test/flutter_test.dart';
import 'package:jejak_karbon/core/utils/validators.dart';

void main() {
  group('Validators.amount (NFR-07, TC-05)', () {
    test('kosong ditolak', () {
      expect(Validators.amount('', 'km'), isNotNull);
      expect(Validators.amount(null, 'km'), isNotNull);
    });

    test('bukan angka ditolak', () {
      expect(Validators.amount('abc', 'km'), isNotNull);
    });

    test('nol dan negatif ditolak', () {
      expect(Validators.amount('0', 'km'), isNotNull);
      expect(Validators.amount('-3', 'kWh'), isNotNull);
    });

    test('melebihi batas satuan ditolak', () {
      expect(Validators.amount('5000', 'km'), isNotNull);
      expect(Validators.amount('25', 'porsi'), isNotNull);
    });

    test('angka valid diterima, koma maupun titik', () {
      expect(Validators.amount('12', 'km'), isNull);
      expect(Validators.amount('2,5', 'kWh'), isNull);
      expect(Validators.amount('2.5', 'kWh'), isNull);
    });
  });

  group('Validators akun', () {
    test('email', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('salah'), isNotNull);
    });

    test('kata sandi minimal 6 karakter', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('target harian 0,5 - 100', () {
      expect(Validators.dailyTarget('0,2'), isNotNull);
      expect(Validators.dailyTarget('8'), isNull);
      expect(Validators.dailyTarget('150'), isNotNull);
    });
  });
}
