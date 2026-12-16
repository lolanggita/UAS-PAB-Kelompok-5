import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/emission_factor.dart';
import '../data/repositories/emission_factor_repository.dart';
import '../services/emission_service.dart';

/// Menyediakan EmissionService ke UI (Anggota 3).
/// Faktor emisi diambil dari Firestore; bila kosong/offline, memakai nilai bawaan.
class EmissionProvider extends ChangeNotifier {
  EmissionProvider(this._repo);

  final EmissionFactorRepository _repo;
  final EmissionService service = EmissionService();
  StreamSubscription<List<EmissionFactor>>? _sub;
  String? _uid;
  bool _usingRemote = false;

  /// true bila faktor emisi berasal dari Firestore (bukan nilai bawaan).
  bool get usingRemoteFactors => _usingRemote;

  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    if (uid == null) return;
    _sub = _repo.watchAll().listen(
      (factors) {
        if (factors.isNotEmpty) {
          service.updateFactors(factors);
          _usingRemote = true;
        }
        notifyListeners();
      },
      onError: (Object e) => debugPrint('Faktor emisi gagal dimuat: $e'),
    );
  }

  double hitung(String tipe, double jumlah) => service.hitung(tipe, jumlah);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
