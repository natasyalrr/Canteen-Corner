// Tes komponen animasi (tanpa Firebase).
import 'package:canteen_corner/theme/app_theme.dart';
import 'package:canteen_corner/widgets/animasi.dart';
import 'package:canteen_corner/widgets/hiasan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget bungkus(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  group('MunculAnimasi', () {
    test('delay berurutan dibatasi agar daftar panjang tidak lambat', () {
      expect(MunculAnimasi.berurutan(0), Duration.zero);
      expect(MunculAnimasi.berurutan(2), const Duration(milliseconds: 120));
      expect(MunculAnimasi.berurutan(50), const Duration(milliseconds: 480));
    });

    testWidgets('isinya tampil penuh setelah animasi selesai', (tester) async {
      await tester.pumpWidget(
        bungkus(
          const MunculAnimasi(
            delay: Duration(milliseconds: 100),
            child: Text('Halo'),
          ),
        ),
      );
      expect(find.text('Halo'), findsOneWidget);
      await tester.pumpAndSettle();
      final opacity = tester.widget<Opacity>(find.byType(Opacity).first);
      expect(opacity.opacity, 1.0);
    });
  });

  testWidgets('AngkaBerjalan berakhir di nilai akhir', (tester) async {
    await tester.pumpWidget(
      bungkus(AngkaBerjalan(nilai: 20000, format: (v) => 'Rp $v')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rp 20000'), findsOneWidget);
  });

  testWidgets('TekanSkala meneruskan ketukan', (tester) async {
    var ditekan = 0;
    await tester.pumpWidget(
      bungkus(
        Center(
          child: TekanSkala(onTap: () => ditekan++, child: const Text('Kartu')),
        ),
      ),
    );
    await tester.tap(find.text('Kartu'));
    await tester.pumpAndSettle();
    expect(ditekan, 1);
  });

  testWidgets('IkonLetup dan IkonKosong tampil', (tester) async {
    await tester.pumpWidget(
      bungkus(
        const Column(
          children: [
            IkonLetup(ikon: Icons.check_circle, warna: Colors.green),
            IkonKosong(ikon: Icons.search_off),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.search_off), findsOneWidget);
  });

  testWidgets('appBarCC memasang gradasi dan judul', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(appBar: appBarCC(title: const Text('Judul'))),
      ),
    );
    expect(find.text('Judul'), findsOneWidget);
    expect(find.byType(AppBarGradien), findsOneWidget);
  });

  testWidgets('JudulSeksi menampilkan teks', (tester) async {
    await tester.pumpWidget(bungkus(const JudulSeksi('Daftar Kantin')));
    expect(find.text('Daftar Kantin'), findsOneWidget);
  });
}
