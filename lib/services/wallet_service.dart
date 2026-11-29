import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../utils/format.dart';

/// Saldo KantinPay (simulasi): field `saldo` (rupiah, int) pada `users/{uid}`.
/// Dokumen lama tanpa field `saldo` dianggap bersaldo 0.
///
/// Pemakaian saldo untuk membayar pesanan dan pengembalian saldo (refund)
/// ada di OrderService supaya terjadi dalam satu transaksi dengan pesanannya.
class WalletService {
  static const minTopUp = 10000;
  static const maxTopUp = 500000;
  static const pilihanNominal = [20000, 50000, 100000, 200000];

  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userRef() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Pengguna belum login');
    return _db.collection('users').doc(uid);
  }

  /// Saldo dari data dokumen `users` (0 jika belum ada).
  static int saldoDari(Map<String, dynamic>? data) =>
      (data?['saldo'] as num?)?.toInt() ?? 0;

  /// Pesan kesalahan untuk nominal top up (null = valid).
  static String? pesanKesalahanTopUp(int? nominal) {
    if (nominal == null) return 'Masukkan nominal top up';
    if (nominal < minTopUp) return 'Minimal top up ${formatRupiah(minTopUp)}';
    if (nominal > maxTopUp) return 'Maksimal top up ${formatRupiah(maxTopUp)}';
    return null;
  }

  /// Saldo pengguna yang sedang login, diperbarui real-time.
  Stream<int> streamSaldo() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(0);
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((d) => saldoDari(d.data()));
  }

  /// Menambah saldo (simulasi, tanpa penyedia pembayaran sungguhan).
  /// Mengembalikan saldo baru.
  Future<int> topUp(int nominal) async {
    final pesan = pesanKesalahanTopUp(nominal);
    if (pesan != null) throw ArgumentError(pesan);

    final ref = _userRef();
    return _db.runTransaction<int>((tx) async {
      final snap = await tx.get(ref);
      final baru = saldoDari(snap.data()) + nominal;
      tx.update(ref, {'saldo': baru});
      return baru;
    });
  }
}
