import 'package:cloud_firestore/cloud_firestore.dart';

/// Kategori aktivitas yang dicakup aplikasi (Batasan Pengembangan I.5).
class ActivityCategory {
  ActivityCategory._();

  static const transportasi = 'transportasi';
  static const listrik = 'listrik';
  static const makanan = 'makanan';

  static const all = [transportasi, listrik, makanan];

  static String label(String c) => switch (c) {
        transportasi => 'Transportasi',
        listrik => 'Listrik',
        makanan => 'Makanan',
        _ => c,
      };

  static String unit(String c) => switch (c) {
        transportasi => 'km',
        listrik => 'kWh',
        makanan => 'porsi',
        _ => '',
      };
}

/// Dokumen users/{uid}/activities/{id}.
///
/// Field: category, type, amount, unit, emissionKg, date, note, createdAt.
class Activity {
  const Activity({
    required this.id,
    required this.category,
    required this.type,
    required this.amount,
    required this.unit,
    required this.emissionKg,
    required this.date,
    this.note = '',
    this.createdAt,
    this.isPending = false,
  });

  final String id;
  final String category;

  /// Merujuk ke id dokumen emission_factors (mis. "motor", "listrik_pln").
  final String type;
  final double amount;
  final String unit;
  final double emissionKg;
  final DateTime date;
  final String note;
  final DateTime? createdAt;

  /// true jika data baru tersimpan di cache lokal dan belum tersinkron ke server.
  final bool isPending;

  factory Activity.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Activity(
      id: doc.id,
      category: d['category'] as String? ?? '',
      type: d['type'] as String? ?? '',
      amount: (d['amount'] as num?)?.toDouble() ?? 0,
      unit: d['unit'] as String? ?? '',
      emissionKg: (d['emissionKg'] as num?)?.toDouble() ?? 0,
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: d['note'] as String? ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      isPending: doc.metadata.hasPendingWrites,
    );
  }

  Map<String, dynamic> toMap() => {
        'category': category,
        'type': type,
        'amount': amount,
        'unit': unit,
        'emissionKg': emissionKg,
        'date': Timestamp.fromDate(date),
        'note': note,
      };

  Activity copyWith({
    String? id,
    String? category,
    String? type,
    double? amount,
    String? unit,
    double? emissionKg,
    DateTime? date,
    String? note,
  }) {
    return Activity(
      id: id ?? this.id,
      category: category ?? this.category,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      emissionKg: emissionKg ?? this.emissionKg,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt,
      isPending: isPending,
    );
  }
}
