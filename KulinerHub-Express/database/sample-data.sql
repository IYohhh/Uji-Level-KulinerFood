-- Run after schema.sql and npm run db:setup.
-- This creates sample catalog data and one sample order; run only once.

USE KulinerFood_db;
START TRANSACTION;

SET @seller_user_id = (
  SELECT id FROM users
  WHERE email = 'rio12@gmail.com' AND role = 'penjual'
  LIMIT 1
);
SET @buyer_user_id = (
  SELECT id FROM users
  WHERE email = 'dodo@gmail.com' AND role = 'pembeli'
  LIMIT 1
);

INSERT INTO stores (user_id, nama_toko, deskripsi, alamat)
SELECT @seller_user_id, 'Toko Rio Food',
       'Menyediakan aneka makanan dan minuman', 'Depok, Jawa Barat'
WHERE @seller_user_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM stores WHERE user_id = @seller_user_id
  );

INSERT INTO products
  (store_id, category_id, nama_produk, deskripsi, harga, stok)
SELECT s.id, c.id, seed.nama_produk, 'Menu contoh KulinerFood',
       seed.harga, seed.stok
FROM (
  SELECT 'Dessert' AS kategori, 'Es Krim' AS nama_produk, 5000 AS harga, 15 AS stok
  UNION ALL SELECT 'Dessert', 'Kue', 3000, 10
  UNION ALL SELECT 'Dessert', 'Buah-buahan', 5000, 15
  UNION ALL SELECT 'Minuman', 'Es Teh', 7000, 20
  UNION ALL SELECT 'Minuman', 'Teh Manis', 4000, 10
  UNION ALL SELECT 'Minuman', 'Teh Tawar', 4000, 10
  UNION ALL SELECT 'Minuman', 'Es Jeruk Peras', 7000, 15
  UNION ALL SELECT 'Minuman', 'Teh Hangat', 3000, 10
  UNION ALL SELECT 'Makanan', 'Nasi Goreng', 12000, 20
  UNION ALL SELECT 'Makanan', 'Mi Goreng', 8000, 20
  UNION ALL SELECT 'Makanan', 'Soto', 10000, 15
  UNION ALL SELECT 'Makanan', 'Ayam Goreng', 8000, 15
  UNION ALL SELECT 'Makanan', 'Ayam Bakar', 15000, 18
  UNION ALL SELECT 'Snack', 'Chuba', 2500, 20
  UNION ALL SELECT 'Snack', 'Taro', 2000, 20
  UNION ALL SELECT 'Snack', 'Sari Gandum', 5000, 20
  UNION ALL SELECT 'Snack', 'Beng Beng', 2000, 20
) AS seed
JOIN stores s ON s.user_id = @seller_user_id
JOIN categories c ON c.nama_kategori = seed.kategori
WHERE NOT EXISTS (
  SELECT 1
  FROM products existing
  WHERE existing.store_id = s.id
    AND existing.nama_produk = seed.nama_produk
);

SET @sample_product_id = (
  SELECT id FROM products
  WHERE store_id = (
    SELECT id FROM stores WHERE user_id = @seller_user_id LIMIT 1
  )
    AND nama_produk = 'Es Teh'
  LIMIT 1
);
SET @sample_product_price = (
  SELECT harga FROM products WHERE id = @sample_product_id
);

SET @sample_order_id = NULL;
INSERT INTO orders (user_id, total_harga, status)
SELECT @buyer_user_id, @sample_product_price, 'menunggu'
WHERE @buyer_user_id IS NOT NULL
  AND @sample_product_id IS NOT NULL
  AND @sample_product_price IS NOT NULL
  AND EXISTS (
    SELECT 1 FROM products
    WHERE id = @sample_product_id AND stok > 0
  );
SET @sample_order_id = IF(ROW_COUNT() = 1, LAST_INSERT_ID(), NULL);

INSERT INTO order_details
  (order_id, product_id, jumlah, harga, subtotal)
SELECT @sample_order_id, @sample_product_id, 1,
       @sample_product_price, @sample_product_price
WHERE @sample_order_id IS NOT NULL
  AND EXISTS (SELECT 1 FROM orders WHERE id = @sample_order_id)
  AND EXISTS (SELECT 1 FROM products WHERE id = @sample_product_id);
SET @sample_detail_created = ROW_COUNT() = 1;

INSERT INTO payments
  (order_id, metode_pembayaran, jumlah_bayar, status_pembayaran)
SELECT @sample_order_id, 'cash', @sample_product_price, 'belum_bayar'
WHERE @sample_detail_created
  AND EXISTS (SELECT 1 FROM orders WHERE id = @sample_order_id);
SET @sample_payment_created = ROW_COUNT() = 1;

UPDATE products p
JOIN order_details d ON d.product_id = p.id
JOIN payments payment ON payment.order_id = d.order_id
SET p.stok = p.stok - d.jumlah
WHERE d.order_id = @sample_order_id
  AND @sample_detail_created
  AND @sample_payment_created
  AND p.stok >= d.jumlah;

COMMIT;

SELECT CASE
  WHEN @sample_order_id IS NULL
    THEN 'Pesanan contoh tidak dibuat. Jalankan npm run db:setup dan pastikan Es Teh tersedia.'
  WHEN NOT @sample_detail_created OR NOT @sample_payment_created
    THEN 'Pesanan contoh belum lengkap; stok tidak dipotong.'
  ELSE 'Pesanan contoh berhasil dibuat.'
END AS hasil;

SELECT
  o.id AS order_id,
  buyer.nama AS nama_pembeli,
  product.nama_produk,
  detail.jumlah,
  o.total_harga,
  o.status,
  payment.metode_pembayaran,
  payment.status_pembayaran,
  product.stok AS sisa_stok
FROM orders o
JOIN users buyer ON buyer.id = o.user_id
JOIN order_details detail ON detail.order_id = o.id
JOIN products product ON product.id = detail.product_id
JOIN payments payment ON payment.order_id = o.id
WHERE o.id = @sample_order_id;
