import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/kantin_model.dart';
import '../../services/menu_service.dart';
import '../../services/order_service.dart';
import '../../services/wallet_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../utils/jam_buka.dart';
import '../../widgets/cart_icon_button.dart';
import '../../widgets/hiasan.dart';
import '../cart/keranjang_screen.dart';
import '../menu/menu_screen.dart';
import '../order/riwayat_pesanan_view.dart';
import '../profile/profil_view.dart';
import '../wallet/top_up_screen.dart';
import '../../widgets/animasi.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  int _chipIndex = 0;

  // Menyimpan pemantauan refund KantinPay (aktif selama Beranda terbuka).
  StreamSubscription? _refundSubscription;

  static const _kategori = [
    ('Semua', Icons.apps),
    ('Makanan', Icons.restaurant),
    ('Minuman', Icons.local_cafe),
    ('Snack', Icons.cookie_outlined),
  ];

  // Data kantin dari Firestore (koleksi `kantins`).
  late final Stream<List<KantinModel>> _kantinStream = MenuService()
      .streamKantins();

  // Dokumen pengguna: nama untuk sapaan dan saldo KantinPay.
  late final Stream<DocumentSnapshot<Map<String, dynamic>>>? _userStream =
      FirebaseAuth.instance.currentUser == null
      ? null
      : FirebaseFirestore.instance
            .collection('users')
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .snapshots();

  @override
  void initState() {
    super.initState();
    _refundSubscription = OrderService().pantauRefund();
  }

  @override
  void dispose() {
    _refundSubscription?.cancel();
    super.dispose();
  }

  Widget _sapaanDanSaldo() {
    Widget isi(String nama, int? saldo) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            nama.isEmpty ? 'Halo!' : 'Halo, $nama',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Mau makan apa hari ini?',
            style: TextStyle(color: Colors.white70),
          ),
          if (saldo != null) ...[
            const SizedBox(height: 12),
            _ChipSaldo(
              saldo: saldo,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TopUpScreen()),
              ),
            ),
          ],
        ],
      );
    }

    final stream = _userStream;
    if (stream == null) return isi('', null);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        final data = snap.data?.data();
        final nama = (data?['nama'] as String?)?.trim() ?? '';
        return isi(nama, data == null ? null : WalletService.saldoDari(data));
      },
    );
  }

  Widget _daftarKantin() {
    return StreamBuilder<List<KantinModel>>(
      stream: _kantinStream,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final kantins = snap.data!;
        if (kantins.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('Belum ada kantin yang terdaftar')),
          );
        }
        return Column(
          children: [
            for (var i = 0; i < kantins.length; i++)
              MunculAnimasi(
                delay: MunculAnimasi.berurutan(i),
                child: _buildKantinCard(kantins[i]),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHome() {
    final atas = MediaQuery.of(context).padding.top;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        HeaderMelengkung(
          padding: EdgeInsets.fromLTRB(20, atas + 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MunculAnimasi(child: _sapaanDanSaldo()),
              const SizedBox(height: 18),
              TextField(
                textInputAction: TextInputAction.search,
                onSubmitted: (value) => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MenuScreen(initialQuery: value),
                  ),
                ),
                decoration: const InputDecoration(
                  hintText: 'Cari kantin atau menu',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _kategori.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final aktif = _chipIndex == i;
                    return ChoiceChip(
                      avatar: Icon(
                        _kategori[i].$2,
                        size: 18,
                        color: aktif ? Colors.white : AppColors.primary,
                      ),
                      label: Text(_kategori[i].$1),
                      selected: aktif,
                      showCheckmark: false,
                      selectedColor: AppColors.secondary,
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                        color: aktif ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _chipIndex = i),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.cta,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Daftar Kantin',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _daftarKantin(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKantinCard(KantinModel k) {
    return TekanSkala(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MenuScreen(initialKantinNama: k.nama),
        ),
      ),
      child: _kantinCardBody(k),
    );
  }

  Widget _kantinCardBody(KantinModel k) {
    final buka = JamBuka.sedangBuka(k.jamBuka);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: dekorasiKartu(),
      child: Row(
        children: [
          Container(
            width: 92,
            height: 96,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.accent, AppColors.secondary],
              ),
              borderRadius: BorderRadius.horizontal(left: Radius.circular(16)),
            ),
            child: const Icon(Icons.storefront, size: 40, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    k.nama,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (k.lokasi.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: Colors.black54,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            k.lokasi,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (k.jamBuka.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 14,
                          color: Colors.black54,
                        ),
                        const SizedBox(width: 2),
                        Text(k.jamBuka, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ],
                  if (buka != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: buka ? AppColors.cta : Colors.grey,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        buka ? 'Buka' : 'Tutup',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['CanteenCorner', 'Pesanan', 'Keranjang', 'Profil'];

    final isi = switch (_navIndex) {
      0 => _buildHome(),
      1 => const RiwayatPesananView(),
      2 => KeranjangView(
        onLihatMenu: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MenuScreen()),
        ),
      ),
      _ => const ProfilView(),
    };

    return Scaffold(
      // Tab Beranda memakai header sendiri, jadi tanpa AppBar.
      appBar: _navIndex == 0 ? null : appBarCC(title: Text(titles[_navIndex])),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(_navIndex),
          child: _navIndex == 0
              ? AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle.light,
                  child: isi,
                )
              : isi,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: const CartBadgeIcon(),
            selectedIcon: const CartBadgeIcon(selected: true),
            label: 'Keranjang',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

/// Pil saldo KantinPay di header Beranda; ketuk untuk membuka Top Up.
class _ChipSaldo extends StatelessWidget {
  final int saldo;
  final VoidCallback onTap;

  const _ChipSaldo({required this.saldo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.account_balance_wallet_outlined,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              'KantinPay ${formatRupiah(saldo)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.add_circle, size: 18, color: AppColors.cta),
          ],
        ),
      ),
    );
  }
}
