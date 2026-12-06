import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'hiasan.dart';

/// Komponen animasi ringan. Semuanya memakai satu AnimationController atau
/// animasi implisit (tanpa Timer), jadi aman dipakai di tes widget.

/// Memunculkan [child] dengan fade, geser dari bawah, dan (opsional) membesar.
/// [delay] dipakai untuk efek berurutan pada daftar.
class MunculAnimasi extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration durasi;
  final double geser;
  final double skalaAwal;

  const MunculAnimasi({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.durasi = const Duration(milliseconds: 450),
    this.geser = 24,
    this.skalaAwal = 1,
  });

  /// Delay berurutan untuk item ke-[index], dibatasi supaya daftar panjang
  /// tidak terasa lambat.
  static Duration berurutan(int index, {int maks = 8, int selangMs = 60}) {
    final i = index < maks ? index : maks;
    return Duration(milliseconds: i * selangMs);
  }

  @override
  State<MunculAnimasi> createState() => _MunculAnimasiState();
}

class _MunculAnimasiState extends State<MunculAnimasi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _kurva;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.durasi;
    _controller = AnimationController(vsync: this, duration: total);
    final mulai = total.inMilliseconds == 0
        ? 0.0
        : widget.delay.inMilliseconds / total.inMilliseconds;
    _kurva = CurvedAnimation(
      parent: _controller,
      curve: Interval(mulai, 1.0, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _kurva,
      child: widget.child,
      builder: (context, child) {
        final t = _kurva.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * widget.geser),
            child: Transform.scale(
              scale: widget.skalaAwal + (1 - widget.skalaAwal) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Efek menekan: [child] mengecil sedikit saat disentuh.
class TekanSkala extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const TekanSkala({super.key, required this.child, this.onTap});

  @override
  State<TekanSkala> createState() => _TekanSkalaState();
}

class _TekanSkalaState extends State<TekanSkala> {
  bool _ditekan = false;

  void _atur(bool nilai) {
    if (widget.onTap == null) return;
    setState(() => _ditekan = nilai);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _atur(true),
      onTapUp: (_) => _atur(false),
      onTapCancel: () => _atur(false),
      child: AnimatedScale(
        scale: _ditekan ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Angka yang berhitung naik dari 0 (atau nilai sebelumnya) ke [nilai].
class AngkaBerjalan extends StatelessWidget {
  final int nilai;
  final String Function(int) format;
  final TextStyle? style;

  const AngkaBerjalan({
    super.key,
    required this.nilai,
    required this.format,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: nilai),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

/// Lingkaran dengan ikon yang "meletup" (elastis) lalu diam, dengan cincin
/// gelombang di belakangnya. Dipakai untuk hasil pembayaran.
class IkonLetup extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final double ukuran;

  const IkonLetup({
    super.key,
    required this.ikon,
    required this.warna,
    this.ukuran = 96,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ukuran * 1.6,
      height: ukuran * 1.6,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1.0),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            builder: (context, v, _) => Opacity(
              opacity: (1 - (v - 0.6) / 0.4).clamp(0.0, 1.0) * 0.5,
              child: Container(
                width: ukuran * 1.6 * v,
                height: ukuran * 1.6 * v,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: warna, width: 3),
                ),
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, v, child) =>
                Transform.scale(scale: v, child: child),
            child: Icon(ikon, size: ukuran, color: warna),
          ),
        ],
      ),
    );
  }
}

/// Logo CC yang berdenyut pelan, untuk layar pemuatan.
class DenyutLogo extends StatefulWidget {
  final double ukuran;

  const DenyutLogo({super.key, this.ukuran = 88});

  @override
  State<DenyutLogo> createState() => _DenyutLogoState();
}

class _DenyutLogoState extends State<DenyutLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.scale(
        scale: 0.92 + 0.12 * Curves.easeInOut.transform(_controller.value),
        child: child,
      ),
      child: LogoCC(ukuran: widget.ukuran),
    );
  }
}

/// Ikon dalam lingkaran berhiaskan untuk tampilan kosong.
class IkonKosong extends StatelessWidget {
  final IconData ikon;

  const IkonKosong({super.key, required this.ikon});

  @override
  Widget build(BuildContext context) {
    return MunculAnimasi(
      skalaAwal: 0.7,
      geser: 12,
      child: Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.accent.withValues(alpha: 0.30),
        ),
        child: Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.accent, AppColors.secondary],
              ),
            ),
            child: Icon(ikon, size: 40, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
