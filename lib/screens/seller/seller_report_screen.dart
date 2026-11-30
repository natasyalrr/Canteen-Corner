import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/kantin_model.dart';
import '../../models/order_model.dart';
import '../../models/ulasan_model.dart';
import '../../services/menu_service.dart';
import '../../services/order_service.dart';
import '../../services/review_service.dart';
import '../../services/report_service.dart';

class SellerReportScreen extends StatefulWidget {
  const SellerReportScreen({super.key});

  @override
  State<SellerReportScreen> createState() => _SellerReportScreenState();
}

class _SellerReportScreenState extends State<SellerReportScreen> {
  static const Color primaryColor = Color(0xFF16697A);
  static const Color backgroundColor = Color(0xFFEDE7E3);

  final MenuService _menuService = MenuService();
  final OrderService _orderService = OrderService();
  final ReviewService _reviewService = ReviewService();

  late Future<KantinModel?> _kantinFuture;

  @override
  void initState() {
    super.initState();
    _kantinFuture = _ambilKantin();
  }

  Future<KantinModel?> _ambilKantin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      throw StateError('Pengguna belum login.');
    }

    return _menuService.kantinMilik(uid);
  }

  String _rupiah(int nilai) {
    return 'Rp ${nilai.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  Widget _kartuAngka(String judul, String nilai, IconData ikon) {
    return Card(
      color: Colors.white,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: primaryColor, size: 28),
            const SizedBox(height: 12),
            Text(
              judul,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              nilai,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _grafikPendapatan(List<OrderModel> pesanan) {
    final sekarang = DateTime.now();

    final dataHarian = ReportService.pendapatanTujuhHari(pesanan, sekarang);

    final nilaiTerbesar = dataHarian.values.fold<int>(
      0,
      (terbesar, nilai) => nilai > terbesar ? nilai : terbesar,
    );

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pendapatan 7 Hari Terakhir',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: dataHarian.entries.map((entry) {
                  final tinggi = nilaiTerbesar == 0
                      ? 0.0
                      : (entry.value / nilaiTerbesar) * 110;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: tinggi == 0 ? 4 : tinggi,
                              width: 20,
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${entry.key.day}/${entry.key.month}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTerlaris(List<OrderModel> pesanan) {
    final jumlahMenu = ReportService.menuTerlaris(pesanan);
    final namaMenu = <String, String>{};

    for (final order in pesanan.where(ReportService.termasukPenjualan)) {
      for (final item in order.items) {
        namaMenu[item.menuId] = item.nama;
      }
    }

    final daftar = jumlahMenu.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Menu Terlaris',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (daftar.isEmpty) const Text('Belum ada penjualan menu.'),
            ...daftar
                .take(5)
                .map(
                  (menu) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.restaurant_menu,
                      color: primaryColor,
                    ),
                    title: Text(namaMenu[menu.key] ?? 'Menu'),
                    trailing: Text(
                      '${menu.value} terjual',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _daftarUlasan(List<UlasanModel> ulasan) {
    final rataRata = ReviewService.rataRata(ulasan);

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ulasan Pelanggan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 30),
                const SizedBox(width: 8),
                Text(
                  rataRata == null
                      ? 'Belum ada rating'
                      : '${rataRata.toStringAsFixed(1)} / 5',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text('${ulasan.length} ulasan'),
              ],
            ),
            const Divider(height: 24),
            if (ulasan.isEmpty) const Text('Belum ada ulasan pelanggan.'),
            ...ulasan
                .take(5)
                .map(
                  (u) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      u.userNama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      u.komentar.isEmpty ? 'Tidak ada komentar.' : u.komentar,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 17),
                        Text('${u.rating}'),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _isiLaporan(List<OrderModel> semuaPesanan, List<UlasanModel> ulasan) {
    final sekarang = DateTime.now();

    final pendapatanHariIni = ReportService.pendapatanHariIni(
      semuaPesanan,
      sekarang,
    );

    final totalPendapatan = ReportService.totalPendapatan(semuaPesanan);

    final jumlahPesanan = ReportService.jumlahPesanan(semuaPesanan);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Ringkasan Penjualan',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _kartuAngka(
          'Pendapatan Hari Ini',
          _rupiah(pendapatanHariIni),
          Icons.today,
        ),
        _kartuAngka(
          'Total Pendapatan',
          _rupiah(totalPendapatan),
          Icons.account_balance_wallet,
        ),
        _kartuAngka('Jumlah Pesanan', '$jumlahPesanan', Icons.receipt_long),
        const SizedBox(height: 12),
        _grafikPendapatan(semuaPesanan),
        const SizedBox(height: 12),
        _menuTerlaris(semuaPesanan),
        const SizedBox(height: 12),
        _daftarUlasan(ulasan),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<KantinModel?>(
      future: _kantinFuture,
      builder: (context, kantinSnapshot) {
        if (kantinSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (kantinSnapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Gagal mengambil data kantin: ${kantinSnapshot.error}',
              ),
            ),
          );
        }

        final kantin = kantinSnapshot.data;

        if (kantin == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Laporan')),
            body: const Center(
              child: Text('Akun penjual belum terhubung dengan kantin.'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            title: Text('Laporan - ${kantin.nama}'),
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
          ),
          body: StreamBuilder<List<OrderModel>>(
            stream: _orderService.streamPesananMasuk(kantin.id),
            builder: (context, orderSnapshot) {
              if (orderSnapshot.hasError) {
                return Center(
                  child: Text(
                    'Gagal mengambil pesanan: ${orderSnapshot.error}',
                  ),
                );
              }

              if (!orderSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return StreamBuilder<List<UlasanModel>>(
                stream: _reviewService.streamUlasanKantin(kantin.id),
                builder: (context, reviewSnapshot) {
                  if (reviewSnapshot.hasError) {
                    return Center(
                      child: Text(
                        'Gagal mengambil ulasan: ${reviewSnapshot.error}',
                      ),
                    );
                  }

                  if (!reviewSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return _isiLaporan(orderSnapshot.data!, reviewSnapshot.data!);
                },
              );
            },
          ),
        );
      },
    );
  }
}
