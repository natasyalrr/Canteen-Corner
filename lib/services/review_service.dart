import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/order_model.dart';
import '../models/ulasan_model.dart';

/// Ulasan pesanan (koleksi `reviews`, ID dokumen = ID pesanan).
class ReviewService {
  static const maxKomentar = 300;

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('reviews');

  /// Pesan kesalahan untuk isi ulasan (null = valid).
  /// Aturan yang sama diperiksa di firestore.rules.
  static String? pesanKesalahan({
    required int rating,
    required String komentar,
  }) {
    if (rating < 1 || rating > 5) return 'Pilih rating 1 sampai 5 bintang';
    if (komentar.trim().length > maxKomentar) {
      return 'Komentar maksimal $maxKomentar karakter';
    }
    return null;
  }

  /// Rata-rata rating (null jika belum ada ulasan).
  static double? rataRata(List<UlasanModel> daftar) {
    if (daftar.isEmpty) return null;
    final total = daftar.fold<int>(0, (s, u) => s + u.rating);
    return total / daftar.length;
  }

  /// Mahasiswa mengulas pesanannya yang sudah selesai (sekali saja).
  Future<void> kirimUlasan({
    required OrderModel order,
    required int rating,
    String komentar = '',
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Pengguna belum login');
    if (order.userId != uid) {
      throw StateError('Pesanan ini bukan milik kamu.');
    }
    if (order.statusOrder != OrderStatus.selesai) {
      throw StateError('Ulasan hanya untuk pesanan yang sudah selesai.');
    }
    final pesan = pesanKesalahan(rating: rating, komentar: komentar);
    if (pesan != null) throw ArgumentError(pesan);

    final user = await _db.collection('users').doc(uid).get();
    final nama = (user.data()?['nama'] as String?)?.trim() ?? '';

    await _col.doc(order.id).set({
      'orderId': order.id,
      'userId': uid,
      'userNama': nama.isEmpty ? 'Mahasiswa' : nama,
      'kantinId': order.kantinId,
      'kantinNama': order.kantinNama,
      'rating': rating,
      'komentar': komentar.trim(),
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// Ulasan satu pesanan (null jika belum diulas).
  Stream<UlasanModel?> streamUlasanPesanan(String orderId) {
    return _col.doc(orderId).snapshots().map((d) {
      final data = d.data();
      if (!d.exists || data == null) return null;
      return UlasanModel.fromMap(data, d.id);
    });
  }

  /// Semua ulasan satu kantin, terbaru di atas
  /// (diurutkan di aplikasi supaya tidak butuh composite index).
  Stream<List<UlasanModel>> streamUlasanKantin(String kantinId) {
    return _col.where('kantinId', isEqualTo: kantinId).snapshots().map((s) {
      final list =
          s.docs.map((d) => UlasanModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
