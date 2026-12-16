import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tip.dart';
import '../seed/default_tips.dart';

/// Membaca koleksi tips (Anggota 2). Bila koleksi kosong, pakai tips bawaan.
class TipRepository {
  TipRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<Tip>> watchAll() =>
      _db.collection('tips').snapshots().map((s) {
        final tips = s.docs.map(Tip.fromDoc).toList();
        return tips.isEmpty ? defaultTips : tips;
      });
}
