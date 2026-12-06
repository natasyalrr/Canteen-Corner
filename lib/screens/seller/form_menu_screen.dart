import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/kantin_model.dart';
import '../../models/menu_model.dart';
import '../../services/menu_service.dart';
import '../../services/pemilih_gambar.dart';
import '../../theme/app_theme.dart';
import '../../theme/status_colors.dart';
import '../../utils/gambar_data.dart';
import '../../utils/menu_validator.dart';
import '../../widgets/menu_image.dart';
import '../../widgets/hiasan.dart';

/// Form tambah menu baru, atau ubah menu jika [menu] diisi.
/// Mengembalikan `true` lewat Navigator.pop saat berhasil disimpan.
class FormMenuScreen extends StatefulWidget {
  final KantinModel kantin;
  final MenuModel? menu;

  const FormMenuScreen({super.key, required this.kantin, this.menu});

  @override
  State<FormMenuScreen> createState() => _FormMenuScreenState();
}

class _FormMenuScreenState extends State<FormMenuScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = MenuService();

  late final _nama = TextEditingController(text: widget.menu?.nama ?? '');
  late final _harga = TextEditingController(
    text: widget.menu == null ? '' : '${widget.menu!.harga}',
  );
  late final _stok = TextEditingController(text: '${widget.menu?.stok ?? 10}');
  late final _deskripsi = TextEditingController(
    text: widget.menu?.deskripsi ?? '',
  );
  // Foto hasil unggah dari galeri disimpan terpisah (data URI), sedangkan
  // kolom tautan hanya berisi http(s):// atau assets/...
  late String _fotoUnggah = GambarData.adalahDataUri(
    widget.menu?.fotoUrl ?? '',
  )
      ? widget.menu!.fotoUrl
      : '';
  late final _foto = TextEditingController(
    text: _fotoUnggah.isNotEmpty ? '' : (widget.menu?.fotoUrl ?? ''),
  );

  late String _kategori = _kategoriAwal();
  late bool _tersedia = widget.menu?.tersedia ?? true;
  late String _pratinjau = _fotoAkhir;
  bool _menyimpan = false;
  bool _memilihFoto = false;

  bool get _modeUbah => widget.menu != null;

  /// Foto yang akan disimpan: hasil unggah bila ada, selain itu isi tautan.
  String get _fotoAkhir =>
      _fotoUnggah.isNotEmpty ? _fotoUnggah : _foto.text.trim();

  void _segarkanPratinjau() {
    FocusScope.of(context).unfocus();
    setState(() {
      // Mengetik tautan berarti memilih tautan, bukan foto unggahan lama.
      if (_foto.text.trim().isNotEmpty) _fotoUnggah = '';
      _pratinjau = _fotoAkhir;
    });
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), backgroundColor: AppStatusColors.danger),
    );
  }

  Future<void> _pilihFoto() async {
    if (_memilihFoto) return;
    setState(() => _memilihFoto = true);
    try {
      final g = await PemilihGambar.dariGaleri();
      if (g != null && mounted) {
        setState(() {
          _fotoUnggah = g.dataUri;
          _foto.clear();
          _pratinjau = g.dataUri;
        });
      }
    } on GambarDitolak catch (e) {
      if (mounted) _tampilkanPesan(e.pesan);
    } catch (_) {
      if (mounted) _tampilkanPesan('Tidak bisa membuka galeri, coba lagi');
    } finally {
      if (mounted) setState(() => _memilihFoto = false);
    }
  }

  void _hapusFoto() {
    setState(() {
      _fotoUnggah = '';
      _foto.clear();
      _pratinjau = '';
    });
  }

  String _kategoriAwal() {
    final k = widget.menu?.kategori ?? '';
    return MenuValidator.kategori.contains(k)
        ? k
        : MenuValidator.kategori.first;
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _stok.dispose();
    _deskripsi.dispose();
    _foto.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _menyimpan = true);

    final menu = MenuModel(
      id: widget.menu?.id ?? '',
      kantinId: widget.kantin.id,
      nama: _nama.text.trim(),
      harga: int.parse(_harga.text.trim()),
      kategori: _kategori,
      stok: int.parse(_stok.text.trim()),
      fotoUrl: _fotoAkhir,
      tersedia: _tersedia,
      deskripsi: _deskripsi.text.trim(),
    );

    try {
      if (_modeUbah) {
        await _service.ubahMenu(menu);
      } else {
        await _service.tambahMenu(menu);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan menu, coba lagi'),
          backgroundColor: AppStatusColors.danger,
        ),
      );
    }
  }

  Widget _label(String teks) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      teks,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarCC(title: Text(_modeUbah ? 'Ubah Menu' : 'Tambah Menu')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Kantin: ${widget.kantin.nama}',
              style: const TextStyle(color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            _label('Nama menu'),
            TextFormField(
              controller: _nama,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              maxLength: MenuValidator.namaMax,
              decoration: const InputDecoration(
                hintText: 'Contoh: Nasi Goreng',
              ),
              validator: MenuValidator.nama,
            ),
            const SizedBox(height: 8),
            _label('Kategori'),
            Wrap(
              spacing: 8,
              children: [
                for (final k in MenuValidator.kategori)
                  ChoiceChip(
                    label: Text(k),
                    selected: _kategori == k,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _kategori = k),
                    selectedColor: AppColors.secondary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: _kategori == k ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: _kategori == k
                          ? AppColors.secondary
                          : AppColors.accent,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Harga'),
                      TextFormField(
                        controller: _harga,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          prefixText: 'Rp ',
                          hintText: '15000',
                        ),
                        validator: MenuValidator.harga,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Stok'),
                      TextFormField(
                        controller: _stok,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: MenuValidator.stok,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _label('Deskripsi (opsional)'),
            TextFormField(
              controller: _deskripsi,
              maxLines: 3,
              maxLength: 150,
              decoration: const InputDecoration(
                hintText: 'Contoh: Nasi goreng dengan telur dan sayuran',
              ),
            ),
            const SizedBox(height: 8),
            _label('Foto menu (opsional)'),
            GestureDetector(
              onTap: _memilihFoto ? null : _pilihFoto,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 170,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: SizedBox.expand(
                          key: ValueKey(_pratinjau.hashCode),
                          child: MenuImage(
                            url: _pratinjau,
                            iconSize: 48,
                            kategori: _kategori,
                          ),
                        ),
                      ),
                      if (_pratinjau.isEmpty)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 12,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Ketuk untuk memilih foto',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (_memilihFoto)
                        Container(
                          color: Colors.black26,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _memilihFoto ? null : _pilihFoto,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(
                      _pratinjau.isEmpty ? 'Pilih dari Galeri' : 'Ganti Foto',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.secondary),
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (_pratinjau.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: _hapusFoto,
                    tooltip: 'Hapus foto',
                    icon: const Icon(Icons.delete_outline),
                    color: AppStatusColors.danger,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Format JPG atau PNG. Foto otomatis dikecilkan.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 14),
            _label('Atau tempel tautan foto (opsional)'),
            TextFormField(
              controller: _foto,
              keyboardType: TextInputType.url,
              onEditingComplete: _segarkanPratinjau,
              onTapOutside: (_) => _segarkanPratinjau(),
              decoration: const InputDecoration(
                hintText: 'https://... atau assets/images/menu.jpg',
              ),
              validator: MenuValidator.fotoUrl,
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SwitchListTile(
                title: const Text('Tersedia untuk dipesan'),
                subtitle: Text(
                  _tersedia
                      ? 'Menu tampil dan bisa dipesan mahasiswa'
                      : 'Menu tampil sebagai "Habis"',
                ),
                value: _tersedia,
                onChanged: (v) => setState(() => _tersedia = v),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _menyimpan ? null : _simpan,
            child: _menyimpan
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(_modeUbah ? 'Simpan Perubahan' : 'Simpan Menu'),
          ),
        ),
      ),
    );
  }
}
