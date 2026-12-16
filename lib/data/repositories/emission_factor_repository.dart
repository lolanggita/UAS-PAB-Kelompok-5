import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/emission_factor.dart';

/// Membaca koleksi emission_factors yang dikelola admin lewat Firebase Console
/// (Anggota 3). Hanya baca; penulisan diblokir Security Rules.
class EmissionFactorRepository {
  EmissionFactorRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<EmissionFactor>> watchAll() => _db
      .collection('emission_factors')
      .snapshots()
      .map((s) => s.docs.map(EmissionFactor.fromDoc).toList());
}
