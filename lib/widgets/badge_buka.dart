import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Lencana "Buka" / "Tutup" kantin, gayanya sama dengan di Beranda.
class BadgeBuka extends StatelessWidget {
  final bool buka;

  const BadgeBuka({super.key, required this.buka});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
    );
  }
}
