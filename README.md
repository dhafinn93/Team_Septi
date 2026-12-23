# JAHITKO

> **Nama Kelompok:** 
Team Septi
1. Denovan Septian Jovana (2305101047)
2. Regan Altah Putra A(2305101044)
3. Giandra Dhafin Apriyani (2305101052)
4. Joand Aldo R (2305101058)
5. Aldi Zacky Fernanda (2305101061)

Jahitko adalah aplikasi pemesanan jahit pakaian custom berbasis Flutter. Pelanggan dapat melihat katalog batik dan kebaya, mengirim detail pesanan kepada penjahit, serta memantau progres pengerjaan.

## Kebutuhan

### Perangkat lunak

- Flutter SDK dan Dart SDK yang sesuai dengan batas versi pada `pubspec.yaml`.
- Android Studio atau Visual Studio Code, termasuk Android SDK jika ingin menjalankan aplikasi di Android.
- Backend REST API Laravel yang dapat diakses oleh aplikasi. Backend **tidak disertakan** dalam repository ini.
- Koneksi internet untuk mengakses API dan memuat peta OpenStreetMap.

### Fitur backend/API

Aplikasi mengharapkan backend menyediakan endpoint berikut:

| Endpoint | Kegunaan |
| --- | --- |
| `POST /api/register`, `POST /api/login`, `POST /api/logout`, `GET /api/me` | Registrasi, autentikasi, dan pemeriksaan sesi pengguna |
| `GET /api/catalogs`, `GET /api/catalogs/popular`, `GET /api/catalogs/base-prices` | Katalog, model populer, dan harga dasar kategori |
| `GET /api/speed-options`, `GET /api/addon-options` | Pilihan kecepatan pengerjaan dan layanan tambahan |
| `POST /api/orders`, `GET /api/orders` | Membuat dan mengambil pesanan pengguna |

Endpoint yang memerlukan autentikasi harus mendukung token Bearer. Respons API perlu mengikuti struktur data yang dibaca aplikasi.

## Yang Dikembangkan

- **Akun pelanggan:** pendaftaran, login, penyimpanan token sesi, dan login otomatis.
- **Beranda:** sapaan pengguna, ringkasan pesanan aktif, serta akses cepat ke pemesanan dan katalog.
- **Katalog pakaian:** melihat dan memfilter model batik/kebaya serta memilih model populer.
- **Pesanan jahit:** membuat pesanan dari katalog atau menentukan model custom; memilih ukuran, opsi kain, warna, motif, kecepatan pengerjaan, dan tambahan; mengisi tanggal kebutuhan serta catatan.
- **Gambar referensi:** memilih gambar dari galeri (maksimal 5 MB) untuk dikirim bersama pesanan.
- **Ringkasan biaya:** menampilkan perkiraan berdasarkan harga dasar, pilihan kecepatan, dan layanan tambahan.
- **Pelacakan pesanan:** melihat tahapan pengerjaan dan menghubungi penjahit melalui WhatsApp.
- **Lokasi workshop:** menampilkan lokasi pada peta OpenStreetMap.
- **Dashboard penjahit:** halaman rancangan/prototipe tersedia di source code, tetapi belum menjadi bagian dari navigasi utama aplikasi pelanggan.

## Persiapan dan Menjalankan Aplikasi

1. Pastikan Flutter sudah terpasang, lalu periksa instalasi dan perangkat target:

	```bash
	flutter doctor
	flutter devices
	```

2. Ambil dependency proyek:

	```bash
	flutter pub get
	```

3. Jalankan backend Laravel dan pastikan endpoint API dapat diakses. URL API saat ini diatur di `lib/core/services/api_service.dart` sebagai `http://localhost:8000/api`. Sesuaikan `baseUrl` dengan alamat backend Anda:

	- Windows/Desktop: gunakan `http://localhost:8000/api` jika backend berjalan di komputer yang sama.
	- Android Emulator: gunakan `http://10.0.2.2:8000/api` untuk mengakses server di komputer host.
	- Perangkat fisik: gunakan alamat IP lokal komputer server, misalnya `http://192.168.1.10:8000/api`, dan pastikan keduanya berada di jaringan yang sama.

4. Pilih emulator/perangkat, kemudian jalankan:

	```bash
	flutter run
	```

## Cara Menggunakan Aplikasi

1. Buka aplikasi. Jika belum memiliki akun, pilih **Daftar sekarang**, masukkan nama, email, dan password (minimal 8 karakter), lalu daftar. Jika sudah punya akun, masuk menggunakan email dan password.
2. Di **Beranda**, pilih **Katalog Model** untuk menelusuri pakaian atau **Pesan Jahit Baru** untuk memulai pesanan custom.
3. Pada katalog, pilih kategori yang diinginkan lalu tekan model untuk membuka formulir pesanan.
4. Lengkapi formulir: ukuran, pilihan kain, detail kain, opsi pengerjaan dan tambahan, warna, motif, tanggal dibutuhkan, serta catatan. Tambahkan gambar referensi bila diperlukan.
5. Periksa perkiraan biaya dan kirim pesanan. Pastikan koneksi ke backend tersedia.
6. Buka tab **Status** untuk melihat perkembangan pesanan. Informasi dapat diperbarui dari server; saat halaman status terbuka aplikasi memeriksa pesanan secara berkala.
7. Buka tab **Lokasi** untuk melihat lokasi workshop. Ketuk peta untuk membukanya lebih lanjut.

## Pengujian

Jalankan pengujian widget yang tersedia dengan perintah:

```bash
flutter test
```

## Catatan Konfigurasi

- Lokasi workshop dan nama workshop dapat disesuaikan di `lib/features/location/location_page.dart`.
- Nomor WhatsApp penjahit perlu diisi pada `lib/features/order/tracking_page.dart` sebelum tombol kontak digunakan.
- Jika aplikasi dijalankan pada Android, pastikan konfigurasi jaringan dan izin aplikasi pada backend memungkinkan perangkat mengakses API. URL `localhost` dari perangkat Android menunjuk ke perangkat itu sendiri, bukan komputer pengembang.
