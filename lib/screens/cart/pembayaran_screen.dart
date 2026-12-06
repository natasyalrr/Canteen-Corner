import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/order_model.dart';
import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import '../../services/pemilih_gambar.dart';
import '../../services/wallet_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/status_colors.dart';
import '../../utils/format.dart';
import '../../utils/info_bayar.dart';
import '../../widgets/hiasan.dart';
import '../order/pembayaran_hasil_screen.dart';
import '../wallet/top_up_screen.dart';
import '../../widgets/animasi.dart';
import '../../widgets/panel_bayar.dart';

class _Metode {
  final String kode;
  final String judul;
  final String keterangan;
  final IconData ikon;

  const _Metode(this.kode, this.judul, this.keterangan, this.ikon);
}

/// Pilih Metode Pembayaran (simulasi) lalu membuat pesanan di Firestore.
class PembayaranScreen extends StatefulWidget {
  final String tipePesanan;
  final String jamAmbil;

  const PembayaranScreen({
    super.key,
    required this.tipePesanan,
    required this.jamAmbil,
  });

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  static const _daftar = [
    _Metode(
      PaymentMethod.kantinpay,
      'KantinPay',
      'Bayar dengan saldo kamu',
      Icons.account_balance_wallet,
    ),
    _Metode(
      PaymentMethod.qris,
      'QRIS',
      'Scan kode QR dengan aplikasi pembayaran apa pun',
      Icons.qr_code_2,
    ),
    _Metode(
      PaymentMethod.ewallet,
      'E-Wallet',
      'GoPay, OVO, DANA, ShopeePay (kirim ke nomor kami)',
      Icons.account_balance_wallet_outlined,
    ),
    _Metode(
      PaymentMethod.transfer,
      'Transfer Bank',
      'Transfer ke rekening BCA, BNI, BRI, atau Mandiri',
      Icons.account_balance_outlined,
    ),
    _Metode(
      PaymentMethod.tunai,
      'Tunai',
      'Bayar di kasir dalam 15 menit',
      Icons.payments_outlined,
    ),
  ];

  final _service = OrderService();
  String _metode = PaymentMethod.qris;
  bool _loading = false;

  // Tujuan bank/e-wallet dan bukti bayar (QRIS, E-Wallet, Transfer).
  String? _pilihanRekening;
  GambarTerpilih? _bukti;
  bool _memilihBukti = false;
  final String _seedQr =
      'CC${DateTime.now().millisecondsSinceEpoch}';

  // Saldo KantinPay terkini (null = belum termuat).
  int? _saldo;
  StreamSubscription<int>? _saldoSub;

  @override
  void initState() {
    super.initState();
    _saldoSub = WalletService().streamSaldo().listen((s) {
      if (mounted) setState(() => _saldo = s);
    });
  }

  @override
  void dispose() {
    _saldoSub?.cancel();
    super.dispose();
  }

  bool get _pakaiKantinPay => _metode == PaymentMethod.kantinpay;

  bool _saldoCukup(int total) => _saldo != null && _saldo! >= total;

  bool get _perluBukti => InfoBayar.perluBukti(_metode);

  /// Alasan tombol bayar belum aktif (null bila lengkap).
  String? get _kekuranganBukti {
    if (!_perluBukti) return null;
    if (InfoBayar.perluPilihRekening(_metode) && _pilihanRekening == null) {
      return _metode == PaymentMethod.ewallet
          ? 'Pilih e-wallet tujuan dulu.'
          : 'Pilih bank tujuan dulu.';
    }
    if (_bukti == null) return 'Unggah bukti pembayaran (JPG/PNG) dulu.';
    return null;
  }

  void _gantiMetode(String kode) {
    if (kode == _metode) return;
    setState(() {
      _metode = kode;
      _pilihanRekening = null;
      _bukti = null;
    });
  }

  Future<void> _unggahBukti() async {
    if (_memilihBukti) return;
    setState(() => _memilihBukti = true);
    try {
      final g = await PemilihGambar.dariGaleri(
        sisiMaks: 1000,
        kualitas: 70,
        byteMaks: 450 * 1024,
      );
      if (g != null && mounted) setState(() => _bukti = g);
    } on GambarDitolak catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.pesan)));
      }
     } catch (e) {
      debugPrint('Galeri gagal: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak bisa membuka galeri, coba lagi'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _memilihBukti = false);
    }
  }

  Future<void> _bayar() async {
    final cart = CartService.instance;
    if (cart.isEmpty || cart.kantinId == null) return;
    setState(() => _loading = true);

    try {
      // Simulasi proses pembayaran digital.
      if (_metode != PaymentMethod.tunai) {
        await Future.delayed(const Duration(milliseconds: 900));
      }
      final id = await _service.createOrder(
        items: cart.items,
        kantinId: cart.kantinId!,
        kantinNama: cart.kantinNama ?? '',
        metodeBayar: _metode,
        tipePesanan: widget.tipePesanan,
        jamAmbil: widget.jamAmbil,
        buktiBayar: _perluBukti ? (_bukti?.dataUri ?? '') : '',
        rincianBayar: _perluBukti
            ? (InfoBayar.cari(_metode, _pilihanRekening)?.ringkas ??
                  PaymentMethod.label(_metode))
            : '',
      );
      cart.clear();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => PembayaranHasilScreen(orderId: id)),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      // StateError dari OrderService berisi alasan yang jelas
      // (mis. saldo KantinPay tidak cukup).
      final pesan = e is StateError
          ? e.message
          : 'Gagal membuat pesanan, coba lagi';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(pesan)));
    }
  }

  void _keTopUp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TopUpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = CartService.instance.total;
    final tunai = _metode == PaymentMethod.tunai;
    final batasTunai = DateTime.now().add(OrderService.durasiTunai);
    final saldoKurang = _pakaiKantinPay && _saldo != null && _saldo! < total;
    final bisaBayar =
        !_loading &&
        (!_pakaiKantinPay || _saldoCukup(total)) &&
        _kekuranganBukti == null;

    return Scaffold(
      appBar: appBarCC(title: const Text('Metode Pembayaran')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                MunculAnimasi(child: _ringkasanTotal(total)),
                const SizedBox(height: 16),
                const Text(
                  'Pilih metode pembayaran',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _daftar.length; i++)
                  MunculAnimasi(
                    delay: MunculAnimasi.berurutan(i, selangMs: 70),
                    child: _kartuMetode(_daftar[i]),
                  ),
                if (saldoKurang) _peringatanSaldo(total),
                AnimatedSize(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: _perluBukti
                      ? PanelBayar(
                          key: ValueKey(_metode),
                          metode: _metode,
                          total: total,
                          seed: _seedQr,
                          pilihan: _pilihanRekening,
                          onPilih: (k) =>
                              setState(() => _pilihanRekening = k),
                          bukti: _bukti,
                          memilihBukti: _memilihBukti,
                          onUnggah: _unggahBukti,
                          onHapusBukti: () => setState(() => _bukti = null),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                if (tunai)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cta.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppStatusColors.warning,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Bayar di kasir sebelum ${formatJam(batasTunai)}. '
                            'Jika lewat, pesanan otomatis kedaluwarsa.',
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                const Text(
                  'Pembayaran pada tahap ini berupa simulasi.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_kekuranganBukti != null && !_loading)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _kekuranganBukti!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppStatusColors.warning,
                        ),
                      ),
                    ),
                  ElevatedButton(
                onPressed: bisaBayar ? _bayar : null,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        tunai ? 'Buat Pesanan' : 'Bayar ${formatRupiah(total)}',
                      ),
              ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkasanTotal(int total) {
    return HeaderMelengkung(
      lengkung: 20,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const Icon(Icons.receipt_long, color: Colors.white70),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Total pembayaran',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          Text(
            formatRupiah(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _peringatanSaldo(int total) {
    final kurang = total - (_saldo ?? 0);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Saldo KantinPay tidak cukup. Kurang ${formatRupiah(kurang)}.',
              style: TextStyle(color: Colors.red.shade800),
            ),
          ),
          TextButton(
            onPressed: _loading ? null : _keTopUp,
            child: const Text('Top Up'),
          ),
        ],
      ),
    );
  }

  Widget _kartuMetode(_Metode m) {
    final selected = _metode == m.kode;
    final keterangan = m.kode == PaymentMethod.kantinpay
        ? (_saldo == null
              ? 'Memuat saldo...'
              : 'Saldo kamu ${formatRupiah(_saldo!)}')
        : m.keterangan;

    return TekanSkala(
      onTap: _loading ? null : () => _gantiMetode(m.kode),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: dekorasiKartu().copyWith(
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(m.ikon, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.judul,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    keterangan,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected ? AppColors.primary : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
