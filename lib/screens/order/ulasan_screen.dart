import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../models/ulasan_model.dart';
import '../../services/review_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/status_colors.dart';
import '../../utils/format.dart';
import '../../utils/struk_teks.dart';
import '../../widgets/bintang_rating.dart';
import '../../widgets/hiasan.dart';

/// Ulasan pesanan: form rating bintang dan komentar. Kalau pesanan sudah
/// diulas, layar menampilkan ulasan yang sudah dikirim (tidak bisa diubah).
class UlasanScreen extends StatefulWidget {
  final OrderModel order;

  const UlasanScreen({super.key, required this.order});

  @override
  State<UlasanScreen> createState() => _UlasanScreenState();
}

class _UlasanScreenState extends State<UlasanScreen> {
  final _service = ReviewService();
  late final Stream<UlasanModel?> _stream = _service.streamUlasanPesanan(
    widget.order.id,
  );
  final _komentar = TextEditingController();

  int _rating = 0;
  String? _error;
  bool _mengirim = false;

  @override
  void dispose() {
    _komentar.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final pesan = ReviewService.pesanKesalahan(
      rating: _rating,
      komentar: _komentar.text,
    );
    if (pesan != null) {
      setState(() => _error = pesan);
      return;
    }

    setState(() {
      _error = null;
      _mengirim = true;
    });
    try {
      await _service.kirimUlasan(
        order: widget.order,
        rating: _rating,
        komentar: _komentar.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ulasan terkirim. Terima kasih!')),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code == 'permission-denied'
            ? 'Ulasan tidak dapat dikirim. Pesanan ini mungkin sudah diulas.'
            : 'Gagal mengirim ulasan. Coba lagi.';
      });
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Gagal mengirim ulasan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarCC(title: const Text('Ulasan Pesanan')),
      body: StreamBuilder<UlasanModel?>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Gagal memuat ulasan'));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final ulasan = snap.data;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _RingkasanPesanan(order: widget.order),
              const SizedBox(height: 16),
              if (ulasan != null)
                _UlasanTerkirim(ulasan: ulasan)
              else if (!bisaDiulas(widget.order))
                const _Info(
                  'Ulasan hanya bisa diberikan untuk pesanan '
                  'yang sudah selesai.',
                )
              else
                ..._form(),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _form() {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Text(
              'Bagaimana pesananmu?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            BintangRating(
              rating: _rating,
              ukuran: 42,
              onChanged: (n) => setState(() {
                _rating = n;
                _error = null;
              }),
            ),
            const SizedBox(height: 8),
            Text(
              BintangRating.label(_rating),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _rating == 0 ? Colors.grey : AppColors.primary,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppStatusColors.danger),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _komentar,
        maxLines: 4,
        maxLength: ReviewService.maxKomentar,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        decoration: const InputDecoration(
          hintText: 'Ceritakan pengalamanmu (opsional)',
        ),
      ),
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: _mengirim ? null : _kirim,
        child: _mengirim
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Text('Kirim Ulasan'),
      ),
    ];
  }
}

/// Ringkasan singkat pesanan yang sedang diulas.
class _RingkasanPesanan extends StatelessWidget {
  final OrderModel order;

  const _RingkasanPesanan({required this.order});

  @override
  Widget build(BuildContext context) {
    final ringkas = order.items.map((i) => '${i.qty}x ${i.nama}').join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.storefront_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.kantinNama,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${order.kodePesanan} · ${formatTanggal(order.createdAt)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(ringkas, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan ulasan yang sudah dikirim (hanya baca).
class _UlasanTerkirim extends StatelessWidget {
  final UlasanModel ulasan;

  const _UlasanTerkirim({required this.ulasan});

  @override
  Widget build(BuildContext context) {
    final adaKomentar = ulasan.komentar.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: AppStatusColors.success),
              SizedBox(width: 8),
              Text(
                'Ulasan terkirim',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppStatusColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              BintangRating(rating: ulasan.rating, ukuran: 30),
              const SizedBox(width: 8),
              Text(
                BintangRating.label(ulasan.rating),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            adaKomentar ? ulasan.komentar : 'Tanpa komentar',
            style: TextStyle(
              color: adaKomentar ? null : Colors.grey,
              fontStyle: adaKomentar ? null : FontStyle.italic,
            ),
          ),
          const Divider(height: 28),
          Text(
            '${ulasan.userNama} · ${formatTanggal(ulasan.createdAt)}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ulasan yang sudah dikirim tidak dapat diubah atau dihapus.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final String teks;

  const _Info(this.teks);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(teks)),
        ],
      ),
    );
  }
}
