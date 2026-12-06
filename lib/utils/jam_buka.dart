/// Membaca teks jam buka kantin (mis. "07.00 - 16.00") dan menentukan
/// apakah kantin sedang buka.
class JamBuka {
  static final _pola =
      RegExp(r'(\d{1,2})\s*[.:]\s*(\d{2})\s*-\s*(\d{1,2})\s*[.:]\s*(\d{2})');

  static final _polaUtuh =
      RegExp(r'^(\d{1,2})\.(\d{2}) - (\d{1,2})\.(\d{2})$');

  /// Menyusun teks jam buka dari dua waktu, mis. `format(7, 0, 16, 0)`
  /// menjadi "07.00 - 16.00". Dipakai form ubah jam buka (time picker).
  static String format(
      int jamMulai, int menitMulai, int jamSelesai, int menitSelesai) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(jamMulai)}.${dua(menitMulai)} - '
        '${dua(jamSelesai)}.${dua(menitSelesai)}';
  }

  /// Pesan kesalahan untuk teks jam buka [teks], atau null kalau valid.
  /// Format yang diterima: "07.00 - 16.00".
  static String? pesanKesalahan(String teks) {
    final m = _polaUtuh.firstMatch(teks.trim());
    if (m == null) return 'Format jam buka harus seperti 07.00 - 16.00';

    final jamMulai = int.parse(m[1]!);
    final menitMulai = int.parse(m[2]!);
    final jamSelesai = int.parse(m[3]!);
    final menitSelesai = int.parse(m[4]!);
    if (jamMulai > 23 ||
        jamSelesai > 23 ||
        menitMulai > 59 ||
        menitSelesai > 59) {
      return 'Jam harus 00-23 dan menit 00-59';
    }
    if (jamMulai * 60 + menitMulai == jamSelesai * 60 + menitSelesai) {
      return 'Jam buka dan jam tutup tidak boleh sama';
    }
    return null;
  }

  /// true = buka, false = tutup, null = format teks tidak dikenali.
  static bool? sedangBuka(String jamBuka, [DateTime? sekarang]) {
    final m = _pola.firstMatch(jamBuka);
    if (m == null) return null;

    final mulai = int.parse(m[1]!) * 60 + int.parse(m[2]!);
    final selesai = int.parse(m[3]!) * 60 + int.parse(m[4]!);
    final now = sekarang ?? DateTime.now();
    final menit = now.hour * 60 + now.minute;

    if (mulai <= selesai) return menit >= mulai && menit < selesai;
    // Jam buka melewati tengah malam, mis. 20.00 - 02.00.
    return menit >= mulai || menit < selesai;
  }
}
