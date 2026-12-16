import 'package:cloud_firestore/cloud_firestore.dart';

/// Dokumen emission_factors/{id}: category, type, value, unit, source, updatedAt.
/// Field tambahan [label] dipakai untuk teks di antarmuka.
class EmissionFactor {
  const EmissionFactor({
    required this.type,
    required this.category,
    required this.label,
    required this.value,
    required this.unit,
    required this.source,
  });

  /// Id dokumen sekaligus kunci tipe aktivitas (mis. "motor").
  final String type;
  final String category;
  final String label;

  /// kg CO₂e per satu [unit].
  final double value;
  final String unit;
  final String source;

  factory EmissionFactor.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return EmissionFactor(
      type: d['type'] as String? ?? doc.id,
      category: d['category'] as String? ?? '',
      label: d['label'] as String? ?? doc.id,
      value: (d['value'] as num?)?.toDouble() ?? 0,
      unit: d['unit'] as String? ?? '',
      source: d['source'] as String? ?? '',
    );
  }
}
