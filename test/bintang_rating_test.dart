// Tes widget komponen bintang rating (tanpa Firebase).
import 'package:canteen_corner/theme/app_theme.dart';
import 'package:canteen_corner/widgets/bintang_rating.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _bungkus(Widget child) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('BintangRating', () {
    testWidgets('selalu menampilkan 5 bintang', (tester) async {
      await tester.pumpWidget(_bungkus(const BintangRating(rating: 0)));
      final isi = find.byIcon(Icons.star_rounded).evaluate().length;
      final kosong = find.byIcon(Icons.star_outline_rounded).evaluate().length;
      expect(isi + kosong, 5);
    });

    testWidgets('jumlah bintang terisi sama dengan rating', (tester) async {
      for (var r = 0; r <= 5; r++) {
        await tester.pumpWidget(_bungkus(BintangRating(rating: r)));
        expect(find.byIcon(Icons.star_rounded), findsNWidgets(r), reason: '$r');
        expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(5 - r),
            reason: '$r');
      }
    });

    testWidgets('mengetuk bintang memanggil onChanged dengan nomornya',
        (tester) async {
      final nilai = ValueNotifier<int>(0);
      await tester.pumpWidget(_bungkus(ValueListenableBuilder<int>(
        valueListenable: nilai,
        builder: (context, v, _) =>
            BintangRating(rating: v, onChanged: (x) => nilai.value = x),
      )));

      await tester.tap(find.byKey(const ValueKey('bintang_4')));
      await tester.pump();
      expect(nilai.value, 4);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));

      await tester.tap(find.byKey(const ValueKey('bintang_2')));
      await tester.pump();
      expect(nilai.value, 2);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
    });

    testWidgets('mode baca saja tidak punya tombol', (tester) async {
      await tester.pumpWidget(_bungkus(const BintangRating(rating: 3)));
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('mode interaktif punya 5 tombol', (tester) async {
      await tester.pumpWidget(
          _bungkus(BintangRating(rating: 0, onChanged: (_) {})));
      expect(find.byType(IconButton), findsNWidgets(5));
    });

    test('label rating dalam bahasa Indonesia', () {
      expect(BintangRating.label(0), 'Ketuk bintang untuk menilai');
      expect(BintangRating.label(1), 'Sangat kurang');
      expect(BintangRating.label(3), 'Cukup');
      expect(BintangRating.label(5), 'Sangat puas');
    });
  });
}
