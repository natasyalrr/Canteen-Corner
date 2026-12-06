import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/jam_buka.dart';

/// Pengaturan kantin oleh penjual (koleksi `kantins`).
///
/// Saat ini hanya jam buka. Hak akses: hanya pemilik kantin
/// (`ownerUid` sama dengan uid yang login) yang boleh mengubah dokumennya,
/// lihat `ownsKantin` di firestore.rules.
class KantinService {
  final _db = FirebaseFirestore.instance;

  /// Pesan kesalahan untuk teks jam buka [teks], atau null kalau valid.
  /// Bisa dipakai langsung oleh `validator` di form.
  static String? pesanKesalahanJamBuka(String teks) =>
      JamBuka.pesanKesalahan(teks);

  /// Mengubah jam buka kantin [kantinId], mis. "07.00 - 16.00".
  /// Melempar [ArgumentError] (pesan berbahasa Indonesia) bila tidak valid.
  Future<void> ubahJamBuka(String kantinId, String teks) async {
    if (kantinId.trim().isEmpty) throw ArgumentError('Kantin belum dipilih');
    final pesan = pesanKesalahanJamBuka(teks);
    if (pesan != null) throw ArgumentError(pesan);
    await _db
        .collection('kantins')
        .doc(kantinId)
        .update({'jamBuka': teks.trim()});
  }
}
