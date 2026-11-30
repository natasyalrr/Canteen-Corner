import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/order_model.dart';
import 'format.dart';
import 'struk_teks.dart';

const _primary = PdfColor.fromInt(0xFF16697A);
const _latar = PdfColor.fromInt(0xFFEDE7E3);
const _sukses = PdfColor.fromInt(0xFF2E7D32);

/// Nama file PDF struk, contoh: `E-Receipt-CC-042.pdf`.
String namaFilePdf(OrderModel o) {
  final aman = o.kodePesanan.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  return 'E-Receipt-$aman.pdf';
}

/// Membuat PDF E-Receipt (isinya sama dengan layar E-Receipt).
Future<Uint8List> buatPdfStruk(OrderModel o) async {
  final doc = pw.Document(title: 'E-Receipt ${o.kodePesanan}');

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a5,
      margin: const pw.EdgeInsets.all(28),
      build: (context) => [
        pw.Center(
          child: pw.Text(
            'CANTEENCORNER',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: _primary,
              letterSpacing: 2,
            ),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            'E-Receipt',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: _primary,
            ),
          ),
        ),
        pw.Center(
          child: pw.Text(
            'Pembayaran Berhasil',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
        ),
        pw.SizedBox(height: 14),
        pw.Center(
          child: pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: pw.BoxDecoration(
              color: _latar,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Text(
              o.kodePesanan,
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: _primary,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        pw.SizedBox(height: 14),
        _baris('Tanggal', formatTanggal(o.createdAt)),
        _baris('Kantin', o.kantinNama),
        _baris('Jenis pesanan', TipePesanan.label(o.tipePesanan)),
        _baris('Jam ambil', o.jamAmbil),
        _baris('Metode bayar', PaymentMethod.label(o.metodeBayar)),
        _baris(
          'Status bayar',
          labelStatusBayar(o.statusBayar).toUpperCase(),
          warna: o.statusBayar == PaymentStatus.lunas ? _sukses : null,
          tebal: true,
        ),
        pw.Divider(thickness: 0.5, color: PdfColors.grey500),
        pw.Text(
          'Rincian Pesanan',
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        for (final item in o.items) _item(item),
        pw.Divider(thickness: 0.5, color: PdfColors.grey500),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Total',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              formatRupiah(o.total),
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: _primary,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Center(
          child: pw.Text(
            'Simpan struk ini sebagai bukti pembayaran.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _baris(
  String label,
  String nilai, {
  PdfColor? warna,
  bool tebal = false,
}) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Text(
            nilai,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: tebal ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: warna,
            ),
          ),
        ),
      ],
    ),
  );
}

pw.Widget _item(OrderItem item) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 24,
          child: pw.Text(
            '${item.qty}x',
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(item.nama, style: const pw.TextStyle(fontSize: 10)),
              if (item.catatan.trim().isNotEmpty)
                pw.Text(
                  'Catatan: ${item.catatan.trim()}',
                  style: pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey600,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
            ],
          ),
        ),
        pw.Text(
          formatRupiah(item.subtotal),
          style: const pw.TextStyle(fontSize: 10),
        ),
      ],
    ),
  );
}
