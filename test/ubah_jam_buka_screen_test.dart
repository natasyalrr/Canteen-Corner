// Tes layar Ubah Jam Buka dengan penyimpan palsu (tanpa Firebase).
import 'package:canteen_corner/models/kantin_model.dart';
import 'package:canteen_corner/screens/seller/ubah_jam_buka_screen.dart';
import 'package:canteen_corner/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

KantinModel _kantin(String jamBuka) => KantinModel(
      id: 'k1',
      nama: 'Kantin Pusat',
      lokasi: 'Gedung A',
      jamBuka: jamBuka,
      ownerUid: 'u1',
    );

void main() {
  late List<List<String>> dipanggil;
  String? hasilPop;

  setUp(() {
    dipanggil = [];
    hasilPop = null;
  });

  // Layar dibuka dari tombol supaya hasil Navigator.pop bisa dicek.
  Future<void> buka(
    WidgetTester tester, {
    required String jamBuka,
    SimpanJamBuka? simpan,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                hasilPop = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UbahJamBukaScreen(
                      kantin: _kantin(jamBuka),
                      onSimpan: simpan ??
                          (id, teks) async {
                            dipanggil.add([id, teks]);
                          },
                    ),
                  ),
                );
              },
              child: const Text('buka form'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('buka form'));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan jam buka yang tersimpan', (tester) async {
    await buka(tester, jamBuka: '08.30 - 21.45');

    expect(find.text('Ubah Jam Buka'), findsOneWidget);
    expect(find.text('Kantin Pusat'), findsOneWidget);
    expect(find.text('08.30'), findsOneWidget);
    expect(find.text('21.45'), findsOneWidget);
    expect(find.text('08.30 - 21.45'), findsOneWidget);
  });

  testWidgets('jam buka kosong memakai nilai awal 07.00 - 16.00',
      (tester) async {
    await buka(tester, jamBuka: '');

    expect(find.text('07.00'), findsOneWidget);
    expect(find.text('16.00'), findsOneWidget);
  });

  testWidgets('Simpan memanggil penyimpan lalu menutup layar', (tester) async {
    await buka(tester, jamBuka: '08.30 - 21.45');

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(dipanggil, [
      ['k1', '08.30 - 21.45'],
    ]);
    expect(hasilPop, '08.30 - 21.45');
    expect(find.text('Ubah Jam Buka'), findsNothing); // layar sudah tertutup
  });

  testWidgets('jam buka sama dengan jam tutup ditolak tanpa menyimpan',
      (tester) async {
    await buka(tester, jamBuka: '08.00 - 08.00');

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Jam buka dan jam tutup tidak boleh sama'),
        findsOneWidget);
    expect(dipanggil, isEmpty);
    expect(find.text('Ubah Jam Buka'), findsOneWidget); // masih terbuka
  });

  testWidgets('gagal menyimpan menampilkan pesan dan layar tetap terbuka',
      (tester) async {
    await buka(
      tester,
      jamBuka: '08.30 - 21.45',
      simpan: (id, teks) async => throw Exception('putus'),
    );

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Gagal menyimpan jam buka. Coba lagi.'), findsOneWidget);
    expect(hasilPop, isNull);
    expect(find.text('Ubah Jam Buka'), findsOneWidget);
  });

  testWidgets('bukan pemilik kantin (permission-denied) diberi pesan khusus',
      (tester) async {
    await buka(
      tester,
      jamBuka: '08.30 - 21.45',
      simpan: (id, teks) async => throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      ),
    );

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('hanya pemilik kantin'), findsOneWidget);
  });
}
