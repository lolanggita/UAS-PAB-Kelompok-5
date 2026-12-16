/// Validasi input (NFR-07: tidak boleh kosong, negatif, atau di luar batas wajar).
class Validators {
  Validators._();

  /// Batas atas wajar per satuan untuk satu kali pencatatan.
  static const Map<String, double> maxPerUnit = {
    'km': 2000,
    'kWh': 1000,
    'porsi': 20,
  };

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
    return ok ? null : 'Format email tidak valid';
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 6) return 'Kata sandi minimal 6 karakter';
    return null;
  }

  static String? nickname(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Nama panggilan wajib diisi';
    if (v.length > 30) return 'Maksimal 30 karakter';
    return null;
  }

  /// Ubah teks input ke double. Menerima koma maupun titik desimal.
  static double? parseNumber(String? value) {
    final v = value?.trim().replaceAll(',', '.') ?? '';
    if (v.isEmpty) return null;
    return double.tryParse(v);
  }

  /// Validasi jumlah aktivitas sesuai satuannya.
  static String? amount(String? value, String unit) {
    if (value == null || value.trim().isEmpty) return 'Jumlah wajib diisi';
    final n = parseNumber(value);
    if (n == null) return 'Masukkan angka yang valid';
    if (n <= 0) return 'Jumlah harus lebih dari 0';
    final max = maxPerUnit[unit];
    if (max != null && n > max) {
      return 'Jumlah terlalu besar (maks. ${max.toStringAsFixed(0)} $unit)';
    }
    return null;
  }

  /// Target emisi harian (kg CO₂e), 0.5 - 100.
  static String? dailyTarget(String? value) {
    final n = parseNumber(value);
    if (n == null) return 'Masukkan angka yang valid';
    if (n < 0.5) return 'Target minimal 0,5 kg';
    if (n > 100) return 'Target maksimal 100 kg';
    return null;
  }
}
