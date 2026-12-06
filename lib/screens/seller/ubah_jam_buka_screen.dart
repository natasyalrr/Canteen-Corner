import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/material.dart';

import '../../models/kantin_model.dart';
import '../../services/kantin_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/status_colors.dart';
import '../../utils/jam_buka.dart';
import '../../utils/jam_buka_input.dart';
import '../../widgets/badge_buka.dart';

/// Fungsi penyimpan jam buka. Bawaannya [KantinService.ubahJamBuka];
/// bisa diganti (mis. di tes) supaya layar ini tidak butuh Firebase.
typedef SimpanJamBuka = Future<void> Function(String kantinId, String teks);

/// Form ubah jam buka kantin (sisi penjual): dua pilihan jam lewat time
/// picker, tombol Simpan, dan pesan gagal. Saat berhasil, layar ditutup dan
/// mengembalikan teks jam baru (mis. "07.00 - 16.00") lewat Navigator.pop;
/// pemanggil yang menampilkan pesan suksesnya.
class UbahJamBukaScreen extends StatefulWidget {
  final KantinModel kantin;
  final SimpanJamBuka? onSimpan;

  const UbahJamBukaScreen({super.key, required this.kantin, this.onSimpan});

  @override
  State<UbahJamBukaScreen> createState() => _UbahJamBukaScreenState();
}

class _UbahJamBukaScreenState extends State<UbahJamBukaScreen> {
  late TimeOfDay _mulai;
  late TimeOfDay _selesai;
  String? _error;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    // Nilai awal = jam buka yang tersimpan; kalau belum diatur, 07.00 - 16.00.
    final a = JamBukaInput.baca(widget.kantin.jamBuka) ?? [7, 0, 16, 0];
    _mulai = TimeOfDay(hour: a[0], minute: a[1]);
    _selesai = TimeOfDay(hour: a[2], minute: a[3]);
  }

  String _jam(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  String get _teks => JamBuka.format(
        _mulai.hour,
        _mulai.minute,
        _selesai.hour,
        _selesai.minute,
      );

  Future<void> _pilih({required bool awal}) async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: awal ? _mulai : _selesai,
      helpText: awal ? 'Pilih jam buka' : 'Pilih jam tutup',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      // Jam 24 jam supaya cocok dengan format 07.00 - 16.00.
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      if (awal) {
        _mulai = hasil;
      } else {
        _selesai = hasil;
      }
      _error = null;
    });
  }

  Future<void> _simpan() async {
    final pesan = KantinService.pesanKesalahanJamBuka(_teks);
    if (pesan != null) {
      setState(() => _error = pesan);
      return;
    }

    setState(() {
      _error = null;
      _menyimpan = true;
    });
    try {
      final simpan = widget.onSimpan ?? KantinService().ubahJamBuka;
      await simpan(widget.kantin.id, _teks);
      if (!mounted) return;
      Navigator.pop(context, _teks);
    } on ArgumentError catch (e) {
      if (!mounted) return;
      setState(() => _error = '${e.message}');
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code == 'permission-denied'
            ? 'Gagal menyimpan: hanya pemilik kantin yang boleh mengubah jam buka.'
            : 'Gagal menyimpan jam buka. Periksa koneksi internet, lalu coba lagi.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal menyimpan jam buka. Coba lagi.';
      });
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final buka = JamBuka.sedangBuka(_teks);
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Jam Buka')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.storefront, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.kantin.nama,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Atur jam operasional kantinmu',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _TileJam(
                  key: const ValueKey('tile_jam_buka'),
                  label: 'Jam buka',
                  ikon: Icons.wb_sunny_outlined,
                  nilai: _jam(_mulai),
                  onTap: () => _pilih(awal: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TileJam(
                  key: const ValueKey('tile_jam_tutup'),
                  label: 'Jam tutup',
                  ikon: Icons.nights_stay_outlined,
                  nilai: _jam(_selesai),
                  onTap: () => _pilih(awal: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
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
                        'Jam buka yang akan tampil',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        _teks,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (buka != null) BadgeBuka(buka: buka),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: AppStatusColors.danger),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _menyimpan ? null : _simpan,
            child: _menyimpan
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

/// Kotak ketuk untuk memilih satu jam (buka atau tutup).
class _TileJam extends StatelessWidget {
  final String label;
  final IconData ikon;
  final String nilai;
  final VoidCallback onTap;

  const _TileJam({
    super.key,
    required this.label,
    required this.ikon,
    required this.nilai,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(ikon, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                nilai,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Ketuk untuk ubah',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
