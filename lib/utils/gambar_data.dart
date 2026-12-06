import 'dart:convert';
import 'dart:typed_data';

/// Jenis gambar yang diizinkan aplikasi (hanya JPG dan PNG).
enum JenisGambar { jpeg, png }

/// Pembantu gambar yang disimpan sebagai "data URI" langsung di Firestore
/// (tanpa Firebase Storage). Contoh: `data:image/jpeg;base64,/9j/4AAQ...`.
class GambarData {
  static const awalanJpeg = 'data:image/jpeg;base64,';
  static const awalanPng = 'data:image/png;base64,';

  /// Mengenali JPG/PNG dari byte awal berkas (bukan dari nama berkas),
  /// sehingga berkas yang hanya diganti ekstensinya tetap ditolak.
  static JenisGambar? deteksi(Uint8List b) {
    if (b.length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
      return JenisGambar.jpeg;
    }
    if (b.length >= 8 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47 &&
        b[4] == 0x0D &&
        b[5] == 0x0A &&
        b[6] == 0x1A &&
        b[7] == 0x0A) {
      return JenisGambar.png;
    }
    return null;
  }

  /// Nama berkas boleh tanpa ekstensi (mis. nama sementara di web),
  /// tetapi bila ada ekstensi harus jpg, jpeg, atau png.
  static bool ekstensiDiizinkan(String nama) {
    final n = nama.trim().toLowerCase();
    final titik = n.lastIndexOf('.');
    if (titik < 0 || titik == n.length - 1) return true;
    final ext = n.substring(titik + 1);
    return ext == 'jpg' || ext == 'jpeg' || ext == 'png';
  }

  /// Mengubah byte gambar menjadi data URI. Melempar [FormatException]
  /// bila bukan JPG/PNG.
  static String keDataUri(Uint8List bytes) {
    final jenis = deteksi(bytes);
    if (jenis == null) {
      throw const FormatException('Format gambar harus JPG atau PNG');
    }
    final awalan = jenis == JenisGambar.png ? awalanPng : awalanJpeg;
    return '$awalan${base64Encode(bytes)}';
  }

  static bool adalahDataUri(String s) =>
      s.startsWith(awalanJpeg) || s.startsWith(awalanPng);

  /// Kebalikan [keDataUri]. Mengembalikan null bila bukan data URI yang valid.
  static Uint8List? dariDataUri(String s) {
    if (!adalahDataUri(s)) return null;
    try {
      return base64Decode(s.substring(s.indexOf(',') + 1));
    } catch (_) {
      return null;
    }
  }
}
