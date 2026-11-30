// Tes teks struk dan aturan tombol E-Receipt/Ulasan (tanpa Firebase).
import 'package:canteen_corner/models/order_model.dart';
import 'package:canteen_corner/utils/struk_teks.dart';
import 'package:flutter_test/flutter_test.dart';

OrderModel _pesanan({
  String statusOrder = OrderStatus.selesai,
  String statusBayar = PaymentStatus.lunas,
  String metode = PaymentMethod.qris,
  List<OrderItem>? items,
}) {
  final daftar = items ??
      const [
        OrderItem(
          menuId: 'm1',
          nama: 'Nasi Goreng',
          harga: 15000,
          qty: 2,
          catatan: 'tidak pedas',
        ),
        OrderItem(menuId: 'm2', nama: 'Es Teh', harga: 5000, qty: 1),
      ];
  return OrderModel(
    id: 'o1',
    userId: 'u1',
    kantinId: 'k1',
    kantinNama: 'Kantin Pusat',
    items: daftar,
    total: daftar.fold<int>(0, (s, i) => s + i.subtotal),
    metodeBayar: metode,
    statusBayar: statusBayar,
    statusOrder: statusOrder,
    kodePesanan: 'CC-042',
    tipePesanan: TipePesanan.dibawaPulang,
    jamAmbil: '12.30',
    expiresAt: null,
    createdAt: DateTime(2026, 11, 25, 9, 5),
  );
}

void main() {
  group('buatTeksStruk', () {
    test('memuat kode, tanggal, kantin, jenis, jam ambil, metode, status', () {
      final teks = buatTeksStruk(_pesanan());
      expect(teks, contains('Kode pesanan : CC-042'));
      expect(teks, contains('Tanggal      : 25 Nov 2026, 09.05'));
      expect(teks, contains('Kantin       : Kantin Pusat'));
      expect(teks, contains('Jenis        : Dibawa pulang'));
      expect(teks, contains('Jam ambil    : 12.30'));
      expect(teks, contains('Metode bayar : QRIS'));
      expect(teks, contains('Status bayar : Lunas'));
    });

    test('memuat daftar item, catatan, dan total', () {
      final teks = buatTeksStruk(_pesanan());
      expect(teks, contains('2x Nasi Goreng - Rp 30.000'));
      expect(teks, contains('   Catatan: tidak pedas'));
      expect(teks, contains('1x Es Teh - Rp 5.000'));
      expect(teks, contains('TOTAL : Rp 35.000'));
    });

    test('item tanpa catatan tidak menampilkan baris catatan', () {
      final teks = buatTeksStruk(_pesanan(items: const [
        OrderItem(menuId: 'm2', nama: 'Es Teh', harga: 5000, qty: 1),
      ]));
      expect(teks, isNot(contains('Catatan')));
      expect(teks, endsWith('TOTAL : Rp 5.000'));
    });

    test('catatan yang hanya spasi dianggap kosong', () {
      final teks = buatTeksStruk(_pesanan(items: const [
        OrderItem(
            menuId: 'm2', nama: 'Es Teh', harga: 5000, qty: 1, catatan: '  '),
      ]));
      expect(teks, isNot(contains('Catatan')));
    });

    test('metode KantinPay tampil sebagai KantinPay', () {
      final teks = buatTeksStruk(_pesanan(metode: PaymentMethod.kantinpay));
      expect(teks, contains('Metode bayar : KantinPay'));
    });
  });

  group('labelStatusBayar', () {
    test('label bahasa Indonesia', () {
      expect(labelStatusBayar(PaymentStatus.lunas), 'Lunas');
      expect(labelStatusBayar(PaymentStatus.belumBayar), 'Belum bayar');
      expect(labelStatusBayar(PaymentStatus.kedaluwarsa), 'Kedaluwarsa');
    });
  });

  group('bisaLihatStruk', () {
    test('pesanan lunas yang berjalan atau selesai boleh punya struk', () {
      for (final s in [
        OrderStatus.dibayar,
        OrderStatus.diproses,
        OrderStatus.siapDiambil,
        OrderStatus.selesai,
      ]) {
        expect(bisaLihatStruk(_pesanan(statusOrder: s)), isTrue, reason: s);
      }
    });

    test('pesanan belum bayar tidak punya struk', () {
      final o = _pesanan(
        statusOrder: OrderStatus.menungguBayar,
        statusBayar: PaymentStatus.belumBayar,
        metode: PaymentMethod.tunai,
      );
      expect(bisaLihatStruk(o), isFalse);
    });

    test('pesanan batal atau kedaluwarsa tidak punya struk', () {
      expect(
          bisaLihatStruk(_pesanan(statusOrder: OrderStatus.dibatalkan)), isFalse);
      expect(bisaLihatStruk(_pesanan(statusOrder: OrderStatus.kedaluwarsa)),
          isFalse);
    });
  });

  group('bisaDiulas', () {
    test('hanya pesanan Selesai yang boleh diulas', () {
      expect(bisaDiulas(_pesanan(statusOrder: OrderStatus.selesai)), isTrue);
      for (final s in [
        OrderStatus.menungguBayar,
        OrderStatus.dibayar,
        OrderStatus.diproses,
        OrderStatus.siapDiambil,
        OrderStatus.dibatalkan,
        OrderStatus.kedaluwarsa,
      ]) {
        expect(bisaDiulas(_pesanan(statusOrder: s)), isFalse, reason: s);
      }
    });
  });
}
