import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Komponen hiasan bersama: header bergradasi dengan lingkaran dekoratif,
/// logo CC, dan dekorasi kartu berbayang. Hanya memakai palet yang ada.

/// Lingkaran-lingkaran samar sebagai ornamen latar header.
class _PolaPainter extends CustomPainter {
  final Color warna;

  const _PolaPainter(this.warna);

  @override
  void paint(Canvas canvas, Size size) {
    final isi = Paint()..color = warna.withValues(alpha: 0.10);
    final garis = Paint()
      ..color = warna.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final kanan = Offset(size.width * 0.92, size.height * 0.10);
    canvas.drawCircle(kanan, size.height * 0.50, isi);
    canvas.drawCircle(kanan, size.height * 0.75, garis);

    final kiri = Offset(size.width * 0.04, size.height * 0.98);
    canvas.drawCircle(kiri, size.height * 0.42, isi);

    final titik = Paint()..color = warna.withValues(alpha: 0.22);
    canvas.drawCircle(Offset(size.width * 0.62, size.height * 0.20), 4, titik);
    canvas.drawCircle(
      Offset(size.width * 0.70, size.height * 0.34),
      2.5,
      titik,
    );
    canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.30), 3, titik);
  }

  @override
  bool shouldRepaint(covariant _PolaPainter oldDelegate) =>
      oldDelegate.warna != warna;
}

/// Header gradasi biru dengan sudut bawah melengkung dan ornamen lingkaran.
class HeaderMelengkung extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double lengkung;

  const HeaderMelengkung({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 28),
    this.lengkung = 32,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(lengkung)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.secondary],
          ),
        ),
        child: CustomPaint(
          painter: const _PolaPainter(Colors.white),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Logo "CC" putih berbayang (dipakai di atas header bergradasi).
class LogoCC extends StatelessWidget {
  final double ukuran;

  const LogoCC({super.key, this.ukuran = 80});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(ukuran * 0.28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        'CC',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: ukuran * 0.40,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

/// Kartu putih bersudut membulat dengan bayangan lembut.
BoxDecoration dekorasiKartu({double radius = 16}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.10),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

/// Latar gradasi untuk AppBar (dipasang lewat [appBarCC]).
class AppBarGradien extends StatelessWidget {
  const AppBarGradien({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
      ),
      child: CustomPaint(
        painter: _PolaPainter(Colors.white),
        child: SizedBox.expand(),
      ),
    );
  }
}

/// AppBar seragam: gradasi biru dengan ornamen dan sudut bawah membulat.
/// Parameternya sama dengan AppBar biasa untuk yang sering dipakai.
/// Beri [lengkung] = 0 bila AppBar memuat TabBar.
AppBar appBarCC({
  Key? key,
  Widget? title,
  List<Widget>? actions,
  Widget? leading,
  PreferredSizeWidget? bottom,
  bool automaticallyImplyLeading = true,
  double lengkung = 18,
}) {
  return AppBar(
    key: key,
    title: title,
    actions: actions,
    leading: leading,
    bottom: bottom,
    automaticallyImplyLeading: automaticallyImplyLeading,
    flexibleSpace: const AppBarGradien(),
    clipBehavior: lengkung > 0 ? Clip.antiAlias : Clip.none,
    shape: lengkung > 0
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(lengkung),
            ),
          )
        : null,
  );
}

/// Judul seksi dengan garis oranye di kiri.
class JudulSeksi extends StatelessWidget {
  final String teks;

  const JudulSeksi(this.teks, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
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
        Text(
          teks,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
