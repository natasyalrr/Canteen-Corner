import 'package:flutter_test/flutter_test.dart';

import 'package:canteen_corner/models/order_model.dart';
import 'package:canteen_corner/services/report_service.dart';

OrderModel buatPesanan({
  required String id,
  int total = 20000,
  String statusBayar = PaymentStatus.lunas,
  String statusOrder = OrderStatus.selesai,
  DateTime? createdAt,
  List<OrderItem> items = const [],
}) {
  return OrderModel(
    id: id,
    userId: 'user1',
    kantinId: 'kantin1',
    kantinNama: 'Kantin Test',
    items: items,
    total: total,
    metodeBayar: PaymentMethod.kantinpay,
    statusBayar: statusBayar,
    statusOrder: statusOrder,
    kodePesanan: 'K$id',
    tipePesanan: TipePesanan.makanDiTempat,
    jamAmbil: 'Secepatnya',
    expiresAt: null,
    createdAt: createdAt ?? DateTime(2026, 11, 30),
  );
}

void main() {
  group('ReportService', () {
    test('Pesanan lunas dengan status penjualan dihitung', () {
      final statuses = [
        OrderStatus.dibayar,
        OrderStatus.diproses,
        OrderStatus.siapDiambil,
        OrderStatus.selesai,
      ];

      for (final status in statuses) {
        final order = buatPesanan(id: status, statusOrder: status);

        expect(ReportService.termasukPenjualan(order), isTrue);
      }
    });

    test('Pesanan belum dibayar dan dibatalkan tidak dihitung', () {
      final belumBayar = buatPesanan(
        id: '1',
        statusBayar: PaymentStatus.belumBayar,
      );

      final dibatalkan = buatPesanan(
        id: '2',
        statusOrder: OrderStatus.dibatalkan,
      );

      expect(ReportService.termasukPenjualan(belumBayar), isFalse);
      expect(ReportService.termasukPenjualan(dibatalkan), isFalse);
    });

    test('Total pendapatan hanya menjumlahkan penjualan valid', () {
      final pesanan = [
        buatPesanan(id: '1', total: 20000),
        buatPesanan(id: '2', total: 15000),
        buatPesanan(id: '3', total: 10000, statusOrder: OrderStatus.dibatalkan),
        buatPesanan(
          id: '4',
          total: 5000,
          statusBayar: PaymentStatus.belumBayar,
        ),
      ];

      expect(ReportService.totalPendapatan(pesanan), 35000);
    });

    test('Pendapatan hari ini hanya menghitung tanggal yang sama', () {
      final pesanan = [
        buatPesanan(
          id: '1',
          total: 20000,
          createdAt: DateTime(2026, 11, 30, 8),
        ),
        buatPesanan(
          id: '2',
          total: 15000,
          createdAt: DateTime(2026, 11, 29, 23),
        ),
      ];

      final hasil = ReportService.pendapatanHariIni(
        pesanan,
        DateTime(2026, 11, 30, 15),
      );

      expect(hasil, 20000);
    });

    test('Jumlah pesanan hanya menghitung penjualan valid', () {
      final pesanan = [
        buatPesanan(id: '1'),
        buatPesanan(id: '2'),
        buatPesanan(id: '3', statusOrder: OrderStatus.dibatalkan),
      ];

      expect(ReportService.jumlahPesanan(pesanan), 2);
    });

    test('Grafik pendapatan berisi tujuh hari', () {
      final sekarang = DateTime(2026, 11, 30);

      final pesanan = [
        buatPesanan(
          id: '1',
          total: 10000,
          createdAt: DateTime(2026, 11, 30, 10),
        ),
        buatPesanan(
          id: '2',
          total: 15000,
          createdAt: DateTime(2026, 11, 29, 10),
        ),
        buatPesanan(
          id: '3',
          total: 50000,
          createdAt: DateTime(2026, 11, 23, 10),
        ),
      ];

      final hasil = ReportService.pendapatanTujuhHari(pesanan, sekarang);

      expect(hasil.length, 7);
      expect(hasil[DateTime(2026, 11, 30)], 10000);
      expect(hasil[DateTime(2026, 11, 29)], 15000);
      expect(hasil.containsKey(DateTime(2026, 11, 23)), isFalse);
    });

    test('Menu terlaris dihitung berdasarkan jumlah item', () {
      final pesanan = [
        buatPesanan(
          id: '1',
          items: [
            OrderItem(menuId: 'm1', nama: 'Nasi Goreng', harga: 15000, qty: 2),
            OrderItem(menuId: 'm2', nama: 'Es Teh', harga: 5000, qty: 1),
          ],
        ),
        buatPesanan(
          id: '2',
          items: [
            OrderItem(menuId: 'm1', nama: 'Nasi Goreng', harga: 15000, qty: 3),
          ],
        ),
        buatPesanan(
          id: '3',
          statusOrder: OrderStatus.dibatalkan,
          items: [
            OrderItem(menuId: 'm1', nama: 'Nasi Goreng', harga: 15000, qty: 10),
          ],
        ),
      ];

      final hasil = ReportService.menuTerlaris(pesanan);

      expect(hasil['m1'], 5);
      expect(hasil['m2'], 1);
    });
  });
}
