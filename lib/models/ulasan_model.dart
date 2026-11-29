import 'package:cloud_firestore/cloud_firestore.dart';

/// Koleksi `reviews`. ID dokumen = ID pesanan, jadi satu pesanan hanya
/// bisa diulas satu kali.
class UlasanModel {
  final String id;
  final String orderId;
  final String userId;
  final String userNama;
  final String kantinId;
  final String kantinNama;
  final int rating;
  final String komentar;
  final DateTime createdAt;

  const UlasanModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.userNama,
    required this.kantinId,
    required this.kantinNama,
    required this.rating,
    required this.komentar,
    required this.createdAt,
  });

  factory UlasanModel.fromMap(Map<String, dynamic> d, String id) {
    final ts = d['createdAt'];
    return UlasanModel(
      id: id,
      orderId: (d['orderId'] as String?) ?? id,
      userId: (d['userId'] as String?) ?? '',
      userNama: (d['userNama'] as String?) ?? 'Mahasiswa',
      kantinId: (d['kantinId'] as String?) ?? '',
      kantinNama: (d['kantinNama'] as String?) ?? '',
      rating: (d['rating'] as num?)?.toInt() ?? 0,
      komentar: (d['komentar'] as String?) ?? '',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}
