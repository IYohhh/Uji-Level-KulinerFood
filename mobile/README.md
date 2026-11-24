# KulinerHub Flutter

Aplikasi Flutter untuk login/registrasi, melihat menu dan kategori dari backend,
serta mengelola menu penjual termasuk upload foto. Backend Express berada di
folder `../KulinerHub-Express`.

## Menjalankan backend

1. Ikuti petunjuk konfigurasi MySQL pada `../KulinerHub-Express/README.md`.
2. Pastikan backend berjalan dari folder tersebut.
3. API default di project ini tersedia di `http://localhost:3001/api`.

## Menjalankan aplikasi

```powershell
flutter pub get
flutter run
```

Default alamat API:

- Emulator Android: `http://10.0.2.2:3001/api`
- Web: `http://localhost:3001/api`
- HP Android fisik: atur alamat di tab **Profil** ke IP lokal komputer,
  misalnya `http://192.168.1.10:3001/api`. Pastikan ponsel dan komputer ada di
  jaringan yang sama dan firewall mengizinkan koneksi ke port backend.

Alamat API juga dapat ditentukan saat menjalankan aplikasi:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3001/api
```

## Fitur

- Login dan registrasi melalui `/api/auth`.
- Daftar menu dan kategori dari `/api/products` dan `/api/categories`.
- Pembeli dan penjual dapat membuka detail menu toko, memilih jumlah, dan
  mengonfirmasi pesanan. Pesanan mengurangi stok produk dan tersimpan melalui
  endpoint `/api/orders`. Penjual dapat menerima pesanan berstatus `menunggu`
  dari tab **Pesanan**; statusnya berubah menjadi `diproses`. Daftar pesanan
  menampilkan nama menu dan jumlah tiap menu.
- Penjual dapat membuat, mengubah, dan menghapus menu melalui API.
- Foto menu dikirim sebagai multipart `foto_produk`; API menerima JPG, PNG,
  atau WEBP sampai 2 MB.
- Pengelolaan menu memerlukan akun dengan role `penjual` serta toko yang sudah
  dibuat. Kategori perlu tersedia lebih dulu di database/API.
- Daftar pesanan menggunakan endpoint pesanan sesuai role akun.

Registrasi publik backend hanya menyediakan role `penjual` dan `pembeli`.
Client tidak memberikan cara mendaftar sebagai admin; endpoint kategori admin
tetap mengikuti otorisasi backend.

Untuk produksi, gunakan HTTPS dan sesuaikan konfigurasi jaringan/CORS backend.
