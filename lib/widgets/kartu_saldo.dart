import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'hiasan.dart';
import 'animasi.dart';

/// Kartu saldo KantinPay dengan tombol Top Up (khusus mahasiswa).
/// Saldo diberikan dari luar supaya kartu ini tidak membuka stream sendiri.
class KartuSaldo extends StatelessWidget {
  final int saldo;
  final VoidCallback onTopUp;

  const KartuSaldo({super.key, required this.saldo, required this.onTopUp});

  @override
  Widget build(BuildContext context) {
    return MunculAnimasi(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: dekorasiKartu(radius: 20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.account_balance_wallet,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Saldo KantinPay',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 2),
                  AngkaBerjalan(
                    nilai: saldo,
                    format: formatRupiah,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: onTopUp,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Top Up'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
