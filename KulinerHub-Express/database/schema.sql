CREATE DATABASE IF NOT EXISTS KulinerFood_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE KulinerFood_db;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin', 'penjual', 'pembeli') NOT NULL DEFAULT 'pembeli',
  alamat VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stores (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  nama_toko VARCHAR(100) NOT NULL,
  deskripsi TEXT,
  alamat TEXT NOT NULL,
  foto_toko VARCHAR(255),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_stores_user
    FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama_kategori VARCHAR(100) NOT NULL UNIQUE,
  deskripsi TEXT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  store_id INT NOT NULL,
  category_id INT NOT NULL,
  nama_produk VARCHAR(150) NOT NULL,
  deskripsi TEXT,
  harga DECIMAL(12,2) NOT NULL,
  stok INT NOT NULL DEFAULT 0,
  foto_produk VARCHAR(255),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_products_store_id (store_id),
  KEY idx_products_category_id (category_id),
  CONSTRAINT fk_products_store
    FOREIGN KEY (store_id) REFERENCES stores(id),
  CONSTRAINT fk_products_category
    FOREIGN KEY (category_id) REFERENCES categories(id),
  CONSTRAINT chk_products_harga CHECK (harga >= 0),
  CONSTRAINT chk_products_stok CHECK (stok >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  tanggal_pesanan TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  total_harga DECIMAL(12,2) NOT NULL DEFAULT 0,
  status ENUM(
    'menunggu',
    'diproses',
    'dikirim',
    'selesai',
    'dibatalkan'
  ) NOT NULL DEFAULT 'menunggu',
  KEY idx_orders_user_id (user_id),
  CONSTRAINT fk_orders_user
    FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT chk_orders_total_harga CHECK (total_harga >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_details (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  jumlah INT NOT NULL,
  harga DECIMAL(12,2) NOT NULL,
  subtotal DECIMAL(12,2) NOT NULL,
  KEY idx_order_details_order_id (order_id),
  KEY idx_order_details_product_id (product_id),
  CONSTRAINT fk_details_order
    FOREIGN KEY (order_id) REFERENCES orders(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_details_product
    FOREIGN KEY (product_id) REFERENCES products(id),
  CONSTRAINT chk_details_jumlah CHECK (jumlah > 0),
  CONSTRAINT chk_details_harga CHECK (harga >= 0),
  CONSTRAINT chk_details_subtotal CHECK (subtotal >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE,
  metode_pembayaran ENUM('cash', 'transfer', 'qris') NOT NULL,
  jumlah_bayar DECIMAL(12,2) NOT NULL,
  status_pembayaran ENUM(
    'belum_bayar',
    'menunggu_konfirmasi',
    'berhasil',
    'gagal'
  ) NOT NULL DEFAULT 'belum_bayar',
  tanggal_pembayaran TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_payments_order
    FOREIGN KEY (order_id) REFERENCES orders(id),
  CONSTRAINT chk_payments_jumlah_bayar CHECK (jumlah_bayar >= 0)
) ENGINE=InnoDB;

INSERT IGNORE INTO categories (nama_kategori, deskripsi)
VALUES
  ('Dessert', 'Berbagai macam makanan penutup'),
  ('Makanan', 'Berbagai macam makanan berat'),
  ('Minuman', 'Berbagai macam minuman'),
  ('Snack', 'Berbagai macam makanan ringan');
