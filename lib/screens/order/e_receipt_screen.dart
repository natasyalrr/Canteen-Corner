import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../../models/order_model.dart';
import '../../theme/app_theme.dart';
import '../../theme/status_colors.dart';
import '../../utils/format.dart';
import '../../utils/struk_pdf.dart';
import '../../utils/struk_teks.dart';
import '../../widgets/hiasan.dart';

/// E-Receipt: struk digital pesanan yang sudah dibayar.
class EReceiptScreen extends StatelessWidget {
  final OrderModel order;

  const EReceiptScreen({super.key, required this.order});

  Future<void> _salin(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: buatTeksStruk(order)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Struk berhasil disalin')));
  }

  /// Membuat PDF struk lalu mengunduhnya (Chrome: file terunduh,
  /// Android: muncul menu simpan/bagikan).
  Future<void> _unduhPdf(BuildContext context) async {
    try {
      final bytes = await buatPdfStruk(order);
      await Printing.sharePdf(bytes: bytes, filename: namaFilePdf(order));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat PDF. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarCC(title: const Text('E-Receipt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              color: Colors.white,
              child: Column(
                children: [
                  _Kepala(order: order),
                  const _Perforasi(),
                  _Badan(order: order),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _unduhPdf(context),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Unduh PDF'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _salin(context),
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Salin Struk'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bagian atas struk: tanda berhasil, tanggal, dan kode pesanan.
class _Kepala extends StatelessWidget {
  final OrderModel order;

  const _Kepala({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pembayaran Berhasil',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatTanggal(order.createdAt),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const Text('Kode Pesanan', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              order.kodePesanan,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Garis putus-putus dengan lekukan di kiri-kanan (seperti sobekan tiket).
class _Perforasi extends StatelessWidget {
  const _Perforasi();

  static const _separuh = SizedBox(
    width: 12,
    height: 24,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
      ),
    ),
  );

  static const _separuhKanan = SizedBox(
    width: 12,
    height: 24,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.horizontal(left: Radius.circular(12)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _separuh,
        const SizedBox(width: 8),
        const Expanded(child: _GarisPutus()),
        const SizedBox(width: 8),
        _separuhKanan,
      ],
    );
  }
}

class _GarisPutus extends StatelessWidget {
  const _GarisPutus();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const lebar = 6.0;
        const jarak = 4.0;
        final jumlah = (c.maxWidth / (lebar + jarak)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < jumlah; i++)
              Container(width: lebar, height: 1.5, color: Colors.grey.shade300),
          ],
        );
      },
    );
  }
}

/// Bagian bawah struk: rincian, daftar item, dan total.
class _Badan extends StatelessWidget {
  final OrderModel order;

  const _Badan({required this.order});

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisStatusBayar() {
    final s = order.statusBayar;
    final warna = s == PaymentStatus.lunas
        ? AppStatusColors.success
        : s == PaymentStatus.belumBayar
        ? AppStatusColors.warning
        : AppStatusColors.danger;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Status bayar', style: TextStyle(color: Colors.grey)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              labelStatusBayar(s).toUpperCase(),
              style: TextStyle(
                color: warna,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _baris('Kantin', o.kantinNama),
          _baris('Jenis pesanan', TipePesanan.label(o.tipePesanan)),
          _baris('Jam ambil', o.jamAmbil),
          _baris('Metode bayar', PaymentMethod.label(o.metodeBayar)),
          _barisStatusBayar(),
          const Divider(height: 28),
          const Text(
            'Rincian Pesanan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final item in o.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.qty}x',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.nama),
                        if (item.catatan.trim().isNotEmpty)
                          Text(
                            'Catatan: ${item.catatan.trim()}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(formatRupiah(item.subtotal)),
                ],
              ),
            ),
          const Divider(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                formatRupiah(o.total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Simpan struk ini sebagai bukti pembayaran.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
