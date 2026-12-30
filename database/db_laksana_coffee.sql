-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 30, 2026 at 06:44 PM
-- Server version: 8.0.30
-- PHP Version: 8.1.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_laksana_coffee`
--

-- --------------------------------------------------------

--
-- Table structure for table `ewallet_saldo`
--

CREATE TABLE `ewallet_saldo` (
  `id` int NOT NULL,
  `member_id` int NOT NULL,
  `kode_wallet` enum('OVO','GoPay','ShopeePay','DANA','Jenius Pay') NOT NULL,
  `nama_wallet` varchar(60) NOT NULL,
  `saldo` int NOT NULL DEFAULT '0',
  `warna_hex` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `ewallet_saldo`
--

INSERT INTO `ewallet_saldo` (`id`, `member_id`, `kode_wallet`, `nama_wallet`, `saldo`, `warna_hex`) VALUES
(1, 1, 'OVO', 'OVO', 223000, '#4B2D83'),
(2, 1, 'GoPay', 'GoPay / GoPay Later', 150000, '#00AED6'),
(3, 1, 'ShopeePay', 'ShopeePay', 0, '#EE4D2D'),
(4, 1, 'DANA', 'DANA', 30000, '#118EEA'),
(5, 1, 'Jenius Pay', 'Jenius Pay', 0, '#2B6CB0');

-- --------------------------------------------------------

--
-- Table structure for table `favorit`
--

CREATE TABLE `favorit` (
  `id` int NOT NULL,
  `member_id` int NOT NULL,
  `produk_id` int NOT NULL,
  `sugar_level` enum('Normal','Less','No Sugar') NOT NULL DEFAULT 'Normal',
  `ice_level` enum('Normal Ice','Less Ice','No Ice') NOT NULL DEFAULT 'Normal Ice',
  `size` enum('Regular','Large') NOT NULL DEFAULT 'Regular',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `favorit`
--

INSERT INTO `favorit` (`id`, `member_id`, `produk_id`, `sugar_level`, `ice_level`, `size`, `created_at`) VALUES
(1, 1, 2, 'Less', 'Less Ice', 'Regular', '2026-12-31 01:44:11'),
(2, 1, 1, 'No Sugar', 'Normal Ice', 'Regular', '2026-12-31 01:44:11'),
(3, 1, 3, 'Less', 'Less Ice', 'Large', '2026-12-31 01:44:11'),
(4, 1, 4, 'Normal', 'No Ice', 'Regular', '2026-12-31 01:44:11');

-- --------------------------------------------------------

--
-- Table structure for table `member`
--

CREATE TABLE `member` (
  `id` int NOT NULL,
  `nama` varchar(100) NOT NULL,
  `username` varchar(60) DEFAULT NULL,
  `bio` varchar(200) DEFAULT NULL,
  `email` varchar(120) NOT NULL,
  `no_hp` varchar(20) NOT NULL,
  `jenis_kelamin` varchar(20) DEFAULT NULL,
  `tanggal_lahir` date DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('pelanggan','barista','owner') NOT NULL DEFAULT 'pelanggan',
  `notif_pesanan` tinyint(1) NOT NULL DEFAULT '1',
  `notif_promo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `member`
--

INSERT INTO `member` (`id`, `nama`, `username`, `bio`, `email`, `no_hp`, `jenis_kelamin`, `tanggal_lahir`, `password`, `role`, `notif_pesanan`, `notif_promo`, `created_at`) VALUES
(1, 'Kelompok 1', 'kelompok1', 'Pecinta kopi Laksana Coffee', 'pelanggan@laksanacoffee.test', '0812 3456 7890', NULL, NULL, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'pelanggan', 1, 1, '2026-12-31 01:44:11'),
(2, 'Barista Laksana', 'barista', 'Kasir & Barista Counter', 'barista@laksanacoffee.test', '0812 0000 0002', NULL, NULL, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'barista', 1, 1, '2026-12-31 01:44:11'),
(3, 'Owner Laksana', 'owner', 'Pemilik Kedai Laksana Coffee', 'owner@laksanacoffee.test', '0812 0000 0003', NULL, NULL, '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'owner', 1, 1, '2026-12-31 01:44:11');

-- --------------------------------------------------------

--
-- Table structure for table `member_token`
--

CREATE TABLE `member_token` (
  `id` int NOT NULL,
  `member_id` int NOT NULL,
  `auth_key` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pesanan`
--

CREATE TABLE `pesanan` (
  `id` int NOT NULL,
  `kode_order` varchar(20) NOT NULL,
  `member_id` int NOT NULL,
  `cara_menikmati` enum('Pickup','Dine-in') NOT NULL DEFAULT 'Pickup',
  `nomor_meja` varchar(10) DEFAULT NULL,
  `promo_id` int DEFAULT NULL,
  `kode_promo_dipakai` varchar(30) DEFAULT NULL,
  `metode_pembayaran` varchar(40) NOT NULL,
  `id_transaksi_wallet` varchar(40) DEFAULT NULL,
  `subtotal` int NOT NULL,
  `potongan_diskon` int NOT NULL DEFAULT '0',
  `estimasi_cashback` int NOT NULL DEFAULT '0',
  `total_bayar` int NOT NULL,
  `status_pesanan` enum('Pesanan diterima','Pesanan dikonfirmasi','Sedang dibuat','Siap diambil','Selesai') NOT NULL DEFAULT 'Pesanan diterima',
  `status_pembayaran` enum('Menunggu','Lunas','Kedaluwarsa') NOT NULL DEFAULT 'Menunggu',
  `batas_bayar_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `pesanan`
--

INSERT INTO `pesanan` (`id`, `kode_order`, `member_id`, `cara_menikmati`, `nomor_meja`, `promo_id`, `kode_promo_dipakai`, `metode_pembayaran`, `id_transaksi_wallet`, `subtotal`, `potongan_diskon`, `estimasi_cashback`, `total_bayar`, `status_pesanan`, `status_pembayaran`, `batas_bayar_at`, `created_at`, `updated_at`) VALUES
(1, '#A0124', 1, 'Pickup', NULL, 2, 'CASHBACK30', 'OVO', 'OVO-20261231-0124', 75000, 0, 22500, 75000, 'Sedang dibuat', 'Lunas', NULL, '2026-12-31 01:44:11', '2026-12-31 01:44:11');

-- --------------------------------------------------------

--
-- Table structure for table `pesanan_item`
--

CREATE TABLE `pesanan_item` (
  `id` int NOT NULL,
  `pesanan_id` int NOT NULL,
  `produk_id` int NOT NULL,
  `nama_produk_snapshot` varchar(120) NOT NULL,
  `harga_satuan` int NOT NULL,
  `sugar_level` enum('Normal','Less','No Sugar','None') NOT NULL DEFAULT 'Normal',
  `ice_level` enum('Normal Ice','Less Ice','No Ice','None') NOT NULL DEFAULT 'Normal Ice',
  `size` enum('Regular','Large','None') NOT NULL DEFAULT 'Regular',
  `tambahan_harga_size` int NOT NULL DEFAULT '0',
  `jumlah` int NOT NULL,
  `subtotal_item` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `pesanan_item`
--

INSERT INTO `pesanan_item` (`id`, `pesanan_id`, `produk_id`, `nama_produk_snapshot`, `harga_satuan`, `sugar_level`, `ice_level`, `size`, `tambahan_harga_size`, `jumlah`, `subtotal_item`) VALUES
(1, 1, 3, 'Caramel Machiato', 25000, 'Normal', 'Normal Ice', 'Regular', 0, 1, 25000),
(2, 1, 7, 'Butterscoth Sea Salt', 25000, 'Less', 'Normal Ice', 'Regular', 0, 1, 25000),
(3, 1, 1, 'Lotus', 25000, 'Normal', 'Normal Ice', 'Regular', 0, 1, 25000);

-- --------------------------------------------------------

--
-- Table structure for table `produk`
--

CREATE TABLE `produk` (
  `id` int NOT NULL,
  `kode_produk` varchar(30) NOT NULL,
  `nama_produk` varchar(120) NOT NULL,
  `kategori` enum('Coffee','Non Coffee','Snack') NOT NULL DEFAULT 'Coffee',
  `deskripsi` varchar(255) NOT NULL,
  `harga` int NOT NULL,
  `rating` decimal(2,1) NOT NULL DEFAULT '4.8',
  `gambar` varchar(150) NOT NULL,
  `is_new` tinyint(1) NOT NULL DEFAULT '0',
  `is_promo` tinyint(1) NOT NULL DEFAULT '0',
  `is_tersedia` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `produk`
--

INSERT INTO `produk` (`id`, `kode_produk`, `nama_produk`, `kategori`, `deskripsi`, `harga`, `rating`, `gambar`, `is_new`, `is_promo`, `is_tersedia`, `created_at`) VALUES
(1, 'LC-COF-01', 'Lotus', 'Coffee', 'Biscof Jam, Coffe, Magic Milk', 25000, 4.8, 'lotus.png', 0, 0, 1, '2026-12-31 01:44:11'),
(2, 'LC-COF-02', 'Dipsy', 'Coffee', 'Espresso, Avocado, Creamer, Magic Milk', 23000, 4.9, 'dipsy.png', 0, 0, 1, '2026-12-31 01:44:11'),
(3, 'LC-COF-03', 'Caramel Machiato', 'Coffee', 'Espresso, Caramel, Magic Milk', 25000, 4.8, 'caramel_machiato.png', 1, 0, 1, '2026-12-31 01:44:11'),
(4, 'LC-COF-04', 'Pistachio', 'Coffee', 'Espresso, Pistachio, Creamer, Magic Milk', 25000, 4.8, 'pistachio.png', 0, 0, 1, '2026-12-31 01:44:11'),
(5, 'LC-COF-05', 'Rena', 'Coffee', 'Espresso, Brown Sugar, Magic Milk', 25000, 4.7, 'rena.png', 0, 0, 1, '2026-12-31 01:44:11'),
(6, 'LC-COF-06', 'Creme Brullee', 'Coffee', 'Creme Brullee syrup, Magic Milk and Espresso', 25000, 4.8, 'creme_brullee.png', 0, 0, 1, '2026-12-31 01:44:11'),
(7, 'LC-COF-07', 'Butterscoth Sea Salt', 'Coffee', 'A blend of butterscotch, magic milk, and espresso with a soft cream sea salt', 25000, 4.9, 'butterscoth_sea_salt.png', 1, 0, 1, '2026-12-31 01:44:11'),
(8, 'LC-NON-01', 'Chocolate', 'Non Coffee', 'Minuman non-kopi', 25000, 4.8, 'chocolate.png', 1, 0, 1, '2026-12-31 01:44:11'),
(9, 'LC-NON-02', 'Cookies n Cream', 'Non Coffee', 'Minuman non-kopi', 25000, 4.8, 'cookies_n_cream.png', 1, 0, 1, '2026-12-31 01:44:11'),
(10, 'LC-SNK-01', 'Almond Croissant', 'Snack', 'Camilan', 23000, 4.8, 'almond_croissant.png', 1, 0, 1, '2026-12-31 01:44:11'),
(11, 'LC-SNK-02', 'Choco Brownies', 'Snack', 'Camilan', 20000, 4.8, 'choco_brownies.png', 1, 0, 1, '2026-12-31 01:44:11'),
(12, 'LC-PRM-01', 'Family Coffee', 'Coffee', 'Nikmati waktu hangat bersama kopi pilihan.', 25000, 4.9, 'family_coffee.png', 0, 1, 1, '2026-12-31 01:44:11');

-- --------------------------------------------------------

--
-- Table structure for table `promo`
--

CREATE TABLE `promo` (
  `id` int NOT NULL,
  `kode_promo` varchar(30) NOT NULL,
  `judul` varchar(120) NOT NULL,
  `deskripsi` varchar(255) NOT NULL,
  `tipe_promo` enum('diskon_persen','cashback_persen') NOT NULL,
  `nilai_persen` int NOT NULL,
  `maks_potongan` int NOT NULL DEFAULT '0',
  `min_belanja` int NOT NULL DEFAULT '0',
  `berlaku_sampai` date NOT NULL,
  `is_aktif` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `promo`
--

INSERT INTO `promo` (`id`, `kode_promo`, `judul`, `deskripsi`, `tipe_promo`, `nilai_persen`, `maks_potongan`, `min_belanja`, `berlaku_sampai`, `is_aktif`) VALUES
(1, 'LAKSANA20', 'Promo Laksana Diskon 20%', 'Potongan langsung 20% untuk subtotal pesanan.', 'diskon_persen', 20, 0, 0, '2027-12-31', 1),
(2, 'CASHBACK30', 'Cashback 30% s/d 30RB', 'Min. pembelian Rp60.000 untuk semua menu.', 'cashback_persen', 30, 30000, 60000, '2027-12-31', 1);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `ewallet_saldo`
--
ALTER TABLE `ewallet_saldo`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_member_wallet` (`member_id`,`kode_wallet`);

--
-- Indexes for table `favorit`
--
ALTER TABLE `favorit`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_favorit_member` (`member_id`),
  ADD KEY `fk_favorit_produk` (`produk_id`);

--
-- Indexes for table `member`
--
ALTER TABLE `member`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `member_token`
--
ALTER TABLE `member_token`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_member_token_member` (`member_id`);

--
-- Indexes for table `pesanan`
--
ALTER TABLE `pesanan`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kode_order` (`kode_order`),
  ADD KEY `fk_pesanan_member` (`member_id`),
  ADD KEY `fk_pesanan_promo` (`promo_id`);

--
-- Indexes for table `pesanan_item`
--
ALTER TABLE `pesanan_item`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_item_pesanan` (`pesanan_id`),
  ADD KEY `fk_item_produk` (`produk_id`);

--
-- Indexes for table `produk`
--
ALTER TABLE `produk`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kode_produk` (`kode_produk`);

--
-- Indexes for table `promo`
--
ALTER TABLE `promo`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kode_promo` (`kode_promo`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `ewallet_saldo`
--
ALTER TABLE `ewallet_saldo`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `favorit`
--
ALTER TABLE `favorit`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `member`
--
ALTER TABLE `member`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `member_token`
--
ALTER TABLE `member_token`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pesanan`
--
ALTER TABLE `pesanan`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `pesanan_item`
--
ALTER TABLE `pesanan_item`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `produk`
--
ALTER TABLE `produk`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `promo`
--
ALTER TABLE `promo`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `ewallet_saldo`
--
ALTER TABLE `ewallet_saldo`
  ADD CONSTRAINT `fk_wallet_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `favorit`
--
ALTER TABLE `favorit`
  ADD CONSTRAINT `fk_favorit_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_favorit_produk` FOREIGN KEY (`produk_id`) REFERENCES `produk` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `member_token`
--
ALTER TABLE `member_token`
  ADD CONSTRAINT `fk_member_token_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `pesanan`
--
ALTER TABLE `pesanan`
  ADD CONSTRAINT `fk_pesanan_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pesanan_promo` FOREIGN KEY (`promo_id`) REFERENCES `promo` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `pesanan_item`
--
ALTER TABLE `pesanan_item`
  ADD CONSTRAINT `fk_item_pesanan` FOREIGN KEY (`pesanan_id`) REFERENCES `pesanan` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_item_produk` FOREIGN KEY (`produk_id`) REFERENCES `produk` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
