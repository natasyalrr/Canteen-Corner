import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../models/ulasan_model.dart';
import '../screens/order/e_receipt_screen.dart';
import '../screens/order/ulasan_screen.dart';
import '../services/review_service.dart';
import '../theme/app_theme.dart';
import '../utils/struk_teks.dart';

/// Tombol "Lihat E-Receipt" (pesanan lunas) dan "Beri/Lihat Ulasan"
/// (pesanan Selesai). Dipakai di layar Status Pesanan (lebar penuh) dan
/// di kartu Riwayat ([ringkas] = true, dua tombol sebaris).
class AksiStrukUlasan extends StatefulWidget {
  final OrderModel order;
  final bool ringkas;

  const AksiStrukUlasan({super.key, required this.order, this.ringkas = false});

  @override
  State<AksiStrukUlasan> createState() => _AksiStrukUlasanState();
}

class _AksiStrukUlasanState extends State<AksiStrukUlasan> {
  Stream<UlasanModel?>? _ulasan;

  @override
  void initState() {
    super.initState();
    _siapkanStream();
  }

  @override
  void didUpdateWidget(covariant AksiStrukUlasan oldWidget) {
    super.didUpdateWidget(oldWidget);
    _siapkanStream();
  }

  /// Stream ulasan hanya dibuat sekali, dan hanya saat pesanan Selesai
  /// (status pesanan bisa berubah saat layar sedang terbuka).
  void _siapkanStream() {
    if (_ulasan == null && bisaDiulas(widget.order)) {
      _ulasan = ReviewService().streamUlasanPesanan(widget.order.id);
    }
  }

  void _bukaStruk() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EReceiptScreen(order: widget.order)),
    );
  }

  void _bukaUlasan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UlasanScreen(order: widget.order)),
    );
  }

  Widget _tombolStruk() {
    return OutlinedButton.icon(
      onPressed: _bukaStruk,
      icon: const Icon(Icons.receipt_long_outlined, size: 18),
      label: Text(widget.ringkas ? 'Struk' : 'Lihat E-Receipt'),
      style: _gayaOutline(),
    );
  }

  Widget _tombolUlasan(AsyncSnapshot<UlasanModel?> snap) {
    if (snap.connectionState == ConnectionState.waiting) {
      return OutlinedButton(
        onPressed: null,
        style: _gayaOutline(),
        child: const Text('Ulasan'),
      );
    }
    if (snap.data != null) {
      return OutlinedButton.icon(
        onPressed: _bukaUlasan,
        icon: const Icon(Icons.rate_review_outlined, size: 18),
        label: const Text('Lihat Ulasan'),
        style: _gayaOutline(),
      );
    }
    return ElevatedButton.icon(
      onPressed: _bukaUlasan,
      icon: const Icon(Icons.star_rounded, size: 18),
      label: const Text('Beri Ulasan'),
      style: ElevatedButton.styleFrom(
        minimumSize: Size.fromHeight(_tinggi),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  double get _tinggi => widget.ringkas ? 40 : 48;

  ButtonStyle _gayaOutline() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      side: const BorderSide(color: AppColors.primary),
      minimumSize: Size.fromHeight(_tinggi),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final adaStruk = bisaLihatStruk(o);
    final adaUlasan = bisaDiulas(o);
    if (!adaStruk && !adaUlasan) return const SizedBox.shrink();

    return StreamBuilder<UlasanModel?>(
      stream: _ulasan,
      builder: (context, snap) {
        final tombol = <Widget>[
          if (adaUlasan) _tombolUlasan(snap),
          if (adaStruk) _tombolStruk(),
        ];

        if (widget.ringkas) {
          return Row(
            spacing: 10,
            children: [for (final t in tombol) Expanded(child: t)],
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(spacing: 10, children: tombol),
        );
      },
    );
  }
}
