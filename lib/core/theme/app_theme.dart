import 'package:flutter/material.dart';

/// Tema aplikasi JejakKarbon (Material 3, nuansa hijau).
class AppTheme {
  AppTheme._();

  static const Color seed = Color(0xFF2E7D32);

  /// Warna tetap per kategori agar konsisten di riwayat, beranda, dan statistik.
  static const Map<String, Color> categoryColors = {
    'transportasi': Color(0xFF1E88E5),
    'listrik': Color(0xFFF9A825),
    'makanan': Color(0xFFE53935),
  };

  static Color categoryColor(String category) =>
      categoryColors[category] ?? seed;

  static ThemeData light() => _base(Brightness.light);

  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
