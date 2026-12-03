# KulinerHub Backend

REST API KulinerHub menggunakan Node.js, Express, dan MySQL. Flutter client
berada di folder [`../mobile`](../mobile/README.md).

## Menjalankan API

1. Jalankan `npm install`.
2. Salin `.env.example` menjadi `.env`, lalu isi kredensial database dan
   `JWT_SECRET`. Pastikan `DB_NAME=KulinerFood_db`.
3. Jalankan `database/schema.sql` di MySQL Workbench untuk membuat database
   beserta tabelnya.
4. Jalankan `npm run db:setup` untuk membuat akun dan toko contoh.
5. Untuk menambahkan contoh menu, pesanan, detail, dan pembayaran, jalankan
   `database/sample-data.sql` di MySQL Workbench. File ini membuat pesanan contoh
   dan mengurangi stok Es Teh satu kali; jalankan hanya sekali.
6. Jalankan `npm run dev`.
7. Pastikan API merespons `GET http://localhost:3000/` sesuai nilai `PORT`
   pada `.env`.

API akan mencoba terhubung ke MySQL saat mulai berjalan. Endpoint health tersedia
di `GET http://localhost:3000/api/health`.

## Endpoint utama

- `POST /api/auth/register` dan `POST /api/auth/login`
- `GET /api/categories`; perubahan kategori memerlukan role `admin`
- `GET /api/products` dan `GET /api/products/:id`
- `POST /api/products`, `PUT /api/products/:id`, `DELETE /api/products/:id`
  memerlukan role `penjual` dan header `Authorization` dengan JWT
- `GET /api/stores/my-store` dan `POST /api/stores` memerlukan role `penjual`
- Endpoint profil pengguna dan pesanan tersedia di `/api/users` dan `/api/orders`

Upload menu menggunakan field multipart `foto_produk`; format yang diterima
adalah JPG, PNG, atau WEBP dengan ukuran maksimal 2 MB. Saat berjalan lokal,
gambar tersimpan di `uploads/products` dan tersedia melalui `/uploads`. Di
Vercel, hubungkan Blob Store ke project dan pastikan environment variable
`BLOB_READ_WRITE_TOKEN` tersedia agar gambar tersimpan permanen dan dapat
ditampilkan menggunakan URL Blob.

Registrasi publik hanya dapat membuat akun `penjual` atau `pembeli`. Akun admin
harus disiapkan oleh pengelola database; client tidak menaikkan role pengguna.

## Struktur

- `src/config`: konfigurasi database.
- `src/controllers`: logika aplikasi.
- `src/middleware`: autentikasi, role, dan upload.
- `src/routes`: endpoint API.
- `src/utils`: helper response JSON.
- `uploads`: file gambar yang diunggah.
