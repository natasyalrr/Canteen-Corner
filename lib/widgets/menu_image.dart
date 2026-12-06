import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/gambar_data.dart';

/// Foto menu dari URL / aset. Bila kosong atau gagal dimuat, tampil
/// placeholder bergradasi dengan ikon sesuai [kategori].
class MenuImage extends StatelessWidget {
  final String url;
  final double iconSize;
  final String kategori;

  const MenuImage({
    super.key,
    required this.url,
    this.iconSize = 48,
    this.kategori = '',
  });

  /// Ikon placeholder menurut kategori menu.
  static IconData ikonKategori(String kategori) {
    switch (kategori) {
      case 'Makanan':
        return Icons.restaurant;
      case 'Minuman':
        return Icons.local_cafe;
      case 'Snack':
        return Icons.cookie_outlined;
      default:
        return Icons.restaurant_menu;
    }
  }

  // Cache kecil supaya foto hasil unggah tidak didekode ulang setiap build.
  static final Map<String, Uint8List> _cache = {};

  static Uint8List? _bytesDariDataUri(String url) {
    final ada = _cache[url];
    if (ada != null) return ada;
    final b = GambarData.dariDataUri(url);
    if (b == null) return null;
    if (_cache.length >= 30) _cache.remove(_cache.keys.first);
    _cache[url] = b;
    return b;
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accent.withValues(alpha: 0.85),
            AppColors.secondary.withValues(alpha: 0.85),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(ikonKategori(kategori), size: iconSize, color: Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    if (GambarData.adalahDataUri(url)) {
      final bytes = _bytesDariDataUri(url);
      if (bytes == null) return _placeholder();
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        errorBuilder: (context, error, stack) => _placeholder(),
      );
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stack) => _placeholder(),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stack) => _placeholder(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _placeholder(),
    );
  }
}
