import 'package:canteen_corner/models/order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OrderModel membaca bukti dan rincian bayar', () {
    final o = OrderModel.fromMap({
      'userId': 'u',
      'kantinId': 'k',
      'items': [],
      'total': 10000,
      'metodeBayar': 'transfer',
      'buktiBayar': 'data:image/png;base64,AAAA',
      'rincianBayar': 'BCA 8277 0012 3456',
    }, 'o1');
    expect(o.punyaBukti, isTrue);
    expect(o.rincianBayar, 'BCA 8277 0012 3456');
  });

  test('Pesanan lama tanpa bukti tetap terbaca', () {
    final o = OrderModel.fromMap({'userId': 'u', 'metodeBayar': 'tunai'}, 'o2');
    expect(o.punyaBukti, isFalse);
    expect(o.rincianBayar, '');
  });
}
