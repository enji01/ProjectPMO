-- Database: `db_laksana_coffee`
-- Proyek: Laksana Coffee Mobile App (Flutter + CodeIgniter 4 + MySQL)
-- Kelompok 1: Enzi Naufal Faiz (Job 1), Eqy Priska Rahmadhani (Job 2), Aditya Tri Prasetyo (Job 3)

CREATE DATABASE IF NOT EXISTS db_laksana_coffee
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_laksana_coffee;

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+07:00";

-- --------------------------------------------------------
-- 1. Tabel `member` (Perluasan dari toko_api.member)
-- --------------------------------------------------------
DROP TABLE IF EXISTS pesanan_item;
DROP TABLE IF EXISTS pesanan;
DROP TABLE IF EXISTS ewallet_saldo;
DROP TABLE IF EXISTS favorit;
DROP TABLE IF EXISTS member_token;
DROP TABLE IF EXISTS promo;
DROP TABLE IF EXISTS produk;
DROP TABLE IF EXISTS member;

CREATE TABLE member (
  id INT NOT NULL AUTO_INCREMENT,
  nama VARCHAR(100) NOT NULL,
  username VARCHAR(60) NULL,
  bio VARCHAR(200) NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  no_hp VARCHAR(20) NOT NULL,
  jenis_kelamin VARCHAR(20) NULL,
  tanggal_lahir DATE NULL,
  password VARCHAR(255) NOT NULL,
  role ENUM('pelanggan', 'barista', 'owner') NOT NULL DEFAULT 'pelanggan',
  notif_pesanan TINYINT(1) NOT NULL DEFAULT 1,
  notif_promo TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- 2. Tabel `member_token`
-- --------------------------------------------------------
CREATE TABLE member_token (
  id INT NOT NULL AUTO_INCREMENT,
  member_id INT NOT NULL,
  auth_key VARCHAR(255) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY fk_member_token_member (member_id),
  CONSTRAINT fk_member_token_member
    FOREIGN KEY (member_id) REFERENCES member(id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- 3. Tabel `produk` (Perluasan dari toko_api.produk)
-- --------------------------------------------------------
CREATE TABLE produk (
  id INT NOT NULL AUTO_INCREMENT,
  kode_produk VARCHAR(30) NOT NULL UNIQUE,
  nama_produk VARCHAR(120) NOT NULL,
  kategori ENUM('Coffee', 'Non Coffee', 'Snack') NOT NULL DEFAULT 'Coffee',
  deskripsi VARCHAR(255) NOT NULL,
  harga INT NOT NULL,
  rating DECIMAL(2,1) NOT NULL DEFAULT 4.8,
  gambar VARCHAR(150) NOT NULL,
  is_new TINYINT(1) NOT NULL DEFAULT 0,
  is_promo TINYINT(1) NOT NULL DEFAULT 0,
  is_tersedia TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- 4. Tabel `favorit` (Resep Kustomisasi Tersimpan)
-- --------------------------------------------------------
CREATE TABLE favorit (
  id INT NOT NULL AUTO_INCREMENT,
  member_id INT NOT NULL,
  produk_id INT NOT NULL,
  sugar_level ENUM('Normal', 'Less', 'No Sugar') NOT NULL DEFAULT 'Normal',
  ice_level ENUM('Normal Ice', 'Less Ice', 'No Ice') NOT NULL DEFAULT 'Normal Ice',
  size ENUM('Regular', 'Large') NOT NULL DEFAULT 'Regular',
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_favorit_member FOREIGN KEY (member_id) REFERENCES member(id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_favorit_produk FOREIGN KEY (produk_id) REFERENCES produk(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- 5. Tabel `promo` (Diskon 20% & Voucher Cashback 30%)
-- --------------------------------------------------------
CREATE TABLE promo (
  id INT NOT NULL AUTO_INCREMENT,
  kode_promo VARCHAR(30) NOT NULL UNIQUE,
  judul VARCHAR(120) NOT NULL,
  deskripsi VARCHAR(255) NOT NULL,
  tipe_promo ENUM('diskon_persen', 'cashback_persen') NOT NULL,
  nilai_persen INT NOT NULL,
  maks_potongan INT NOT NULL DEFAULT 0,
  min_belanja INT NOT NULL DEFAULT 0,
  berlaku_sampai DATE NOT NULL,
  is_aktif TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- 6. Tabel `ewallet_saldo` (5 Dompet Digital Simulasi)
-- --------------------------------------------------------
CREATE TABLE ewallet_saldo (
  id INT NOT NULL AUTO_INCREMENT,
  member_id INT NOT NULL,
  kode_wallet ENUM('OVO', 'GoPay', 'ShopeePay', 'DANA', 'Jenius Pay') NOT NULL,
  nama_wallet VARCHAR(60) NOT NULL,
  saldo INT NOT NULL DEFAULT 0,
  warna_hex VARCHAR(10) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_member_wallet (member_id, kode_wallet),
  CONSTRAINT fk_wallet_member FOREIGN KEY (member_id) REFERENCES member(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- 7. Tabel `pesanan`
-- --------------------------------------------------------
CREATE TABLE pesanan (
  id INT NOT NULL AUTO_INCREMENT,
  kode_order VARCHAR(20) NOT NULL UNIQUE,
  member_id INT NOT NULL,
  cara_menikmati ENUM('Pickup', 'Dine-in') NOT NULL DEFAULT 'Pickup',
  nomor_meja VARCHAR(10) NULL,
  promo_id INT NULL,
  kode_promo_dipakai VARCHAR(30) NULL,
  metode_pembayaran VARCHAR(40) NOT NULL,
  id_transaksi_wallet VARCHAR(40) NULL,
  subtotal INT NOT NULL,
  potongan_diskon INT NOT NULL DEFAULT 0,
  estimasi_cashback INT NOT NULL DEFAULT 0,
  total_bayar INT NOT NULL,
  status_pesanan ENUM(
    'Pesanan diterima',
    'Pesanan dikonfirmasi',
    'Sedang dibuat',
    'Siap diambil',
    'Selesai'
  ) NOT NULL DEFAULT 'Pesanan diterima',
  status_pembayaran ENUM('Menunggu', 'Lunas', 'Kedaluwarsa') NOT NULL DEFAULT 'Menunggu',
  batas_bayar_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT fk_pesanan_member FOREIGN KEY (member_id) REFERENCES member(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_pesanan_promo FOREIGN KEY (promo_id) REFERENCES promo(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- 8. Tabel `pesanan_item`
-- --------------------------------------------------------
CREATE TABLE pesanan_item (
  id INT NOT NULL AUTO_INCREMENT,
  pesanan_id INT NOT NULL,
  produk_id INT NOT NULL,
  nama_produk_snapshot VARCHAR(120) NOT NULL,
  harga_satuan INT NOT NULL,
  sugar_level ENUM('Normal', 'Less', 'No Sugar', 'None') NOT NULL DEFAULT 'Normal',
  ice_level ENUM('Normal Ice', 'Less Ice', 'No Ice', 'None') NOT NULL DEFAULT 'Normal Ice',
  size ENUM('Regular', 'Large', 'None') NOT NULL DEFAULT 'Regular',
  tambahan_harga_size INT NOT NULL DEFAULT 0,
  jumlah INT NOT NULL,
  subtotal_item INT NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_item_pesanan FOREIGN KEY (pesanan_id) REFERENCES pesanan(id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_item_produk FOREIGN KEY (produk_id) REFERENCES produk(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========================================================
-- SEEDER DATA AWAL (Semua akun demo password: "12345678")
-- ========================================================

INSERT INTO member (id, nama, username, bio, email, no_hp, password, role) VALUES
(1, 'Kelompok 1', 'kelompok1', 'Pecinta kopi Laksana Coffee', 'pelanggan@laksanacoffee.test', '0812 3456 7890', '$2y$12$NrjLaMcsKGn86hXeHomRZOIGp8Rt9KilzCmAsU/c8r4gmD.uwc.ve', 'pelanggan'),
(2, 'Barista Laksana', 'barista', 'Kasir & Barista Counter', 'barista@laksanacoffee.test', '0812 0000 0002', '$2y$12$NrjLaMcsKGn86hXeHomRZOIGp8Rt9KilzCmAsU/c8r4gmD.uwc.ve', 'barista'),
(3, 'Owner Laksana', 'owner', 'Pemilik Kedai Laksana Coffee', 'owner@laksanacoffee.test', '0812 0000 0003', '$2y$12$NrjLaMcsKGn86hXeHomRZOIGp8Rt9KilzCmAsU/c8r4gmD.uwc.ve', 'owner');

INSERT INTO produk (id, kode_produk, nama_produk, kategori, deskripsi, harga, rating, gambar, is_new, is_promo, is_tersedia) VALUES
(1, 'LC-COF-01', 'Lotus', 'Coffee', 'Biscof Jam, Coffe, Magic Milk', 25000, 4.8, 'lotus.png', 0, 0, 1),
(2, 'LC-COF-02', 'Dipsy', 'Coffee', 'Espresso, Avocado, Creamer, Magic Milk', 23000, 4.9, 'dipsy.png', 0, 0, 1),
(3, 'LC-COF-03', 'Caramel Machiato', 'Coffee', 'Espresso, Caramel, Magic Milk', 25000, 4.8, 'caramel_machiato.png', 1, 0, 1),
(4, 'LC-COF-04', 'Pistachio', 'Coffee', 'Espresso, Pistachio, Creamer, Magic Milk', 25000, 4.8, 'pistachio.png', 0, 0, 1),
(5, 'LC-COF-05', 'Rena', 'Coffee', 'Espresso, Brown Sugar, Magic Milk', 25000, 4.7, 'rena.png', 0, 0, 1),
(6, 'LC-COF-06', 'Creme Brullee', 'Coffee', 'Creme Brullee syrup, Magic Milk and Espresso', 25000, 4.8, 'creme_brullee.png', 0, 0, 1),
(7, 'LC-COF-07', 'Butterscoth Sea Salt', 'Coffee', 'A blend of butterscotch, magic milk, and espresso with a soft cream sea salt', 25000, 4.9, 'butterscoth_sea_salt.png', 1, 0, 1),
(8, 'LC-NON-01', 'Chocolate', 'Non Coffee', 'Minuman non-kopi', 25000, 4.8, 'chocolate.png', 1, 0, 1),
(9, 'LC-NON-02', 'Cookies n Cream', 'Non Coffee', 'Minuman non-kopi', 25000, 4.8, 'cookies_n_cream.png', 1, 0, 1),
(10, 'LC-SNK-01', 'Almond Croissant', 'Snack', 'Camilan', 23000, 4.8, 'almond_croissant.png', 1, 0, 1),
(11, 'LC-SNK-02', 'Choco Brownies', 'Snack', 'Camilan', 20000, 4.8, 'choco_brownies.png', 1, 0, 1),
(12, 'LC-PRM-01', 'Family Coffee', 'Coffee', 'Nikmati waktu hangat bersama kopi pilihan.', 25000, 4.9, 'family_coffee.png', 0, 1, 1);

INSERT INTO promo (id, kode_promo, judul, deskripsi, tipe_promo, nilai_persen, maks_potongan, min_belanja, berlaku_sampai, is_aktif) VALUES
(1, 'LAKSANA20', 'Promo Laksana Diskon 20%', 'Potongan langsung 20% untuk subtotal pesanan.', 'diskon_persen', 20, 0, 0, '2027-12-31', 1),
(2, 'CASHBACK30', 'Cashback 30% s/d 30RB', 'Min. pembelian Rp60.000 untuk semua menu.', 'cashback_persen', 30, 30000, 60000, '2027-12-31', 1);

INSERT INTO ewallet_saldo (member_id, kode_wallet, nama_wallet, saldo, warna_hex) VALUES
(1, 'OVO', 'OVO', 223000, '#4B2D83'),
(1, 'GoPay', 'GoPay / GoPay Later', 150000, '#00AED6'),
(1, 'ShopeePay', 'ShopeePay', 0, '#EE4D2D'),
(1, 'DANA', 'DANA', 30000, '#118EEA'),
(1, 'Jenius Pay', 'Jenius Pay', 0, '#2B6CB0');

INSERT INTO favorit (member_id, produk_id, sugar_level, ice_level, size) VALUES
(1, 2, 'Less', 'Less Ice', 'Regular'),
(1, 1, 'No Sugar', 'Normal Ice', 'Regular'),
(1, 3, 'Less', 'Less Ice', 'Large'),
(1, 4, 'Normal', 'No Ice', 'Regular');

INSERT INTO pesanan (id, kode_order, member_id, cara_menikmati, nomor_meja, promo_id, kode_promo_dipakai, metode_pembayaran, id_transaksi_wallet, subtotal, potongan_diskon, estimasi_cashback, total_bayar, status_pesanan, status_pembayaran) VALUES
(1, '#A0124', 1, 'Pickup', NULL, 2, 'CASHBACK30', 'OVO', 'OVO-20261231-0124', 75000, 0, 22500, 75000, 'Sedang dibuat', 'Lunas');

INSERT INTO pesanan_item (pesanan_id, produk_id, nama_produk_snapshot, harga_satuan, sugar_level, ice_level, size, tambahan_harga_size, jumlah, subtotal_item) VALUES
(1, 3, 'Caramel Machiato', 25000, 'Normal', 'Normal Ice', 'Regular', 0, 1, 25000),
(1, 7, 'Butterscoth Sea Salt', 25000, 'Less', 'Normal Ice', 'Regular', 0, 1, 25000),
(1, 1, 'Lotus', 25000, 'Normal', 'Normal Ice', 'Regular', 0, 1, 25000);

COMMIT;
