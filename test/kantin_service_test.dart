import 'package:canteen_corner/services/kantin_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('KantinService.pesanKesalahanJamBuka', () {
    test('format benar -> null', () {
      expect(KantinService.pesanKesalahanJamBuka('07.00 - 16.00'), isNull);
    });

    test('rentang melewati tengah malam tetap valid', () {
      expect(KantinService.pesanKesalahanJamBuka('20.00 - 02.00'), isNull);
    });

    test('teks kosong atau bebas ditolak', () {
      expect(KantinService.pesanKesalahanJamBuka(''), isNotNull);
      expect(KantinService.pesanKesalahanJamBuka('sepanjang hari'), isNotNull);
    });

    test('jam atau menit di luar batas ditolak', () {
      expect(KantinService.pesanKesalahanJamBuka('25.00 - 16.00'), isNotNull);
      expect(KantinService.pesanKesalahanJamBuka('07.00 - 16.75'), isNotNull);
    });

    test('jam buka sama dengan jam tutup ditolak', () {
      expect(KantinService.pesanKesalahanJamBuka('08.00 - 08.00'), isNotNull);
    });
  });
}
