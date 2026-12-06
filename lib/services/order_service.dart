import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/cart_item.dart';
import '../models/order_model.dart';
import 'wallet_service.dart';

import 'package:flutter/foundation.dart';

/// Sisi mahasiswa untuk koleksi `orders`: membuat pesanan, memantau status,
/// membatalkan, dan menandai kedaluwarsa. Perubahan status oleh penjual
/// (diproses, siap diambil, selesai, konfirmasi tunai) ada di sisi backend.
class OrderService {
  static const durasiTunai = Duration(minutes: 15);

  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('orders');

  /// Membuat pesanan dan mengembalikan id dokumennya.
  /// Pembayaran masih simulasi: metode digital langsung "lunas",
  /// tunai menunggu dibayar di kasir sampai `expiresAt`.
  Future<String> createOrder({
    required List<CartItem> items,
    required String kantinId,
    required String kantinNama,
    required String metodeBayar,
    required String tipePesanan,
    required String jamAmbil,
    String buktiBayar = '',
    String rincianBayar = '',
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Pengguna belum login');

    if (items.isEmpty) {
      throw StateError('Keranjang masih kosong.');
    }

    final tunai = metodeBayar == PaymentMethod.tunai;
    final kantinPay = metodeBayar == PaymentMethod.kantinpay;

    final now = DateTime.now();
    final total = items.fold<int>(0, (s, i) => s + i.subtotal);

    if (total <= 0) {
      throw StateError('Total pesanan tidak valid.');
    }

    final ref = _col.doc();

    final dataPesanan = {
      'userId': uid,
      'kantinId': kantinId,
      'kantinNama': kantinNama,
      'items': items.map((i) => OrderItem.fromCart(i).toMap()).toList(),
      'total': total,
      'metodeBayar': metodeBayar,
      'statusBayar': tunai ? PaymentStatus.belumBayar : PaymentStatus.lunas,
      'statusOrder': tunai ? OrderStatus.menungguBayar : OrderStatus.dibayar,
      'kodePesanan': _buatKode(),
      'tipePesanan': tipePesanan,
      'jamAmbil': jamAmbil,
      'expiresAt': tunai ? Timestamp.fromDate(now.add(durasiTunai)) : null,
      'createdAt': Timestamp.fromDate(now),
      'dikembalikan': false,
      if (buktiBayar.isNotEmpty) 'buktiBayar': buktiBayar,
      if (rincianBayar.isNotEmpty) 'rincianBayar': rincianBayar,
    };

    if (kantinPay) {
      final userRef = _db.collection('users').doc(uid);

      await _db.runTransaction((transaction) async {
        final userSnapshot = await transaction.get(userRef);

        if (!userSnapshot.exists) {
          throw StateError('Data pengguna tidak ditemukan.');
        }

        final saldo = WalletService.saldoDari(userSnapshot.data());

        if (saldo < total) {
          throw StateError(
            'Saldo KantinPay tidak cukup. '
            'Saldo kamu Rp$saldo, total pesanan Rp$total.',
          );
        }

        transaction.update(userRef, {'saldo': saldo - total});

        transaction.set(ref, dataPesanan);
      });
    } else {
      await ref.set(dataPesanan);
    }

    return ref.id;
  }

  /// Semua pesanan milik pengguna yang sedang login, terbaru di atas.
  /// Diurutkan di aplikasi supaya tidak butuh composite index Firestore.
  /// Semua pesanan milik pengguna yang sedang login.
  Stream<List<OrderModel>> streamPesananSaya() {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return _col.where('userId', isEqualTo: uid).snapshots().map((s) {
      final list = s.docs
          .map((d) => OrderModel.fromMap(d.data(), d.id))
          .toList();

      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return list;
    });
  } // Penutup streamPesananSaya harus ada di sini!

  StreamSubscription<List<OrderModel>> pantauRefund() {
    return streamPesananSaya().listen((pesanan) {
      for (final order in pesanan) {
        if (order.perluRefund) {
          unawaited(_prosesRefund(order.id));
        }
      }
    });
  }

  /// Mengambil seluruh pesanan yang ditujukan ke kantin penjual.
  Stream<List<OrderModel>> streamPesananMasuk(String kantinId) {
    if (kantinId.isEmpty) {
      throw ArgumentError('kantinId tidak boleh kosong');
    }

    return _col.where('kantinId', isEqualTo: kantinId).snapshots().map((
      snapshot,
    ) {
      final daftarPesanan = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
          .toList();

      daftarPesanan.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return daftarPesanan;
    });
  }

  /// Satu pesanan, diperbarui real-time (null jika tidak ditemukan).
  Stream<OrderModel?> streamPesanan(String id) {
    return _col.doc(id).snapshots().map((d) {
      final data = d.data();
      if (!d.exists || data == null) return null;
      return OrderModel.fromMap(data, d.id);
    });
  }

  /// Tandai pesanan tunai yang lewat batas waktu sebagai kedaluwarsa.
  Future<void> tandaiKedaluwarsa(OrderModel o) async {
    if (!o.isExpiredNow) return;
    try {
      await _col.doc(o.id).update({
        'statusBayar': PaymentStatus.kedaluwarsa,
        'statusOrder': OrderStatus.kedaluwarsa,
      });
    } catch (_) {
      // Gagal menulis (offline / aturan Firestore): tampilan tetap
      // menghitung kedaluwarsa dari expiresAt, jadi aman diabaikan.
    }
  }

  Future<void> batalkan(String id) {
    return _col.doc(id).update({'statusOrder': OrderStatus.dibatalkan});
  }

  /// Penjual mengonfirmasi pembayaran tunai.
  /// Jika sudah melewati expiresAt, pesanan ditandai kedaluwarsa.
  Future<void> confirmCashPayment(String orderId) async {
    final ref = _col.doc(orderId);

    final berhasil = await _db.runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();

      if (!snapshot.exists || data == null) {
        throw StateError('Pesanan tidak ditemukan.');
      }

      if (data['metodeBayar'] != PaymentMethod.tunai) {
        throw StateError('Pesanan ini bukan pembayaran tunai.');
      }

      if (data['statusBayar'] != PaymentStatus.belumBayar ||
          data['statusOrder'] != OrderStatus.menungguBayar) {
        throw StateError('Pesanan tidak sedang menunggu pembayaran.');
      }

      final batasWaktu = data['expiresAt'];

      if (batasWaktu is! Timestamp) {
        throw StateError('Batas waktu pembayaran tidak ditemukan.');
      }

      // Periksa apakah batas waktu pembayaran sudah lewat.
      if (DateTime.now().isAfter(batasWaktu.toDate())) {
        transaction.update(ref, {
          'statusBayar': PaymentStatus.kedaluwarsa,
          'statusOrder': OrderStatus.kedaluwarsa,
        });

        return false;
      }

      // Pembayaran tunai berhasil dikonfirmasi penjual.
      transaction.update(ref, {
        'statusBayar': PaymentStatus.lunas,
        'statusOrder': OrderStatus.dibayar,
      });

      return true;
    });

    if (!berhasil) {
      throw StateError(
        'Pembayaran sudah melewati batas waktu dan pesanan kedaluwarsa.',
      );
    }
  }

  /// Fungsi bantuan untuk mengubah status pesanan oleh penjual.
  /// Hanya pesanan yang memenuhi status sebelumnya yang bisa diubah.
  Future<void> _ubahStatusPenjual({
    required String orderId,
    required List<String> statusDiizinkan,
    required String statusBaru,
    bool wajibLunas = true,
  }) async {
    final ref = _col.doc(orderId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();

      if (!snapshot.exists || data == null) {
        throw StateError('Pesanan tidak ditemukan.');
      }

      final statusLama = data['statusOrder'];
      final statusBayar = data['statusBayar'];

      // Memastikan perubahan status mengikuti alur pesanan.
      if (!statusDiizinkan.contains(statusLama)) {
        throw StateError('Status pesanan tidak sesuai untuk perubahan ini.');
      }

      // Pesanan harus lunas sebelum mulai diproses.
      if (wajibLunas && statusBayar != PaymentStatus.lunas) {
        throw StateError('Pesanan belum dibayar.');
      }

      transaction.update(ref, {'statusOrder': statusBaru});
    });
  }

  /// Memeriksa status dan menghitung total qty per ID menu.
  /// Fungsi murni ini juga dapat diuji tanpa koneksi Firebase.
  static Map<String, int> kebutuhanStok(Map<String, dynamic> data) {
    if (data['statusOrder'] != OrderStatus.dibayar) {
      throw StateError('Status pesanan tidak sesuai untuk perubahan ini.');
    }
    if (data['statusBayar'] != PaymentStatus.lunas) {
      throw StateError('Pesanan belum dibayar.');
    }
    final items = data['items'];
    if (items is! List || items.isEmpty) {
      throw StateError('Data item pesanan tidak valid.');
    }
    final kebutuhan = <String, int>{};
    for (final item in items) {
      if (item is! Map) {
        throw StateError('Data item pesanan tidak valid.');
      }
      final menuId = item['menuId'];
      final qty = item['qty'];
      if (menuId is! String ||
          menuId.trim().isEmpty ||
          menuId.contains('/') ||
          qty is! int ||
          qty <= 0) {
        throw StateError('Data item pesanan tidak valid.');
      }
      kebutuhan.update(menuId, (jumlah) => jumlah + qty, ifAbsent: () => qty);
    }
    return kebutuhan;
  }

  /// Menghitung field menu yang akan ditulis dalam transaksi.
  static Map<String, dynamic> perubahanStokMenu({
    required Map<String, dynamic>? menu,
    required String kantinId,
    required int qty,
  }) {
    if (menu == null) {
      throw StateError('Menu pesanan tidak ditemukan.');
    }
    if (kantinId.isEmpty || menu['kantinId'] != kantinId) {
      throw StateError('Menu bukan milik kantin pesanan.');
    }
    final stok = menu['stok'];
    if (stok is! int || stok < 0 || qty <= 0) {
      throw StateError('Data stok menu tidak valid.');
    }
    if (stok < qty) {
      throw StateError('Stok menu tidak mencukupi.');
    }
    final sisa = stok - qty;
    return {'stok': sisa, if (sisa == 0) 'tersedia': false};
  }

  /// Mendeteksi aksi yang sudah tidak sesuai dengan status terbaru.
  static bool statusSudahBerubah(Object error) {
    final pesan = error.toString();
    return pesan.contains('Status pesanan tidak sesuai untuk perubahan ini') ||
        pesan.contains('Pesanan tidak sedang menunggu pembayaran');
  }

  /// Pesan ramah untuk penjual, tanpa menampilkan exception mentah.
  static String pesanKesalahanAksi(Object error) {
    if (statusSudahBerubah(error)) {
      return 'Pesanan sudah diperbarui. Periksa status terbaru.';
    }
    final pesan = error.toString();
    if (pesan.contains('Stok menu tidak mencukupi')) {
      return 'Stok menu tidak mencukupi. Periksa stok atau tolak pesanan.';
    }
    if (pesan.contains('Menu pesanan tidak ditemukan')) {
      return 'Menu pesanan tidak ditemukan. Periksa menu atau tolak pesanan.';
    }
    if (pesan.contains('Pesanan belum dibayar')) {
      return 'Pesanan belum dibayar. Konfirmasi pembayaran terlebih dahulu.';
    }
    if (pesan.contains('Pembayaran sudah melewati batas waktu')) {
      return 'Waktu pembayaran sudah berakhir. Pesanan kedaluwarsa.';
    }
    return 'Pesanan gagal diperbarui. Silakan coba lagi.';
  }

  /// Penjual mulai memasak: kurangi stok dan ubah status secara atomik.
  Future<void> startCooking(String orderId) async {
    final ref = _col.doc(orderId);
    final menus = _db.collection('menus');

    await _db.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw StateError('Pesanan tidak ditemukan.');
      }

      // Saat transaksi diulang, status dan stok dibaca ulang dari Firestore.
      final kebutuhan = kebutuhanStok(data);
      final kantinId = data['kantinId'];
      if (kantinId is! String || kantinId.trim().isEmpty) {
        throw StateError('Data kantin pesanan tidak valid.');
      }

      final perubahan =
          <DocumentReference<Map<String, dynamic>>, Map<String, dynamic>>{};

      // Selesaikan semua pembacaan sebelum menulis dokumen apa pun.
      for (final item in kebutuhan.entries) {
        final menuRef = menus.doc(item.key);
        final menuSnapshot = await transaction.get(menuRef);
        perubahan[menuRef] = perubahanStokMenu(
          menu: menuSnapshot.data(),
          kantinId: kantinId,
          qty: item.value,
        );
      }

      // Jika satu item gagal, tidak ada stok atau status yang ikut berubah.
      for (final item in perubahan.entries) {
        transaction.update(item.key, item.value);
      }
      transaction.update(ref, {'statusOrder': OrderStatus.diproses});
    });
  }

  /// Penjual menandai pesanan sudah siap diambil.
  Future<void> markReady(String orderId) {
    return _ubahStatusPenjual(
      orderId: orderId,
      statusDiizinkan: [OrderStatus.diproses],
      statusBaru: OrderStatus.siapDiambil,
    );
  }

  /// Penjual menandai pesanan sudah selesai.
  Future<void> completeOrder(String orderId) {
    return _ubahStatusPenjual(
      orderId: orderId,
      statusDiizinkan: [OrderStatus.siapDiambil],
      statusBaru: OrderStatus.selesai,
    );
  }

  /// Penjual menolak pesanan yang belum diproses.
  Future<void> rejectOrder(String orderId) {
    return _ubahStatusPenjual(
      orderId: orderId,
      statusDiizinkan: [OrderStatus.menungguBayar, OrderStatus.dibayar],
      statusBaru: OrderStatus.dibatalkan,
      wajibLunas: false,
    );
  }

  Future<void> _prosesRefund(String orderId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    final orderRef = _col.doc(orderId);
    final userRef = _db.collection('users').doc(uid);

    try {
      await _db.runTransaction((transaction) async {
        // Baca data pesanan terlebih dahulu.
        final orderSnapshot = await transaction.get(orderRef);

        if (!orderSnapshot.exists) return;

        final data = orderSnapshot.data()!;

        // Pastikan pesanan memang milik pengguna yang login.
        if (data['userId'] != uid) return;

        // Pastikan pesanan menggunakan KantinPay.
        if (data['metodeBayar'] != PaymentMethod.kantinpay) {
          return;
        }

        // Pastikan pesanan sudah dibayar dan dibatalkan.
        if (data['statusBayar'] != PaymentStatus.lunas ||
            data['statusOrder'] != OrderStatus.dibatalkan) {
          return;
        }

        // Jangan mengembalikan saldo dua kali.
        if (data['dikembalikan'] == true) return;

        final total = (data['total'] as num).toInt();

        if (total <= 0) return;

        // Baca saldo pengguna.
        final userSnapshot = await transaction.get(userRef);

        if (!userSnapshot.exists) return;

        final saldo = WalletService.saldoDari(userSnapshot.data());

        // Kembalikan saldo dan tandai refund dalam transaksi yang sama.
        transaction.update(userRef, {'saldo': saldo + total});

        transaction.update(orderRef, {'dikembalikan': true});
      });
    } catch (e) {
      debugPrint('Gagal memproses refund KantinPay: $e');
    }
  }

  String _buatKode() => 'CC-${Random().nextInt(9000) + 1000}';
}
