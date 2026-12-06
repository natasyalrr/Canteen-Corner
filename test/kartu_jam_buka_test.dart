// Tes kartu jam buka di Kelola Menu dengan penyimpan palsu (tanpa Firebase).
import 'package:canteen_corner/models/kantin_model.dart';
import 'package:canteen_corner/theme/app_theme.dart';
import 'package:canteen_corner/widgets/kartu_jam_buka.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pasang(
  WidgetTester tester, {
  required String jamBuka,
  List<List<String>>? dipanggil,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: KartuJamBuka(
        kantin: KantinModel(
          id: 'k1',
          nama: 'Kantin Pusat',
          jamBuka: jamBuka,
          ownerUid: 'u1',
        ),
        onSimpan: (id, teks) async => dipanggil?.add([id, teks]),
      ),
    ),
  ));
}

void main() {
  testWidgets('menampilkan jam buka yang tersimpan', (tester) async {
    await _pasang(tester, jamBuka: '08.30 - 21.45');

    expect(find.text('Jam buka'), findsOneWidget);
    expect(find.text('08.30 - 21.45'), findsOneWidget);
    expect(find.text('Ubah'), findsOneWidget);
  });

  testWidgets('jam buka kosong tampil sebagai Belum diatur', (tester) async {
    await _pasang(tester, jamBuka: '');

    expect(find.text('Belum diatur'), findsOneWidget);
    expect(find.text('Buka'), findsNothing);
    expect(find.text('Tutup'), findsNothing);
  });

  testWidgets('Ubah lalu Simpan memperbarui kartu dan menampilkan pesan sukses',
      (tester) async {
    final dipanggil = <List<String>>[];
    await _pasang(tester, jamBuka: '', dipanggil: dipanggil);

    await tester.tap(find.text('Ubah'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Jam Buka'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(dipanggil, [
      ['k1', '07.00 - 16.00'],
    ]);
    expect(find.text('Belum diatur'), findsNothing);
    expect(find.text('07.00 - 16.00'), findsOneWidget);
    expect(find.text('Jam buka berhasil diubah menjadi 07.00 - 16.00'),
        findsOneWidget);
  });
}
