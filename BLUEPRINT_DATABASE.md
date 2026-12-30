# BLUEPRINT DATABASE & KONTRAK API — LAKSANA COFFEE (KELOMPOK 1)

> **Dokumen Rujukan Bersama (Job 1: Enzi, Job 2: Eqy, Job 3: Aditya)**  
> **Adaptasi Akademik dari:** `PMO/database/toko_api.sql` + `materi/Pertemuan-11` (`RestfulController` CodeIgniter 4)  
> **Catatan Penting Akademik:** Seluruh query SQL dan kontrak API di bawah disusun sebagai **bahan belajar lengkap** untuk Kelompok 1. Pastikan ketiga anggota memahami relasi antar 8 tabel (*Primary Key*, *Foreign Key*, tipe `ENUM`, & query seeder) agar siap saat ditanya dan diminta menguji endpoint oleh dosen.

---

## 1. Diagram Relasi Entitas (*ERD*) — 8 Tabel `db_laksana_coffee`

```mermaid
erDiagram
    member ||--o{ member_token : "memiliki sesi token"
    member ||--o{ favorit : "menyimpan resep"
    member ||--o{ ewallet_saldo : "memiliki 5 dompet simulasi"
    member ||--o{ pesanan : "membuat"
    produk ||--o{ favorit : "dipilih pada"
    promo ||--o{ pesanan : "diterapkan pada (nullable)"
    pesanan ||--|{ pesanan_item : "memuat >=1 item"
    produk ||--o{ pesanan_item : "tercatat di"
```

---

## 2. Full Query SQL Pembentuk Database & 8 Tabel Wajib

Jalankan query di bawah secara berurutan pada tab **SQL** di **phpMyAdmin (Laragon / XAMPP)**, atau simpan sebagai `backend/database/db_laksana_coffee.sql` saat inisialisasi **Epik 1 (`E1-S1`)**.

### Langkah SQL 1 — Membuat & Memilih Database
```sql
CREATE DATABASE IF NOT EXISTS db_laksana_coffee
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_laksana_coffee;
```
* **Query ini untuk apa?** Membuat wadah database `db_laksana_coffee` dan mengaktifkannya.
* **Bagaimana cara kerjanya?** `IF NOT EXISTS` mencegah error jika database sudah ada, sedangkan `utf8mb4_unicode_ci` memastikan huruf, simbol mata uang, dan karakter khusus tersimpan aman.
* **Berguna untuk apa?** Menyeragamkan nama database pada berkas `.env` / `app/Config/Database.php` CodeIgniter 4 di laptop Enzi, Eqy, dan Aditya.

---

### Langkah SQL 2 — Tabel Akun & Token (`member`, `member_token`) *(Perluasan `toko_api.sql`)*
```sql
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
```
* **Query ini untuk apa?** Menyimpan seluruh akun **Pelanggan**, **Kasir/Barista**, dan **Owner** dalam satu tabel `member` beserta token sesi loginnya di `member_token`.
* **Bagaimana cara kerjanya?** Mengadaptasi tabel `member` & `member_token` dari `toko_api.sql` (`Pertemuan 11`), lalu menambah kolom `role` (untuk Login Satu Pintu `RULE-03`), biodata profil (`username`, `bio`, `no_hp`, `jenis_kelamin`, `tanggal_lahir`), serta switch preferensi notifikasi (`notif_pesanan`, `notif_promo`).
* **Berguna untuk apa?** Memenuhi layar `Register`, `Login`, `Edit Profil`, `Info Profil`, `Info Pribadi`, `Pengaturan Notifikasi` (`07`), serta pemisahan akses API antara Pelanggan, Barista, dan Owner.

---

### Langkah SQL 3 — Tabel Produk, Resep Favorit, Promo, & Saldo E-Wallet (`produk`, `favorit`, `promo`, `ewallet_saldo`)
```sql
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
```
* **Query ini untuk apa?** Menyimpan katalog menu kopi/snack (`produk`), resep favorit kustomisasi pelanggan (`favorit`), daftar promo (`promo`), dan saldo 5 E-Wallet simulasi per akun (`ewallet_saldo`).
* **Bagaimana cara kerjanya?**
  * `produk` menambahkan `kategori`, `is_new` (badge `"New"`), `is_promo` (kartu Promo beranda), dan `is_tersedia` (toggle `Tersedia / Habis` oleh Barista/Owner).
  * `favorit` menyimpan resep persis seperti tab `Favorit` di layar `02` (`Less Sugar`, `Less Ice`, `Large`) agar tombol `+ Tambah lagi` bekerja langsung.
  * `promo` mendukung dua tipe promo persis `UI/`: `diskon_persen` (`LAKSANA20` 20%) dan `cashback_persen` (`CASHBACK30` 30% s/d 30.000 min. Rp60.000).
  * `ewallet_saldo` menyimpan saldo simulasi tiap user (`OVO Rp223.000`, `GoPay Rp150.000`, `DANA Rp30.000`, `ShopeePay Rp0`, `Jenius Pay Rp0`).

---

### Langkah SQL 4 — Tabel Transaksi Pesanan (`pesanan`, `pesanan_item`)
```sql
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
```
* **Query ini untuk apa?** Mencatat setiap pesanan (`pesanan`) beserta seluruh item dan racikan kustomisasinya (`pesanan_item`).
* **Bagaimana cara kerjanya?**
  * Kolom `kode_order` menyimpan kode tampilan seperti `#A0124`.
  * Jika `cara_menikmati = 'Dine-in'`, `nomor_meja` wajib diisi (mis. `'04'`); jika `'Pickup'`, nilainya `NULL`.
  * `pesanan_item` mencatat `harga_satuan`, `tambahan_harga_size` (`+5000` untuk `Large` minuman), serta takaran gula/es/ukuran pada saat pembelian agar struk riwayat tidak berubah walau Owner nanti mengubah harga menu.
  * Untuk kategori `Snack`, `sugar_level`/`ice_level`/`size` diisi `'None'`.

---

### Langkah SQL 5 — Seeder Awal (`INSERT` 3 Akun Demo, 12 Menu Persis `UI/`, 2 Promo, Saldo E-Wallet, & 1 Pesanan Contoh `#A0124`)
```sql
-- 1. Tiga Akun Demo (password contoh: "12345678" di-hash BCRYPT PHP password_hash)
-- Catatan: saat migrasi/registrasi CI4, pakai password_hash('12345678', PASSWORD_BCRYPT)
INSERT INTO member (id, nama, username, bio, email, no_hp, password, role) VALUES
(1, 'Kelompok 1', 'kelompok1', 'Pecinta kopi Laksana Coffee', 'pelanggan@laksanacoffee.test', '0812 3456 7890', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'pelanggan'),
(2, 'Barista Laksana', 'barista', 'Kasir & Barista Counter', 'barista@laksanacoffee.test', '0812 0000 0002', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'barista'),
(3, 'Owner Laksana', 'owner', 'Pemilik Kedai Laksana Coffee', 'owner@laksanacoffee.test', '0812 0000 0003', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'owner');

-- 2. Katalog Menu Persis Layar UI/ (7 Coffee + 2 Non Coffee + 2 Snack + 1 Promo Family Coffee)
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

-- 3. Dua Promo Resmi (OQ-01 Dikunci)
INSERT INTO promo (id, kode_promo, judul, deskripsi, tipe_promo, nilai_persen, maks_potongan, min_belanja, berlaku_sampai, is_aktif) VALUES
(1, 'LAKSANA20', 'Promo Laksana Diskon 20%', 'Potongan langsung 20% untuk subtotal pesanan.', 'diskon_persen', 20, 0, 0, '2027-12-31', 1),
(2, 'CASHBACK30', 'Cashback 30% s/d 30RB', 'Min. pembelian Rp60.000 untuk semua menu.', 'cashback_persen', 30, 30000, 60000, '2027-12-31', 1);

-- 4. Saldo Simulasi 5 E-Wallet untuk Akun Pelanggan (id=1)
INSERT INTO ewallet_saldo (member_id, kode_wallet, nama_wallet, saldo, warna_hex) VALUES
(1, 'OVO', 'OVO', 223000, '#4B2D83'),
(1, 'GoPay', 'GoPay / GoPay Later', 150000, '#00AED6'),
(1, 'ShopeePay', 'ShopeePay', 0, '#EE4D2D'),
(1, 'DANA', 'DANA', 30000, '#118EEA'),
(1, 'Jenius Pay', 'Jenius Pay', 0, '#2B6CB0');

-- 5. Resep Favorit Awal Akun Pelanggan (sesuai layar 02 Tab Favorit)
INSERT INTO favorit (member_id, produk_id, sugar_level, ice_level, size) VALUES
(1, 2, 'Less', 'Less Ice', 'Regular'),
(1, 1, 'No Sugar', 'Normal Ice', 'Regular'),
(1, 3, 'Less', 'Less Ice', 'Large'),
(1, 4, 'Normal', 'No Ice', 'Regular');

-- 6. Contoh 1 Pesanan Aktif (#A0124) agar Notifikasi, Riwayat, & Antrean Barista langsung tampil
INSERT INTO pesanan (id, kode_order, member_id, cara_menikmati, nomor_meja, promo_id, kode_promo_dipakai, metode_pembayaran, id_transaksi_wallet, subtotal, potongan_diskon, estimasi_cashback, total_bayar, status_pesanan, status_pembayaran) VALUES
(1, '#A0124', 1, 'Pickup', NULL, 2, 'CASHBACK30', 'OVO', 'OVO-20261231-0124', 75000, 0, 22500, 75000, 'Sedang dibuat', 'Lunas');

INSERT INTO pesanan_item (pesanan_id, produk_id, nama_produk_snapshot, harga_satuan, sugar_level, ice_level, size, tambahan_harga_size, jumlah, subtotal_item) VALUES
(1, 3, 'Caramel Machiato', 25000, 'Normal', 'Normal Ice', 'Regular', 0, 1, 25000),
(1, 7, 'Butterscoth Sea Salt', 25000, 'Less', 'Normal Ice', 'Regular', 0, 1, 25000),
(1, 1, 'Lotus', 25000, 'Normal', 'Normal Ice', 'Regular', 0, 1, 25000);
```
> *Catatan Keamanan Hash Password pada Seeder:* Hash contoh `$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi` adalah hash Laravel/PHP populer untuk string `"password"`. Saat membuat seeder/migrasi atau controller registrasi di CI4 pada `E1-S1`, tim wajib memakai `password_hash('12345678', PASSWORD_BCRYPT)` atau mendaftar melalui endpoint `/registrasi` agar password akun uji konsisten.

---

## 3. Baseline Kontrak Endpoint REST API CodeIgniter 4

Seluruh controller mewarisi `RestfulController` (`Pertemuan 11`) dengan format JSON baku:
```json
{
  "code": 200,
  "status": true,
  "data": {}
}
```
Header autentikasi untuk endpoint privat: `Authorization: Bearer <auth_key>`.

| Modul | Method & Endpoint | Akses Role | Pemilik | Fungsi Utama |
| :--- | :--- | :--- | :--- | :--- |
| **Auth** | `POST /registrasi` | Publik | Job 1 | Daftar akun pelanggan baru + otomatis isi 5 saldo `ewallet_saldo` |
| **Auth** | `POST /login` | Publik | Job 1 | Login satu pintu; mengembalikan `auth_key` + `user` (`id`, `nama`, `email`, `no_hp`, `role`) |
| **Auth** | `POST /logout` | Semua Login | Job 1 | Hapus `auth_key` dari `member_token` |
| **Katalog** | `GET /produk` | Publik/Login | Job 1 | List semua menu (filter `?kategori=`, `?search=`, `?is_new=1`, `?is_promo=1`) |
| **Katalog** | `GET /produk/{id}` | Publik/Login | Job 1 | Detail produk & informasi kustomisasi |
| **Profil** | `GET /profil`, `PUT /profil` | Pelanggan/Staf | Job 1 | Baca & ubah `nama`, `username`, `bio`, `no_hp`, `jenis_kelamin`, `tanggal_lahir`, switch notifikasi |
| **Favorit** | `GET /favorit`, `POST /favorit`, `PUT /favorit/{id}`, `DELETE /favorit/{id}` | Pelanggan | Job 2 | Simpan & ubah resep kustomisasi favorit |
| **Promo** | `GET /promo`, `POST /promo/cek` | Pelanggan | Job 2 | Cek validitas kode promo (`LAKSANA20` / `CASHBACK30`) & hitung potongan/cashback |
| **E-Wallet** | `GET /ewallet` | Pelanggan | Job 2 | Ambil saldo 5 E-Wallet akun aktif |
| **Pesanan** | `POST /pesanan`, `POST /pesanan/{id}/bayar` | Pelanggan | Job 2 | Buat order (`Pickup`/`Dine-in`), potong saldo E-Wallet, tandai `Lunas` |
| **Pesanan** | `GET /pesanan`, `GET /pesanan/{id}`, `POST /pesanan/{id}/simulasi-status` | Pelanggan | Job 2 | Riwayat, detail, status 5 tahap, & maju status mode timer demo (`5 detik/tahap`) |
| **Barista** | `GET /barista/antrean`, `PUT /barista/pesanan/{id}/status` | `barista`, `owner` | Job 3 | Ambil daftar antrean masuk & majukan status 5 tahap |
| **Barista** | `PUT /barista/produk/{id}/stok` | `barista`, `owner` | Job 3 | Toggle cepat `is_tersedia` (`1` = Tersedia / `0` = Habis) |
| **Owner** | `POST /owner/produk`, `PUT /owner/produk/{id}`, `DELETE /owner/produk/{id}` | `owner` | Job 3 | CRUD penuh katalog menu (`Pertemuan 11`) |
| **Owner** | `POST /owner/promo`, `PUT /owner/promo/{id}` | `owner` | Job 3 | Tambah, ubah, dan aktif/nonaktifkan kode promo & voucher |
| **Owner** | `GET /owner/ringkasan` | `owner` | Job 3 | Rekap omzet, jumlah pesanan, menu terlaris (`?periode=hari\|minggu\|semua`) |
