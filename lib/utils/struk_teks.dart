import '../models/order_model.dart';
import 'format.dart';

/// Pesanan yang sudah dibayar (lunas) dan tidak batal/kedaluwarsa
/// boleh punya E-Receipt.
bool bisaLihatStruk(OrderModel o) =>
    o.statusBayar == PaymentStatus.lunas &&
    o.statusOrder != OrderStatus.dibatalkan &&
    o.statusOrder != OrderStatus.kedaluwarsa;

/// Ulasan hanya untuk pesanan yang sudah Selesai.
bool bisaDiulas(OrderModel o) => o.statusOrder == OrderStatus.selesai;

/// Label `statusBayar` untuk ditampilkan di struk.
String labelStatusBayar(String s) {
  switch (s) {
    case PaymentStatus.lunas:
      return 'Lunas';
    case PaymentStatus.belumBayar:
      return 'Belum bayar';
    case PaymentStatus.kedaluwarsa:
      return 'Kedaluwarsa';
    default:
      return s;
  }
}

/// Teks struk polos (untuk tombol Salin Struk), contoh:
///
/// ```
/// E-RECEIPT CANTEENCORNER
/// ...
/// 2x Nasi Goreng - Rp 30.000
///    Catatan: tidak pedas
/// TOTAL : Rp 30.000
/// ```
String buatTeksStruk(OrderModel o) {
  final b = StringBuffer();
  b.writeln('E-RECEIPT CANTEENCORNER');
  b.writeln('=======================');
  b.writeln('Kode pesanan : ${o.kodePesanan}');
  b.writeln('Tanggal      : ${formatTanggal(o.createdAt)}');
  b.writeln('Kantin       : ${o.kantinNama}');
  b.writeln('Jenis        : ${TipePesanan.label(o.tipePesanan)}');
  b.writeln('Jam ambil    : ${o.jamAmbil}');
  b.writeln('Metode bayar : ${PaymentMethod.label(o.metodeBayar)}');
  b.writeln('Status bayar : ${labelStatusBayar(o.statusBayar)}');
  b.writeln('-----------------------');
  for (final item in o.items) {
    b.writeln('${item.qty}x ${item.nama} - ${formatRupiah(item.subtotal)}');
    if (item.catatan.trim().isNotEmpty) {
      b.writeln('   Catatan: ${item.catatan.trim()}');
    }
  }
  b.writeln('-----------------------');
  b.write('TOTAL : ${formatRupiah(o.total)}');
  return b.toString();
}
