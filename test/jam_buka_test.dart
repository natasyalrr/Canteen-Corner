import 'package:canteen_corner/utils/jam_buka.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JamBuka.sedangBuka', () {
    test('buka di dalam rentang jam', () {
      expect(
        JamBuka.sedangBuka('07.00 - 16.00', DateTime(2026, 11, 23, 10, 30)),
        isTrue,
      );
    });

    test('tutup di luar rentang jam', () {
      expect(
        JamBuka.sedangBuka('07.00 - 16.00', DateTime(2026, 11, 23, 16, 0)),
        isFalse,
      );
      expect(
        JamBuka.sedangBuka('07.00 - 16.00', DateTime(2026, 11, 23, 6, 59)),
        isFalse,
      );
    });

    test('mengenali format dengan titik dua', () {
      expect(
        JamBuka.sedangBuka('08:00-15:00', DateTime(2026, 11, 23, 9, 0)),
        isTrue,
      );
    });

    test('rentang melewati tengah malam', () {
      expect(
        JamBuka.sedangBuka('20.00 - 02.00', DateTime(2026, 11, 23, 23, 0)),
        isTrue,
      );
      expect(
        JamBuka.sedangBuka('20.00 - 02.00', DateTime(2026, 11, 23, 12, 0)),
        isFalse,
      );
    });

    test('format tidak dikenali mengembalikan null', () {
      expect(JamBuka.sedangBuka(''), isNull);
      expect(JamBuka.sedangBuka('sepanjang hari'), isNull);
    });
  });

  group('JamBuka.format', () {
    test('menyusun teks dengan nol di depan', () {
      expect(JamBuka.format(7, 0, 16, 0), '07.00 - 16.00');
      expect(JamBuka.format(8, 5, 15, 30), '08.05 - 15.30');
    });

    test('hasil format selalu valid dan terbaca sedangBuka', () {
      final teks = JamBuka.format(7, 0, 16, 0);
      expect(JamBuka.pesanKesalahan(teks), isNull);
      expect(JamBuka.sedangBuka(teks, DateTime(2026, 12, 7, 10, 0)), isTrue);
    });
  });

  group('JamBuka.pesanKesalahan', () {
    test('valid -> null', () {
      expect(JamBuka.pesanKesalahan('07.00 - 16.00'), isNull);
    });

    test('format salah ditolak', () {
      expect(JamBuka.pesanKesalahan('07:00-16:00'), isNotNull);
      expect(JamBuka.pesanKesalahan(''), isNotNull);
    });

    test('jam atau menit tidak wajar ditolak', () {
      expect(JamBuka.pesanKesalahan('24.00 - 16.00'), isNotNull);
      expect(JamBuka.pesanKesalahan('07.60 - 16.00'), isNotNull);
    });

    test('jam buka sama dengan jam tutup ditolak', () {
      expect(JamBuka.pesanKesalahan('10.00 - 10.00'), isNotNull);
    });
  });
}
