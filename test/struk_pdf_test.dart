// Tes pembuatan PDF E-Receipt (tanpa Firebase).
import 'package:canteen_corner/models/order_model.dart';
import 'package:canteen_corner/utils/struk_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

OrderModel _pesanan({String kode = 'CC-042', int jumlahItem = 2}) => OrderModel(
      id: 'o1',
      userId: 'u1',
      kantinId: 'k1',
      kantinNama: 'Kantin Pusat',
      items: [
        for (var i = 0; i < jumlahItem; i++)
          OrderItem(
            menuId: 'm$i',
            nama: 'Menu $i',
            harga: 10000,
            qty: 1,
            catatan: i == 0 ? 'tidak pedas' : '',
          ),
      ],
      total: 10000 * jumlahItem,
      metodeBayar: PaymentMethod.qris,
      statusBayar: PaymentStatus.lunas,
      statusOrder: OrderStatus.selesai,
      kodePesanan: kode,
      tipePesanan: TipePesanan.makanDiTempat,
      jamAmbil: 'Secepatnya',
      expiresAt: null,
      createdAt: DateTime(2026, 11, 25, 9, 5),
    );

void main() {
  group('namaFilePdf', () {
    test('memakai kode pesanan', () {
      expect(namaFilePdf(_pesanan()), 'E-Receipt-CC-042.pdf');
    });

    test('karakter tidak aman diganti garis bawah', () {
      expect(namaFilePdf(_pesanan(kode: 'CC 04/2')), 'E-Receipt-CC_04_2.pdf');
    });
  });

  group('buatPdfStruk', () {
    test('menghasilkan berkas PDF yang valid', () async {
      final bytes = await buatPdfStruk(_pesanan());
      expect(bytes, isNotEmpty);
      // Semua PDF diawali "%PDF".
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('pesanan dengan banyak item tetap berhasil dibuat', () async {
      final bytes = await buatPdfStruk(_pesanan(jumlahItem: 40));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
