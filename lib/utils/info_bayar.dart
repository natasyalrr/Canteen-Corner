import '../models/order_model.dart';

/// Satu tujuan pembayaran (bank atau e-wallet). Semua nomor di bawah ini
/// PALSU dan hanya untuk simulasi tugas kuliah.
class RekeningBayar {
  final String kode;
  final String nama;
  final String nomor;
  final String atasNama;

  const RekeningBayar(this.kode, this.nama, this.nomor, this.atasNama);

  /// Nomor tanpa spasi/tanda hubung, untuk disalin.
  String get nomorPolos => nomor.replaceAll(RegExp(r'[^0-9]'), '');

  /// Ringkasan yang disimpan di pesanan, mis. "BCA 8277 0012 3456".
  String get ringkas => '$nama $nomor';
}

class InfoBayar {
  static const namaToko = 'CanteenCorner Kantin';

  static const bank = [
    RekeningBayar('bca', 'BCA', '8277 0012 3456', namaToko),
    RekeningBayar('bni', 'BNI', '0612 3456 789', namaToko),
    RekeningBayar('bri', 'BRI', '0034 01 123456 50 7', namaToko),
    RekeningBayar('mandiri', 'Mandiri', '1370 0098 7654 3', namaToko),
  ];

  static const ewallet = [
    RekeningBayar('gopay', 'GoPay', '0812 3456 7001', namaToko),
    RekeningBayar('ovo', 'OVO', '0812 3456 7002', namaToko),
    RekeningBayar('dana', 'DANA', '0812 3456 7003', namaToko),
    RekeningBayar('shopeepay', 'ShopeePay', '0812 3456 7004', namaToko),
  ];

  /// Metode yang wajib mengunggah bukti pembayaran.
  static bool perluBukti(String metode) =>
      metode == PaymentMethod.qris ||
      metode == PaymentMethod.ewallet ||
      metode == PaymentMethod.transfer;

  /// Metode yang mengharuskan memilih bank / e-wallet tujuan.
  static bool perluPilihRekening(String metode) =>
      metode == PaymentMethod.ewallet || metode == PaymentMethod.transfer;

  static List<RekeningBayar> daftarUntuk(String metode) =>
      metode == PaymentMethod.ewallet ? ewallet : bank;

  static RekeningBayar? cari(String metode, String? kode) {
    if (kode == null) return null;
    for (final r in daftarUntuk(metode)) {
      if (r.kode == kode) return r;
    }
    return null;
  }

  /// Matriks pola "mirip QR" (true = modul gelap). Ini BUKAN kode QR yang
  /// valid: hanya tiga penanda sudut, garis penyelaras, dan isi acak
  /// yang tetap (deterministik) untuk [seed] yang sama.
  static List<List<bool>> matriksQr(String seed, {int ukuran = 29}) {
    final m = List.generate(ukuran, (_) => List.filled(ukuran, false));

    // Isi acak deterministik (LCG sederhana).
    var x = 7;
    for (final c in seed.codeUnits) {
      x = (x * 31 + c) % 65537;
    }
    if (x == 0) x = 1;
    for (var r = 0; r < ukuran; r++) {
      for (var c = 0; c < ukuran; c++) {
        // LCG kecil (aman untuk Flutter web, tidak melebihi 2^53).
        x = (x * 75 + 74) % 65537;
        m[r][c] = ((x ^ (x >> 5)) & 1) == 1;
      }
    }

    // Garis penyelaras (timing) di baris dan kolom 6.
    for (var i = 8; i < ukuran - 8; i++) {
      m[6][i] = i.isEven;
      m[i][6] = i.isEven;
    }

    void penanda(int r0, int c0) {
      // Area 8x8 (7x7 penanda + 1 petak kosong di sekelilingnya).
      for (var r = -1; r <= 7; r++) {
        for (var c = -1; c <= 7; c++) {
          final rr = r0 + r;
          final cc = c0 + c;
          if (rr < 0 || cc < 0 || rr >= ukuran || cc >= ukuran) continue;
          final dalam = r >= 0 && r <= 6 && c >= 0 && c <= 6;
          final tepi = r == 0 || r == 6 || c == 0 || c == 6;
          final inti = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          m[rr][cc] = dalam && (tepi || inti);
        }
      }
    }

    penanda(0, 0);
    penanda(0, ukuran - 7);
    penanda(ukuran - 7, 0);
    return m;
  }
}
