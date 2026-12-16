import '../data/models/emission_factor.dart';
import '../data/seed/default_emission_factors.dart';

/// Dilempar bila tipe aktivitas tidak dikenal atau jumlah tidak valid.
class EmissionException implements Exception {
  EmissionException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Kalkulator emisi (FR-07) milik Anggota 3.
///
/// Kontrak antarmodul (Tabel VI.2): `EmissionService.hitung(tipe, jumlah)`
/// mengembalikan estimasi emisi dalam kg CO₂e = jumlah × faktor emisi.
class EmissionService {
  EmissionService([List<EmissionFactor>? factors]) {
    updateFactors(factors ?? defaultEmissionFactors);
  }

  final Map<String, EmissionFactor> _factors = {};

  /// Ganti daftar faktor (mis. setelah dimuat dari Firestore).
  /// Tipe yang tidak ada di [factors] tetap memakai nilai bawaan.
  void updateFactors(List<EmissionFactor> factors) {
    if (_factors.isEmpty) {
      for (final f in defaultEmissionFactors) {
        _factors[f.type] = f;
      }
    }
    for (final f in factors) {
      _factors[f.type] = f;
    }
  }

  /// Hitung emisi (kg CO₂e), dibulatkan 3 desimal.
  double hitung(String tipe, double jumlah) {
    final factor = _factors[tipe];
    if (factor == null) {
      throw EmissionException('Tipe aktivitas "$tipe" tidak dikenal');
    }
    if (jumlah.isNaN || jumlah.isInfinite || jumlah <= 0) {
      throw EmissionException('Jumlah aktivitas harus lebih dari 0');
    }
    return _round(jumlah * factor.value);
  }

  EmissionFactor? factorOf(String tipe) => _factors[tipe];

  List<EmissionFactor> factorsOf(String category) => _factors.values
      .where((f) => f.category == category)
      .toList(growable: false);

  List<EmissionFactor> get allFactors => _factors.values.toList(growable: false);

  static double _round(double v) => (v * 1000).roundToDouble() / 1000;
}
