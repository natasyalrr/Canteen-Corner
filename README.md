# 🍽️ CanteenCorner — Kantin Kampus Digital

**CanteenCorner** adalah aplikasi mobile Android berbasis **Flutter dan Dart** untuk memesan makanan dan minuman di kantin kampus tanpa antre. Mahasiswa dapat melihat menu dan harga, memesan sebelum tiba di kantin, membayar dengan beberapa metode (termasuk saldo **KantinPay**), lalu memantau status pesanan secara real-time. Penjual mengelola menu, menerima pesanan, dan melihat laporan penjualan dari aplikasi yang sama. Data disimpan di **Firebase Cloud Firestore**.

## 📌 Latar Belakang

Pemesanan di kantin kampus masih banyak dilakukan manual, sehingga muncul antrean panjang saat jam istirahat, menu dan harga kurang transparan, pesanan sering salah, dan penjual kesulitan mengelola pesanan yang masuk bersamaan. CanteenCorner dibuat sebagai solusi digital untuk masalah tersebut.

## ✨ Fitur

**Tampilan:** palet biru-oranye dengan header bergradasi dan ornamen lingkaran di semua halaman, kartu berbayang, placeholder menu per kategori, serta animasi ringan (kartu muncul berurutan, tekan-skala, saldo berhitung, ikon pembayaran meletup, layar pemuatan berlogo).

**Mahasiswa**
- Login dan registrasi (Firebase Authentication) dengan peran mahasiswa atau penjual.
- Katalog kantin dan menu: foto, harga, kategori, ketersediaan, pencarian, dan filter.
- Keranjang dengan catatan per item, pilihan makan di tempat atau dibawa pulang, dan jam ambil.
- Pembayaran: **KantinPay**, QRIS, e-wallet, transfer bank, dan tunai (batas waktu 15 menit). Pembayaran bersifat simulasi.
- QRIS menampilkan kode QR contoh, sedangkan e-wallet dan transfer bank menampilkan nomor rekening contoh (palsu, bisa disalin). Selain Tunai dan KantinPay, mahasiswa wajib mengunggah **bukti pembayaran** (JPG/PNG) dari galeri; penjual melihatnya lewat tombol *Lihat Bukti Pembayaran* di Pesanan Masuk.
- Penjual mengunggah **foto menu** langsung dari galeri HP (Kelola Menu, Tambah/Ubah, *Pilih dari Galeri*). Foto otomatis dikecilkan lalu disimpan di Firestore, jadi tidak perlu Firebase Storage dan tetap tampil di APK.
- **KantinPay:** saldo tampil di Profil dan Beranda, **Top Up** (Rp 10.000 sampai Rp 500.000, simulasi), pembayaran dengan saldo, peringatan saat saldo kurang, dan pengembalian saldo otomatis untuk pesanan yang dibatalkan.
- Status pesanan real-time (Menunggu Bayar, Dibayar, Diproses, Siap Diambil, Selesai, atau Dibatalkan/Kedaluwarsa) dan riwayat pesanan.
- E-Receipt (struk) dan ulasan pesanan.

**Penjual**
- Pesanan masuk per kantin dengan empat tab (Perlu Diproses, Sedang Dimasak, Siap Diambil, Selesai), konfirmasi pembayaran tunai, dan penolakan pesanan.
- Kelola menu: tambah, ubah, hapus, ketersediaan, dan stok. Stok berkurang otomatis saat pesanan mulai diproses.
- Laporan penjualan.

## 🛠️ Teknologi

| Teknologi | Kegunaan |
|---|---|
| Flutter dan Dart | Aplikasi mobile (target Android) |
| Firebase Authentication | Login dan registrasi |
| Cloud Firestore | Database real-time, dilindungi `firestore.rules` |
| `pdf` dan `printing` | Pembuatan dan pencetakan E-Receipt |

## 🗄️ Database Firestore

| Koleksi | Isi utama |
|---|---|
| `users` | uid, nama, email, role, nim, saldo |
| `kantins` | nama, lokasi, jamBuka, ownerUid |
| `menus` | kantinId, nama, harga, kategori, stok, fotoUrl, tersedia |
| `orders` | userId, kantinId, items[], total, metodeBayar, statusBayar, statusOrder, kodePesanan, expiresAt, dikembalikan |
| `reviews` | orderId, rating, komentar |

Skema lengkap, hak akses per peran, dan daftar method service ada di [`docs/FIRESTORE.md`](docs/FIRESTORE.md). Aturan keamanan ada di [`firestore.rules`](firestore.rules).

## ▶️ Cara Menjalankan

Prasyarat: Flutter SDK, Android Studio (SDK Android), dan HP Android dengan USB debugging atau emulator.

```bash
git clone https://github.com/natasyalrr/Canteen-Corner.git
cd Canteen-Corner
flutter pub get
flutter devices          # pastikan perangkat terdeteksi
flutter run -d <id-perangkat>
```

Untuk mencoba di Chrome (tanpa perangkat Android): `flutter run -d chrome --release`.

Untuk mencoba sisi penjual, daftar akun dengan peran **Pemilik Stan**. Layar penjual baru terisi kalau kantin punya `ownerUid` yang sama dengan UID akun itu (lihat bagian Data Awal).

## 🔑 Akun Uji

| Peran | Email | Password | Keterangan |
|---|---|---|---|
| Mahasiswa | amora@gmail.com | 12345678 | Bisa top up saldo dan memesan |
| Penjual | wocha.janji@gmail.com | 12345678 | Mengelola Kantin Fakultas A |

Akun ini hanya untuk pengujian. Registrasi akun baru juga tersedia di aplikasi.

## 📲 Unduh Aplikasi dan Video Demo

- **APK Android (v1.0.0):** [Unduh app-release.apk di GitHub Releases](https://github.com/natasyalrr/Canteen-Corner/releases/tag/v1.0.0)
- **Video demonstrasi:** (https://drive.google.com/file/d/1ZiA-_AUiauVrN8eQwrwShMDCUsvjeLUc/view?usp=sharing)

Cara memasang APK: unduh `app-release.apk` dari halaman rilis, buka di HP Android, lalu izinkan instal dari sumber tidak dikenal.

## 🔥 Konfigurasi Firebase

- Project Firebase dipakai bersama satu kelompok. Konfigurasi klien ada di `lib/firebase_options.dart` dan `android/app/google-services.json`.
- Authentication: aktifkan penyedia **Email/Password**.
- Firestore: terapkan aturan dari `firestore.rules` (Firebase Console > Firestore > Rules, atau `firebase deploy --only firestore:rules`).
- **Kunci service account (`serviceAccountKey.json`) bersifat rahasia.** Dipakai hanya untuk skrip data awal, diabaikan oleh `tool/.gitignore`, dan tidak boleh di-commit.

### Data awal

Koleksi `kantins` dan `menus` diisi lewat skrip di folder [`tool/`](tool/README.md). Langkah lengkapnya ada di `tool/README.md`.

## 🖼️ Foto Menu dan Bukti Pembayaran

| Fitur | Cara kerja |
| --- | --- |
| Foto menu | Penjual membuka Kelola Menu, Ubah, lalu *Pilih dari Galeri* (atau tempel tautan http(s)/`assets/...`). Format JPG/PNG, dikecilkan maksimal 800 px, disimpan sebagai teks base64 di field `fotoUrl`. |
| Bukti pembayaran | Dipilih mahasiswa di layar Metode Pembayaran (QRIS, E-Wallet, Transfer Bank). Disimpan di field `buktiBayar` pada dokumen `orders`, beserta tujuan bayar di `rincianBayar`. |
| Paket | Memakai paket `image_picker`; jalankan `flutter pub get` setelah menarik perubahan ini. |

Nomor rekening, e-wallet, dan kode QR hanya contoh untuk simulasi.

## 🧪 Pengujian

```bash
flutter analyze
flutter test
```

Hasil pada versi final: `flutter analyze` tanpa masalah dan `flutter test` lulus semua (133 tes).

Cakupan tes otomatis: format rupiah dan tanggal, validasi dan model menu, keranjang, alur status pesanan, saldo dan Top Up KantinPay, laporan penjualan, ulasan dan bintang, struk teks dan PDF, E-Receipt, jam buka kantin, serta komponen UI bersama.

Pengujian manual (dilakukan di perangkat Android):

| Skenario | Hasil yang diharapkan |
|---|---|
| Top Up Rp 20.000 | Saldo bertambah di layar dan di Firestore |
| Top Up di luar batas (Rp 5.000 atau Rp 600.000) | Ditolak dengan pesan batas minimum atau maksimum |
| Bayar dengan KantinPay, saldo cukup | Pesanan dibuat dan saldo berkurang sebesar total |
| Bayar dengan KantinPay, saldo kurang | Peringatan tampil, tombol bayar nonaktif, ada jalan ke Top Up |
| Batalkan pesanan KantinPay, buka Beranda lagi | Saldo kembali satu kali |
| Pesanan tunai tidak dibayar 15 menit | Status berubah menjadi Kedaluwarsa |
| Penjual mengubah status pesanan | Perubahan langsung terlihat di akun mahasiswa |
| Penjual menekan Mulai Proses | Stok menu berkurang sesuai jumlah pesanan; tombol nonaktif selama proses |
| Penjual menolak pesanan KantinPay | Saldo mahasiswa kembali satu kali dan pesanan ditandai `dikembalikan` |
| Beri ulasan pada pesanan selesai | Ulasan tersimpan di koleksi `reviews`, satu ulasan per pesanan |
| Mahasiswa mengubah saldo atau stok menu langsung lewat API | Ditolak Security Rules (403 Forbidden) |

## 📸 Screenshot

Semua gambar disimpan di `docs/screenshots/`.

### Mahasiswa

| Layar | Screenshot |
|---|---|
| Login | ![Login](docs/screenshots/01-login.png) |
| Register | ![Register](docs/screenshots/02-register.png) |
| Beranda | ![Beranda](docs/screenshots/03-beranda.png) |
| Daftar Menu | ![Daftar Menu](docs/screenshots/04-daftar-menu.png) |
| Detail Menu | ![Detail Menu](docs/screenshots/05-detail-menu.png) |
| Keranjang | ![Keranjang](docs/screenshots/06-keranjang.png) |
| Checkout dan Jadwal Ambil | ![Checkout dan Jadwal Ambil](docs/screenshots/07-checkout.png) |
| Pilih Metode Pembayaran | ![Pilih Metode Pembayaran](docs/screenshots/08-pilih-pembayaran.png) |
| Pembayaran Berhasil | ![Pembayaran Berhasil](docs/screenshots/09-pembayaran-berhasil.png) |
| Status Pesanan | ![Status Pesanan](docs/screenshots/10-status-pesanan.png) |
| Riwayat Pesanan | ![Riwayat Pesanan](docs/screenshots/11-riwayat.png) |
| Profil | ![Profil](docs/screenshots/12-profil.png) |
| Profil dengan Kartu Saldo KantinPay | ![Profil dengan Kartu Saldo KantinPay](docs/screenshots/13-profil-saldo.png) |
| Top Up KantinPay | ![Top Up KantinPay](docs/screenshots/14-top-up.png) |
| Pembayaran Berhasil dengan KantinPay | ![Pembayaran Berhasil dengan KantinPay](docs/screenshots/15-pembayaran-kantinpay.png) |
| E-Receipt (salin dan unduh PDF) | ![E-Receipt (salin dan unduh PDF)](docs/screenshots/16-e-receipt.png) |
| Ulasan Pesanan | ![Ulasan Pesanan](docs/screenshots/17-ulasan-form.png) |
| Ulasan Terkirim | ![Ulasan Terkirim](docs/screenshots/18-ulasan-terkirim.png) |
| Pesanan Kedaluwarsa (tunai lewat 15 menit) | ![Pesanan Kedaluwarsa](docs/screenshots/30-pesanan-kedaluwarsa.png) |
| KantinPay: saldo tidak cukup | ![Saldo tidak cukup](docs/screenshots/31-saldo-tidak-cukup.png) |

### Penjual

| Layar | Screenshot |
|---|---|
| Pesanan Masuk (perlu diproses) | ![Pesanan Masuk (perlu diproses)](docs/screenshots/20-penjual-pesanan-masuk.png) |
| Pesanan Sedang Dimasak | ![Pesanan Sedang Dimasak](docs/screenshots/21-penjual-sedang-dimasak.png) |
| Pesanan Siap Diambil | ![Pesanan Siap Diambil](docs/screenshots/22-penjual-siap-diambil.png) |
| Pesanan Selesai | ![Pesanan Selesai](docs/screenshots/23-penjual-selesai.png) |
| Tolak Pesanan | ![Tolak Pesanan](docs/screenshots/19-penjual-tolak-pesanan.png) |
| Kelola Daftar Menu | ![Kelola Daftar Menu](docs/screenshots/24-penjual-kelola-menu.png) |
| Edit Menu | ![Edit Menu](docs/screenshots/25-penjual-edit-menu.png) |
| Tambah Menu | ![Tambah Menu](docs/screenshots/26-penjual-tambah-menu.png) |
| Laporan Penjualan | ![Laporan Penjualan](docs/screenshots/27-penjual-laporan.png) |
| Laporan: Ulasan Pelanggan | ![Laporan: Ulasan Pelanggan](docs/screenshots/28-penjual-laporan-ulasan.png) |
| Profil Penjual | ![Profil Penjual](docs/screenshots/29-penjual-profil.png) |

## 👥 Pembagian Tugas

| Nama | Peran | Kontribusi |
|---|---|---|
| Khoirul Lathifah Oktaviani | Frontend 1 | UI/UX dan tema, Login, Register, Beranda, Profil, navigasi dan routing berdasarkan peran, saldo KantinPay di Profil, layar Top Up, pilihan KantinPay di Pembayaran, README |
| Zukhrufa Na'ilah Rohmah | Frontend 2 | Katalog menu, detail menu, keranjang, checkout, riwayat pesanan, Kelola Menu penjual, E-Receipt dan ulasan, pengujian akhir dan video demo |
| Natasya Luthfia Ramadhani | Backend 1 | Konfigurasi Firebase, Authentication, struktur Firestore, CRUD menu, saldo, layanan ulasan, aturan Firestore, uji Security Rules, rilis APK |
| Anisa Ramadhani | Backend 2 | Pesanan dan status pesanan, pembayaran KantinPay dan pengembalian saldo, pesanan masuk penjual, laporan penjualan, perbaikan bug status pesanan dan pengurangan stok |

Riwayat kontribusi per orang ada di tab **Commits** dan **Insights > Contributors** pada repository GitHub.

## 📚 Dokumen Terkait

- [`docs/FIRESTORE.md`](docs/FIRESTORE.md): skema, hak akses, dan kontrak service.
- [`tool/README.md`](tool/README.md): mengisi data awal Firestore.

---

*Proyek kelompok mata kuliah Pemrograman Perangkat Bergerak, Universitas Sebelas Maret.*
