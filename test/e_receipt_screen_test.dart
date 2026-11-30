// Tes layar E-Receipt: isi struk dan tombol salin (tanpa Firebase).
import 'package:canteen_corner/models/order_model.dart';
import 'package:canteen_corner/screens/order/e_receipt_screen.dart';
import 'package:canteen_corner/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

OrderModel _pesanan() => OrderModel(
      id: 'o1',
      userId: 'u1',
      kantinId: 'k1',
      kantinNama: 'Kantin Pusat',
      items: const [
        OrderItem(
          menuId: 'm1',
          nama: 'Nasi Goreng',
          harga: 15000,
          qty: 2,
          catatan: 'tidak pedas',
        ),
      ],
      total: 30000,
      metodeBayar: PaymentMethod.kantinpay,
      statusBayar: PaymentStatus.lunas,
      statusOrder: OrderStatus.selesai,
      kodePesanan: 'CC-042',
      tipePesanan: TipePesanan.makanDiTempat,
      jamAmbil: 'Secepatnya',
      expiresAt: null,
      createdAt: DateTime(2026, 11, 25, 9, 5),
    );

void main() {
  Future<void> bukaLayar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: EReceiptScreen(order: _pesanan()),
    ));
  }

  testWidgets('menampilkan data pesanan pada struk', (tester) async {
    await bukaLayar(tester);

    expect(find.text('Pembayaran Berhasil'), findsOneWidget);
    expect(find.text('CC-042'), findsOneWidget);
    expect(find.text('Kantin Pusat'), findsOneWidget);
    expect(find.text('Makan di tempat'), findsOneWidget);
    expect(find.text('Secepatnya'), findsOneWidget);
    expect(find.text('KantinPay'), findsOneWidget);
    expect(find.text('LUNAS'), findsOneWidget);
    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.text('Catatan: tidak pedas'), findsOneWidget);
    expect(find.text('Rp 30.000'), findsNWidgets(2)); // subtotal item + total
  });

  testWidgets('tombol Salin Struk menyalin teks struk', (tester) async {
    final disalin = <String>[];
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        disalin.add((call.arguments as Map)['text'] as String);
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await bukaLayar(tester);
    await tester.tap(find.text('Salin Struk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(disalin, hasLength(1));
    expect(disalin.single, contains('Kode pesanan : CC-042'));
    expect(disalin.single, contains('TOTAL : Rp 30.000'));
    expect(find.text('Struk berhasil disalin'), findsOneWidget);
  });
}
