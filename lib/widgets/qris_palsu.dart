import 'package:flutter/material.dart';

import '../utils/info_bayar.dart';

class _QrPainter extends CustomPainter {
  final List<List<bool>> matriks;
  _QrPainter(this.matriks);

  @override
  void paint(Canvas canvas, Size size) {
    final n = matriks.length;
    final sisi = size.shortestSide / n;
    final cat = Paint()..color = const Color(0xFF1B1B1B);
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (matriks[r][c]) {
          canvas.drawRect(
            Rect.fromLTWH(c * sisi, r * sisi, sisi + 0.4, sisi + 0.4),
            cat,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.matriks != matriks;
}

/// Gambar "QR" tiruan untuk simulasi QRIS (tidak bisa dipindai).
class QrisPalsu extends StatelessWidget {
  final String seed;
  final double ukuran;

  const QrisPalsu({super.key, required this.seed, this.ukuran = 190});

  @override
  Widget build(BuildContext context) {
    final matriks = InfoBayar.matriksQr(seed);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'QRIS',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              fontSize: 16,
              color: Color(0xFF16697A),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: ukuran,
            height: ukuran,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _QrPainter(matriks)),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const CircleAvatar(
                    radius: 15,
                    backgroundColor: Color(0xFF16697A),
                    child: Text(
                      'CC',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            InfoBayar.namaToko,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
