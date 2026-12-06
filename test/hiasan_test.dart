// Tes komponen hiasan UI (tanpa Firebase).
import 'package:canteen_corner/theme/app_theme.dart';
import 'package:canteen_corner/widgets/hiasan.dart';
import 'package:canteen_corner/widgets/kartu_saldo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget bungkus(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('HeaderMelengkung menampilkan isinya', (tester) async {
    await tester.pumpWidget(
      bungkus(const HeaderMelengkung(child: Text('Halo'))),
    );
    expect(find.text('Halo'), findsOneWidget);
  });

  testWidgets('LogoCC menampilkan teks CC', (tester) async {
    await tester.pumpWidget(bungkus(const Center(child: LogoCC())));
    expect(find.text('CC'), findsOneWidget);
  });

  test('dekorasiKartu memakai bayangan dan sudut membulat', () {
    final d = dekorasiKartu();
    expect(d.boxShadow, isNotEmpty);
    expect(d.borderRadius, isNotNull);
  });

  testWidgets('KartuSaldo menampilkan saldo dan tombol Top Up', (tester) async {
    var ditekan = false;
    await tester.pumpWidget(
      bungkus(
        Center(child: KartuSaldo(saldo: 20000, onTopUp: () => ditekan = true)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rp 20.000'), findsOneWidget);
    await tester.tap(find.text('Top Up'));
    expect(ditekan, isTrue);
  });
}
