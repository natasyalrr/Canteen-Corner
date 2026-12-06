# Skema Firestore dan kontrak service

## Koleksi

| Koleksi | Field | Catatan |
|---|---|---|
| `users/{uid}` | uid, nama, email, role (`mahasiswa`/`penjual`), nim, saldo, createdAt | role tidak bisa diubah setelah dibuat; `saldo` (int, rupiah) = saldo KantinPay, dokumen lama tanpa `saldo` dianggap 0 |
| `kantins/{id}` | nama, lokasi, jamBuka, ownerUid | ownerUid = uid penjual pemilik |
| `menus/{id}` | kantinId, nama, harga, kategori, stok, fotoUrl, tersedia, deskripsi | kategori: Makanan, Minuman, Snack |
| `orders/{id}` | userId, kantinId, kantinNama, items[], total, metodeBayar, statusBayar, statusOrder, kodePesanan, tipePesanan, jamAmbil, expiresAt, dikembalikan, createdAt | lihat `lib/models/order_model.dart`; `metodeBayar` boleh `kantinpay`; `dikembalikan` = saldo KantinPay sudah dikembalikan (pesanan batal) |
| `reviews/{orderId}` | orderId, userId, userNama, kantinId, kantinNama, rating (1-5), komentar (maks 300), createdAt | ID dokumen = ID pesanan, satu ulasan per pesanan, hanya untuk pesanan `selesai`, tidak bisa diubah/dihapus |

## Siapa boleh apa (ringkasan `firestore.rules`)

| Koleksi | Mahasiswa | Penjual |
|---|---|---|
| users | baca dan ubah dokumen sendiri | sama |
| kantins | baca | baca; ubah dan hapus hanya kantin miliknya |
| menus | baca | tambah, ubah, hapus hanya di kantin miliknya |
| orders | buat atas nama sendiri (KantinPay: saldo harus berkurang sebesar total pada transaksi yang sama); baca pesanan sendiri; batal (sebelum diproses), tandai kedaluwarsa, atau klaim pengembalian saldo sekali saja | baca pesanan kantin miliknya; ubah **hanya** `statusOrder` dan `statusBayar` |
| reviews | baca; buat ulasan untuk pesanannya yang `selesai` (sekali) | baca |

Kalau butuh field baru di pesanan yang diubah penjual (mis. `diprosesAt`),
tambahkan namanya di `hasOnly([...])` pada fungsi `penjualMengubah` di `firestore.rules`.

## MenuService (`lib/services/menu_service.dart`)

| Method | Fungsi |
|---|---|
| `streamKantins()` / `streamMenus()` | Mahasiswa: baca katalog (data contoh jika kosong) |
| `streamKantinMilik(ownerUid)` | Penjual: kantin miliknya |
| `streamMenuKantin(kantinId)` | Penjual: menu satu kantin, tanpa data contoh |
| `tambahMenu(MenuModel)` | Tambah menu, mengembalikan id; `ArgumentError` jika tidak valid |
| `ubahMenu(MenuModel)` | Ubah semua field menu |
| `hapusMenu(id)` | Hapus menu |
| `setTersedia(id, bool)` | Tombol tersedia/tidak |
| `ubahStok(id, int)` | Ubah stok; stok 0 otomatis tidak tersedia |
| `kantinMilik(uid)` | Kantin pertama milik penjual (dipakai KelolaMenuScreen) |
| `streamMenusKantin(kantinId)` | Nama lain `streamMenuKantin` (dipakai KelolaMenuScreen) |
| `ubahTersedia(id, bool)` | Nama lain `setTersedia` (dipakai KelolaMenuScreen) |
| `MenuService.pesanKesalahan(MenuModel)` | Validasi untuk `validator` di form (null = valid) |
| `MenuService.kategoriMenu` | Daftar kategori untuk dropdown |

## KantinService (`lib/services/kantin_service.dart`)

| Method | Fungsi |
|---|---|
| `ubahJamBuka(kantinId, teks)` | Penjual mengubah jam buka kantin, mis. `07.00 - 16.00`; `ArgumentError` jika tidak valid |
| `KantinService.pesanKesalahanJamBuka(teks)` | Validasi untuk `validator` di form (null = valid) |
| `JamBuka.format(jamMulai, menitMulai, jamSelesai, menitSelesai)` | Menyusun teks jam buka dari hasil time picker |

Hak akses: hanya pemilik kantin yang boleh mengubah dokumennya (`ownsKantin` di
`firestore.rules`), jadi aturan tidak perlu diubah. Format yang diterima:
`HH.MM - HH.MM` (jam 00-23, menit 00-59, jam buka dan tutup tidak boleh sama).

## Untuk sisi pesanan penjual

Kueri pesanan penjual harus memakai `where('kantinId', isEqualTo: kantinId)`
(jangan mengambil semua pesanan lalu menyaring di aplikasi), karena aturan
membaca pesanan dicek per kantin.

## Saldo KantinPay (simulasi)

- Top up lewat `WalletService.topUp` (Rp 10.000 sampai Rp 500.000 sekali top up,
  dicek di aplikasi). Tidak ada penyedia pembayaran sungguhan; `firestore.rules`
  hanya membatasi kenaikan saldo paling banyak Rp 500.000 per tulis.
- Membayar dengan KantinPay (`OrderService.createOrder`, metode `kantinpay`)
  mengurangi saldo dan membuat pesanan dalam satu transaksi.
- Pesanan KantinPay yang dibatalkan (oleh mahasiswa atau penolakan penjual)
  dikembalikan saldonya sekali, ditandai `dikembalikan: true`. Pengembalian
  dijalankan aplikasi mahasiswa saat dibuka (`OrderService.pantauRefund`),
  karena penjual tidak boleh mengubah saldo pengguna.

## Ulasan (`ReviewService`)

| Method | Fungsi |
|---|---|
| `kirimUlasan(order, rating, komentar)` | Mahasiswa mengulas pesanan `selesai` miliknya, sekali saja |
| `streamUlasanPesanan(orderId)` | Ulasan satu pesanan (null jika belum diulas) |
| `streamUlasanKantin(kantinId)` | Semua ulasan satu kantin, terbaru di atas |
| `ReviewService.pesanKesalahan(...)` / `rataRata(...)` | Validasi form dan rata-rata rating |
