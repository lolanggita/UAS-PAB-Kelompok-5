import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/activity.dart';

/// Repository koleksi users/{uid}/activities (Anggota 1).
class ActivityRepository {
  ActivityRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('activities');

  /// Stream aktivitas sejak [from], terbaru di atas.
  /// includeMetadataChanges agar status "belum tersinkron" ikut diperbarui.
  Stream<List<Activity>> watchSince(String uid, DateTime from) {
    return _col(uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .orderBy('date', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((s) => s.docs.map(Activity.fromDoc).toList());
  }

  /// Kontrak untuk Anggota 3 (Tabel VI.2): ambil aktivitas per rentang tanggal.
  Future<List<Activity>> fetchRange(
    String uid,
    DateTime from,
    DateTime to,
  ) async {
    final snap = await _col(uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('date', isLessThan: Timestamp.fromDate(to))
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map(Activity.fromDoc).toList();
  }

  /// Tambah aktivitas. Id dokumen dibuat di sisi klien sehingga penulisan
  /// ulang tidak pernah menghasilkan duplikasi (TC-12).
  Future<void> add(String uid, Activity activity) async {
    final ref = _col(uid).doc();
    final data = {
      ...activity.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    };
    // Tidak di-await: saat offline, Future set() baru selesai setelah server
    // mengonfirmasi. Data langsung masuk cache lokal dan tampil di UI,
    // lalu otomatis tersinkron ketika koneksi kembali.
    _fireAndForget(ref.set(data), 'tambah');
  }

  Future<void> update(String uid, Activity activity) async {
    final ref = _col(uid).doc(activity.id);
    _fireAndForget(ref.update(activity.toMap()), 'ubah');
  }

  Future<void> delete(String uid, String activityId) async {
    final ref = _col(uid).doc(activityId);
    _fireAndForget(ref.delete(), 'hapus');
  }

  void _fireAndForget(Future<void> op, String label) {
    op.catchError((Object e) {
      debugPrint('Gagal $label aktivitas di server: $e');
    });
  }
}
