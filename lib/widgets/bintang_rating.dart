import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rating bintang 1 sampai 5.
///
/// Kalau [onChanged] diisi, bintang bisa diketuk. Kalau null, hanya
/// menampilkan rating (mode baca saja). [rating] 0 = belum memilih.
class BintangRating extends StatelessWidget {
  final int rating;
  final ValueChanged<int>? onChanged;
  final double ukuran;

  const BintangRating({
    super.key,
    required this.rating,
    this.onChanged,
    this.ukuran = 40,
  });

  /// Teks pendamping rating, dipakai di layar Ulasan.
  static String label(int rating) {
    switch (rating) {
      case 1:
        return 'Sangat kurang';
      case 2:
        return 'Kurang';
      case 3:
        return 'Cukup';
      case 4:
        return 'Puas';
      case 5:
        return 'Sangat puas';
      default:
        return 'Ketuk bintang untuk menilai';
    }
  }

  Widget _bintang(int nomor) {
    final isi = nomor <= rating;
    final ikon = Icon(
      isi ? Icons.star_rounded : Icons.star_outline_rounded,
      size: ukuran,
      color: isi ? AppColors.cta : Colors.grey.shade400,
    );

    if (onChanged == null) {
      return Padding(
        key: ValueKey('bintang_$nomor'),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: ikon,
      );
    }

    return IconButton(
      key: ValueKey('bintang_$nomor'),
      tooltip: '$nomor bintang',
      onPressed: () => onChanged!(nomor),
      icon: ikon,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(minWidth: ukuran + 8, minHeight: ukuran + 8),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Rating $rating dari 5 bintang',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [for (var i = 1; i <= 5; i++) _bintang(i)],
      ),
    );
  }
}
