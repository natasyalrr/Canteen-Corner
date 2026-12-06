/// Membaca teks jam buka (mis. "07.00 - 16.00") menjadi empat angka
/// supaya bisa dipakai sebagai nilai awal time picker di form ubah jam buka.
class JamBukaInput {
  static final _pola = RegExp(
    r'^\s*(\d{1,2})\s*[.:]\s*(\d{2})\s*-\s*(\d{1,2})\s*[.:]\s*(\d{2})\s*$',
  );

  /// Mengembalikan `[jamMulai, menitMulai, jamSelesai, menitSelesai]`,
  /// atau null kalau teks kosong, formatnya tidak dikenali, atau angkanya
  /// di luar batas (jam 00-23, menit 00-59).
  static List<int>? baca(String teks) {
    final m = _pola.firstMatch(teks);
    if (m == null) return null;
    final angka = [for (var i = 1; i <= 4; i++) int.parse(m[i]!)];
    if (angka[0] > 23 || angka[2] > 23 || angka[1] > 59 || angka[3] > 59) {
      return null;
    }
    return angka;
  }
}
