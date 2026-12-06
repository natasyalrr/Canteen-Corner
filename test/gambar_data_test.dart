import 'dart:convert';
import 'dart:typed_data';

import 'package:canteen_corner/utils/gambar_data.dart';
import 'package:canteen_corner/utils/info_bayar.dart';
import 'package:canteen_corner/utils/menu_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);
  final png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 9]);
  final gif = Uint8List.fromList([0x47, 0x49, 0x46, 0x38, 0x39, 0x61]);

  group('GambarData', () {
    test('mengenali JPG dan PNG dari byte awal', () {
      expect(GambarData.deteksi(jpg), JenisGambar.jpeg);
      expect(GambarData.deteksi(png), JenisGambar.png);
    });

    test('menolak format lain dan data kosong', () {
      expect(GambarData.deteksi(gif), isNull);
      expect(GambarData.deteksi(Uint8List(0)), isNull);
      expect(() => GambarData.keDataUri(gif), throwsFormatException);
    });

    test('data URI bolak-balik', () {
      final uri = GambarData.keDataUri(jpg);
      expect(uri.startsWith(GambarData.awalanJpeg), isTrue);
      expect(GambarData.dariDataUri(uri), jpg);
      expect(GambarData.keDataUri(png).startsWith(GambarData.awalanPng), isTrue);
    });

    test('dariDataUri mengembalikan null untuk teks bukan data URI', () {
      expect(GambarData.dariDataUri('https://contoh.com/a.jpg'), isNull);
      expect(GambarData.dariDataUri('data:image/jpeg;base64,@@@'), isNull);
    });

    test('ekstensi berkas', () {
      expect(GambarData.ekstensiDiizinkan('bukti.JPG'), isTrue);
      expect(GambarData.ekstensiDiizinkan('bukti.jpeg'), isTrue);
      expect(GambarData.ekstensiDiizinkan('bukti.png'), isTrue);
      expect(GambarData.ekstensiDiizinkan('bukti.pdf'), isFalse);
      expect(GambarData.ekstensiDiizinkan('bukti.gif'), isFalse);
      expect(GambarData.ekstensiDiizinkan('blob-tanpa-ekstensi'), isTrue);
    });
  });

  group('MenuValidator.fotoUrl dengan foto unggahan', () {
    test('menerima data URI JPG/PNG', () {
      expect(MenuValidator.fotoUrl(GambarData.keDataUri(jpg)), isNull);
      expect(MenuValidator.fotoUrl(GambarData.keDataUri(png)), isNull);
    });

    test('menolak data URI yang kebesaran', () {
      final besar = GambarData.awalanJpeg +
          base64Encode(Uint8List(MenuValidator.fotoUnggahMaxChar));
      expect(MenuValidator.fotoUrl(besar), isNotNull);
    });

    test('menolak data URI jenis lain', () {
      expect(MenuValidator.fotoUrl('data:image/gif;base64,R0lGOA=='), isNotNull);
    });
  });

  group('InfoBayar', () {
    test('QR tiruan: ukuran, penanda sudut, dan deterministik', () {
      final a = InfoBayar.matriksQr('abc');
      final b = InfoBayar.matriksQr('abc');
      expect(a.length, 29);
      expect(a.every((r) => r.length == 29), isTrue);
      expect(a, b);
      // Penanda kiri-atas: tepi gelap, ring dalam terang, inti gelap.
      expect(a[0][0], isTrue);
      expect(a[1][1], isFalse);
      expect(a[3][3], isTrue);
      // Penanda kanan-atas dan kiri-bawah.
      expect(a[0][28], isTrue);
      expect(a[28][0], isTrue);
    });

    test('rekening dan bukti', () {
      expect(InfoBayar.perluBukti('qris'), isTrue);
      expect(InfoBayar.perluBukti('transfer'), isTrue);
      expect(InfoBayar.perluBukti('ewallet'), isTrue);
      expect(InfoBayar.perluBukti('tunai'), isFalse);
      expect(InfoBayar.perluBukti('kantinpay'), isFalse);
      expect(InfoBayar.perluPilihRekening('qris'), isFalse);
      final r = InfoBayar.cari('transfer', 'bca')!;
      expect(r.nomorPolos, '827700123456');
      expect(r.ringkas, 'BCA 8277 0012 3456');
      expect(InfoBayar.cari('transfer', 'gopay'), isNull);
      expect(InfoBayar.cari('ewallet', null), isNull);
    });
  });
}
