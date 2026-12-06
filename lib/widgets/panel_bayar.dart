import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/order_model.dart';
import '../services/pemilih_gambar.dart';
import '../theme/app_theme.dart';
import '../theme/status_colors.dart';
import '../utils/format.dart';
import '../utils/gambar_data.dart';
import '../utils/info_bayar.dart';
import 'hiasan.dart';
import 'qris_palsu.dart';

/// Rincian pembayaran untuk QRIS / E-Wallet / Transfer Bank (simulasi):
/// QR atau daftar rekening, ditambah kolom unggah bukti pembayaran.
class PanelBayar extends StatelessWidget {
  final String metode;
  final int total;
  final String seed;
  final String? pilihan;
  final ValueChanged<String> onPilih;
  final GambarTerpilih? bukti;
  final bool memilihBukti;
  final VoidCallback onUnggah;
  final VoidCallback onHapusBukti;

  const PanelBayar({
    super.key,
    required this.metode,
    required this.total,
    required this.seed,
    required this.pilihan,
    required this.onPilih,
    required this.bukti,
    required this.memilihBukti,
    required this.onUnggah,
    required this.onHapusBukti,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: dekorasiKartu(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (metode == PaymentMethod.qris) _qris(context),
          if (InfoBayar.perluPilihRekening(metode)) _rekening(context),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          _unggahBukti(context),
        ],
      ),
    );
  }

  Widget _qris(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Scan kode QR dengan aplikasi pembayaran apa pun',
          style: TextStyle(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Center(child: QrisPalsu(seed: seed)),
        const SizedBox(height: 10),
        Text(
          'Nominal ${formatRupiah(total)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Kode QR contoh (simulasi), tidak dapat dipindai.',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _rekening(BuildContext context) {
    final daftar = InfoBayar.daftarUntuk(metode);
    final judul = metode == PaymentMethod.ewallet
        ? 'Pilih e-wallet tujuan'
        : 'Pilih bank tujuan transfer';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(judul, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        for (final r in daftar) _barisRekening(context, r),
        const SizedBox(height: 4),
        Text(
          'Nominal transfer ${formatRupiah(total)}. '
          'Nomor di atas hanya contoh (simulasi).',
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _barisRekening(BuildContext context, RekeningBayar r) {
    final terpilih = pilihan == r.kode;
    return GestureDetector(
      onTap: () => onPilih(r.kode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: terpilih
              ? AppColors.accent.withValues(alpha: 0.25)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: terpilih ? AppColors.primary : const Color(0xFFDDDDDD),
            width: terpilih ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  terpilih ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: terpilih ? AppColors.primary : Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  r.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: terpilih
                  ? Padding(
                      padding: const EdgeInsets.only(top: 10, left: 30),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.nomor,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  'a.n. ${r.atasNama}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: r.nomorPolos),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Nomor ${r.nama} disalin'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('Salin'),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unggahBukti(BuildContext context) {
    final b = bukti;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bukti pembayaran',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        const Text(
          'Unggah tangkapan layar / foto bukti bayar (JPG atau PNG).',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: b == null
              ? InkWell(
                  key: const ValueKey('kosong'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: memilihBukti ? null : onUnggah,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.secondary,
                        width: 1.5,
                      ),
                    ),
                    child: memilihBukti
                        ? const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : const Column(
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 36,
                                color: AppColors.primary,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Ketuk untuk memilih bukti pembayaran',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                )
              : Column(
                  key: const ValueKey('ada'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        color: Colors.black12,
                        child: Image.memory(b.bytes, fit: BoxFit.contain),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 16,
                          color: AppStatusColors.success,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            b.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        TextButton(
                          onPressed: memilihBukti ? null : onUnggah,
                          child: const Text('Ganti'),
                        ),
                        TextButton(
                          onPressed: onHapusBukti,
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: AppStatusColors.danger),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Dialog penjual untuk melihat bukti pembayaran (data URI JPG/PNG).
Future<void> lihatBuktiBayar(BuildContext context, String dataUri) {
  final Uint8List? bytes = GambarData.dariDataUri(dataUri);
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Bukti Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: bytes == null
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Gambar tidak dapat ditampilkan.'),
                    )
                  : InteractiveViewer(
                      child: Image.memory(bytes, fit: BoxFit.contain),
                    ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    ),
  );
}
