import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../utils/gambar_data.dart';

/// Hasil memilih gambar dari galeri / penyimpanan perangkat.
class GambarTerpilih {
  final Uint8List bytes;
  final String dataUri;
  final String nama;

  const GambarTerpilih({
    required this.bytes,
    required this.dataUri,
    required this.nama,
  });
}

/// Gambar ditolak (format salah, kebesaran, dan sebagainya).
/// [pesan] aman ditampilkan langsung ke pengguna.
class GambarDitolak implements Exception {
  final String pesan;
  const GambarDitolak(this.pesan);

  @override
  String toString() => pesan;
}

/// Membuka galeri HP (atau pemilih berkas di Chrome/laptop), lalu mengecilkan
/// gambarnya supaya muat disimpan di Firestore.
class PemilihGambar {
  static final ImagePicker _picker = ImagePicker();

  /// Mengembalikan null bila pengguna membatalkan pemilihan.
  static Future<GambarTerpilih?> dariGaleri({
    int sisiMaks = 800,
    int kualitas = 70,
    int byteMaks = 350 * 1024,
  }) async {
    final XFile? berkas = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: sisiMaks.toDouble(),
      maxHeight: sisiMaks.toDouble(),
      imageQuality: kualitas,
    );
    if (berkas == null) return null;

    if (!GambarData.ekstensiDiizinkan(berkas.name)) {
      throw const GambarDitolak('Format berkas harus JPG atau PNG.');
    }
    final bytes = await berkas.readAsBytes();
    if (GambarData.deteksi(bytes) == null) {
      throw const GambarDitolak('Isi berkas bukan gambar JPG atau PNG.');
    }
    if (bytes.length > byteMaks) {
      throw GambarDitolak(
        'Gambar terlalu besar (maksimal ${byteMaks ~/ 1024} KB '
        'setelah dikecilkan). Pilih gambar lain.',
      );
    }
    return GambarTerpilih(
      bytes: bytes,
      dataUri: GambarData.keDataUri(bytes),
      nama: berkas.name,
    );
  }
}
