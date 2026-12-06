import 'package:flutter/material.dart';

import '../models/kantin_model.dart';
import '../screens/seller/ubah_jam_buka_screen.dart';
import '../theme/app_theme.dart';
import '../utils/jam_buka.dart';
import 'badge_buka.dart';

/// Kartu jam buka di layar Kelola Menu: menampilkan jam buka sekarang
/// (dengan lencana Buka/Tutup) dan tombol Ubah yang membuka
/// [UbahJamBukaScreen]. Setelah tersimpan, kartu langsung menampilkan
/// jam yang baru dan memunculkan pesan sukses.
class KartuJamBuka extends StatefulWidget {
  final KantinModel kantin;

  /// Pengganti penyimpan bawaan (untuk tes). Biasanya dibiarkan null.
  final SimpanJamBuka? onSimpan;

  const KartuJamBuka({super.key, required this.kantin, this.onSimpan});

  @override
  State<KartuJamBuka> createState() => _KartuJamBukaState();
}

class _KartuJamBukaState extends State<KartuJamBuka> {
  late String _jamBuka = widget.kantin.jamBuka;

  Future<void> _ubah() async {
    final k = widget.kantin;
    final hasil = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => UbahJamBukaScreen(
          kantin: KantinModel(
            id: k.id,
            nama: k.nama,
            lokasi: k.lokasi,
            jamBuka: _jamBuka,
            ownerUid: k.ownerUid,
          ),
          onSimpan: widget.onSimpan,
        ),
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() => _jamBuka = hasil);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Jam buka berhasil diubah menjadi $hasil')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ada = _jamBuka.trim().isNotEmpty;
    final buka = JamBuka.sedangBuka(_jamBuka);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jam buka',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        ada ? _jamBuka : 'Belum diatur',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (buka != null) ...[
                      const SizedBox(width: 8),
                      BadgeBuka(buka: buka),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: _ubah,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: const Size(0, 38),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Ubah'),
          ),
        ],
      ),
    );
  }
}
