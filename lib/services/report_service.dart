import '../models/order_model.dart';

class ReportService {
  // Menentukan pesanan yang boleh dihitung sebagai penjualan.
  static bool termasukPenjualan(OrderModel order) {
    const statusPenjualan = [
      OrderStatus.dibayar,
      OrderStatus.diproses,
      OrderStatus.siapDiambil,
      OrderStatus.selesai,
    ];

    return order.statusBayar == PaymentStatus.lunas &&
        statusPenjualan.contains(order.statusOrder);
  }

  // Menghitung seluruh pendapatan.
  static int totalPendapatan(List<OrderModel> pesanan) {
    return pesanan
        .where(termasukPenjualan)
        .fold(0, (total, order) => total + order.total);
  }

  // Menghitung pendapatan pada tanggal tertentu.
  static int pendapatanHariIni(List<OrderModel> pesanan, DateTime sekarang) {
    return pesanan
        .where(termasukPenjualan)
        .where(
          (order) =>
              order.createdAt.year == sekarang.year &&
              order.createdAt.month == sekarang.month &&
              order.createdAt.day == sekarang.day,
        )
        .fold(0, (total, order) => total + order.total);
  }

  // Menghitung jumlah pesanan yang termasuk penjualan.
  static int jumlahPesanan(List<OrderModel> pesanan) {
    return pesanan.where(termasukPenjualan).length;
  }

  // Menghitung pendapatan untuk 7 hari terakhir.
  static Map<DateTime, int> pendapatanTujuhHari(
    List<OrderModel> pesanan,
    DateTime sekarang,
  ) {
    final hasil = <DateTime, int>{};

    for (int i = 6; i >= 0; i--) {
      final tanggal = DateTime(sekarang.year, sekarang.month, sekarang.day - i);
      hasil[tanggal] = 0;
    }

    for (final order in pesanan.where(termasukPenjualan)) {
      final tanggal = DateTime(
        order.createdAt.year,
        order.createdAt.month,
        order.createdAt.day,
      );

      if (hasil.containsKey(tanggal)) {
        hasil[tanggal] = hasil[tanggal]! + order.total;
      }
    }

    return hasil;
  }

  // Menghitung jumlah item terjual berdasarkan ID menu.
  static Map<String, int> menuTerlaris(List<OrderModel> pesanan) {
    final hasil = <String, int>{};

    for (final order in pesanan.where(termasukPenjualan)) {
      for (final item in order.items) {
        hasil[item.menuId] = (hasil[item.menuId] ?? 0) + item.qty;
      }
    }

    return hasil;
  }
}
