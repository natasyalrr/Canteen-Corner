import 'package:canteen_corner/services/wallet_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WalletService.pesanKesalahanTopUp', () {
    test('nominal kosong ditolak', () {
      expect(WalletService.pesanKesalahanTopUp(null), isNotNull);
    });

    test('di bawah minimum ditolak', () {
      expect(WalletService.pesanKesalahanTopUp(WalletService.minTopUp - 1),
          contains('Minimal'));
    });

    test('di atas maksimum ditolak', () {
      expect(WalletService.pesanKesalahanTopUp(WalletService.maxTopUp + 1),
          contains('Maksimal'));
    });

    test('batas minimum dan maksimum diterima', () {
      expect(WalletService.pesanKesalahanTopUp(WalletService.minTopUp), isNull);
      expect(WalletService.pesanKesalahanTopUp(WalletService.maxTopUp), isNull);
    });

    test('semua nominal pilihan cepat valid', () {
      for (final n in WalletService.pilihanNominal) {
        expect(WalletService.pesanKesalahanTopUp(n), isNull, reason: '$n');
      }
    });
  });

  group('WalletService.saldoDari', () {
    test('field saldo dibaca', () {
      expect(WalletService.saldoDari({'saldo': 25000}), 25000);
    });

    test('tanpa field saldo atau data kosong = 0', () {
      expect(WalletService.saldoDari({'nama': 'A'}), 0);
      expect(WalletService.saldoDari(null), 0);
    });
  });
}
