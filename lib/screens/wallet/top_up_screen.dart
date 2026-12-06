import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/wallet_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/hiasan.dart';
import '../../widgets/animasi.dart';

/// Top Up saldo KantinPay (simulasi, tanpa penyedia pembayaran sungguhan).
class TopUpScreen extends StatefulWidget {
  const TopUpScreen({super.key});

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  final _wallet = WalletService();
  final _controller = TextEditingController();
  late final Stream<int> _saldoStream = _wallet.streamSaldo();
  bool _loading = false;
  bool _sudahCoba = false;

  int? get _nominal => int.tryParse(_controller.text);

  /// Pesan kesalahan untuk isian saat ini. Isian kosong baru dianggap salah
  /// setelah tombol ditekan.
  String? get _pesanError {
    if (_controller.text.isEmpty) {
      return _sudahCoba ? WalletService.pesanKesalahanTopUp(null) : null;
    }
    return WalletService.pesanKesalahanTopUp(_nominal);
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _topUp() async {
    setState(() => _sudahCoba = true);
    if (WalletService.pesanKesalahanTopUp(_nominal) != null) return;

    final nominal = _nominal!;
    setState(() => _loading = true);
    try {
      final baru = await _wallet.topUp(nominal);
      if (!mounted) return;
      _controller.clear();
      setState(() {
        _loading = false;
        _sudahCoba = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Top up ${formatRupiah(nominal)} berhasil. '
            'Saldo: ${formatRupiah(baru)}',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Top up gagal, coba lagi')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final valid =
        _nominal != null && WalletService.pesanKesalahanTopUp(_nominal) == null;

    return Scaffold(
      appBar: appBarCC(title: const Text('Top Up KantinPay')),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          HeaderMelengkung(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo KantinPay',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                StreamBuilder<int>(
                  stream: _saldoStream,
                  builder: (context, snap) {
                    const gaya = TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    );
                    if (!snap.hasData) return const Text('...', style: gaya);
                    return AngkaBerjalan(
                      nilai: snap.data!,
                      format: formatRupiah,
                      style: gaya,
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih nominal',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final n in WalletService.pilihanNominal)
                      ChoiceChip(
                        label: Text(formatRupiah(n)),
                        selected: _nominal == n,
                        showCheckmark: false,
                        selectedColor: AppColors.secondary,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _nominal == n ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: _loading
                            ? null
                            : (_) => _controller.text = n.toString(),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Atau isi nominal sendiri',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  enabled: !_loading,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '0',
                    errorText: _pesanError,
                    helperText:
                        'Minimal ${formatRupiah(WalletService.minTopUp)}, '
                        'maksimal ${formatRupiah(WalletService.maxTopUp)}',
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _loading ? null : _topUp,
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
                          valid
                              ? 'Top Up ${formatRupiah(_nominal!)}'
                              : 'Top Up',
                        ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Top up pada tahap ini berupa simulasi.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
