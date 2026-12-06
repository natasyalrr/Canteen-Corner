// Tes pembaca teks jam buka untuk nilai awal form (tanpa Firebase).
import 'package:canteen_corner/utils/jam_buka.dart';
import 'package:canteen_corner/utils/jam_buka_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JamBukaInput.baca', () {
    test('teks standar dibaca menjadi empat angka', () {
      expect(JamBukaInput.baca('07.00 - 16.00'), [7, 0, 16, 0]);
      expect(JamBukaInput.baca('08.30 - 21.45'), [8, 30, 21, 45]);
    });

    test('format longgar (titik dua, tanpa nol di depan) tetap terbaca', () {
      expect(JamBukaInput.baca('7:00 - 16:00'), [7, 0, 16, 0]);
    });

    test('rentang melewati tengah malam terbaca apa adanya', () {
      expect(JamBukaInput.baca('20.00 - 02.00'), [20, 0, 2, 0]);
    });

    test('teks kosong, bebas, atau di luar batas -> null', () {
      expect(JamBukaInput.baca(''), isNull);
      expect(JamBukaInput.baca('sepanjang hari'), isNull);
      expect(JamBukaInput.baca('25.00 - 16.00'), isNull);
      expect(JamBukaInput.baca('07.00 - 16.75'), isNull);
    });

    test('hasil baca disusun kembali dengan JamBuka.format', () {
      final a = JamBukaInput.baca('7:05 - 16:00')!;
      expect(JamBuka.format(a[0], a[1], a[2], a[3]), '07.05 - 16.00');
    });
  });
}
