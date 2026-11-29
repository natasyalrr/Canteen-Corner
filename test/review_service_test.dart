import 'package:canteen_corner/models/ulasan_model.dart';
import 'package:canteen_corner/services/review_service.dart';
import 'package:flutter_test/flutter_test.dart';

UlasanModel _ulasan(int rating) => UlasanModel(
      id: 'o$rating',
      orderId: 'o$rating',
      userId: 'u1',
      userNama: 'Ocha',
      kantinId: 'k1',
      kantinNama: 'Kantin Pusat',
      rating: rating,
      komentar: '',
      createdAt: DateTime(2026, 11, 25),
    );

void main() {
  group('ReviewService.pesanKesalahan', () {
    test('rating di luar 1-5 ditolak', () {
      expect(ReviewService.pesanKesalahan(rating: 0, komentar: ''), isNotNull);
      expect(ReviewService.pesanKesalahan(rating: 6, komentar: ''), isNotNull);
    });

    test('rating 1 sampai 5 dengan komentar kosong diterima', () {
      for (var r = 1; r <= 5; r++) {
        expect(ReviewService.pesanKesalahan(rating: r, komentar: ''), isNull);
      }
    });

    test('komentar terlalu panjang ditolak', () {
      final panjang = 'a' * (ReviewService.maxKomentar + 1);
      expect(ReviewService.pesanKesalahan(rating: 5, komentar: panjang),
          contains('maksimal'));
    });

    test('komentar tepat di batas diterima', () {
      final pas = 'a' * ReviewService.maxKomentar;
      expect(ReviewService.pesanKesalahan(rating: 5, komentar: pas), isNull);
    });
  });

  group('ReviewService.rataRata', () {
    test('tanpa ulasan = null', () {
      expect(ReviewService.rataRata([]), isNull);
    });

    test('rata-rata rating', () {
      expect(ReviewService.rataRata([_ulasan(5), _ulasan(4), _ulasan(3)]), 4.0);
      expect(ReviewService.rataRata([_ulasan(5), _ulasan(4)]), 4.5);
    });
  });
}
