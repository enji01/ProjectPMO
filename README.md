# Laksana Coffee — Mobile Ordering, Barista Queue & Owner Dashboard

> *"Laksanakan Harimu — Good Coffee, Better Days"*  
> Aplikasi mobile pemesanan kopi & camilan terintegrasi untuk **Pelanggan**, **Kasir/Barista**, dan **Owner**, dibangun dengan **Flutter**, **REST API CodeIgniter 4**, dan **MySQL** (*Academic Profile*).

---

## Daftar Isi

1. [Gambaran Umum & Pembagian Tim](#1-gambaran-umum--pembagian-tim)
2. [Fitur Utama & Aturan Bisnis](#2-fitur-utama--aturan-bisnis)
3. [Arsitektur & Tech Stack](#3-arsitektur--tech-stack)
4. [Struktur Direktori Repositori](#4-struktur-direktori-repositori)
5. [Skema Database & Kontrak REST API](#5-skema-database--kontrak-rest-api)
6. [Panduan Instalasi & Menjalankan Aplikasi](#6-panduan-instalasi--menjalankan-aplikasi)
7. [Akun Demo & Data Seeder](#7-akun-demo--data-seeder)
8. [Pengujian & Quality Gate](#8-pengujian--quality-gate)
9. [Alur Kolaborasi Git & Dokumentasi Terkait](#9-alur-kolaborasi-git--dokumentasi-terkait)

---

## 1. Gambaran Umum & Pembagian Tim

**Laksana Coffee** menghubungkan tiga sisi operasional kedai kopi dalam satu sistem terintegrasi:
- **Pelanggan (`pelanggan`)** memesan mandiri via mode **Pickup** (*Ambil di counter*) maupun **Dine-in** (*Makan di tempat* dengan input nomor meja), mengatur kustomisasi minuman (*Sugar Level*, *Ice Level*, *Size*), menggunakan promo non-stackable, membayar via E-Wallet simulasi, dan melacak status pesanan 5 tahap.
- **Kasir / Barista (`barista`)** menerima antrean pesanan lunas beserta detail racikan dan nomor meja, memajukan progres status 5 tahap, dan mengontrol ketersediaan stok menu (`Tersedia` / `Habis`).
- **Owner (`owner`)** mengelola katalog menu (`CRUD Produk`), mengatur aktivasi promo/voucher, dan memantau ringkasan omzet serta menu terlaris berdasarkan periode waktu.

### Tim Pengembang (Kelompok 1)

| Job | Pemilik | NIM | Fokus Cakupan |
| :---: | :--- | :---: | :--- |
| **Job 1** | **Enzi Naufal Faiz** | `250302104` | Fondasi Proyek, Auth Satu Pintu (`Splash`, `Welcome`, `Login`, `Register`, `Lupa Sandi`/`Cek Email`), Katalog (`Home`, `Menu`, `Search`, `Detail Produk`), & Profil/Pengaturan Pelanggan |
| **Job 2** | **Eqy Priska Rahmadhani** | `250202105` | Mesin Transaksi Pelanggan (`Favorit`, `Kode Promo`, `Keranjang`, `Tambah Produk`, `Checkout Pickup/Dine-in`, `Detail & Konfirmasi Pembayaran E-Wallet`, `Status Pesanan 5 Tahap`, `Detail Pesanan`, `Notifikasi`, `Riwayat`, `Bantuan`) |
| **Job 3** | **Aditya Tri Prasetyo** | `250102096` | Dapur Operasional `Kasir/Barista` (`BaristaQueuePage`, `BaristaOrderDetailPage`, `BaristaStockPage`) & `Owner` (`OwnerDashboardPage`, `OwnerMenuListPage`/`Form`, `OwnerPromoListPage`/`Form`, `StaffProfilePage`) |

---

## 2. Fitur Utama & Aturan Bisnis

```mermaid
flowchart LR
    A[Pelanggan Login Satu Pintu] --> B[Jelajah Menu & Kustomisasi]
    B --> C[Keranjang & Pilih 1 Promo]
    C --> D[Checkout: Pickup / Dine-in Meja]
    D --> E[Bayar E-Wallet Simulasi]
    E --> F[Antrean Kasir/Barista]
    F -->|5 Tahap Status| G[Selesai & Rekap Omzet Owner]
```

### Rangkuman Fitur & Aturan Kunci (`PRD.md`)
- **Login Satu Pintu (`RULE-03`):** Satu halaman `Masuk` mengarahkan pengguna otomatis berdasarkan `role` dari MySQL (`pelanggan` → `CustomerMainShell`, `barista` → `BaristaMainShell`, `owner` → `OwnerMainShell`).
- **Kustomisasi Minuman & Proteksi Stok (`FR-04`):**
  - Minuman (`Coffee`, `Non Coffee`) mendukung *Sugar Level* (`Normal`, `Less`, `No Sugar`), *Ice Level* (`Normal Ice`, `Less Ice`, `No Ice`), dan *Size* (`Regular`, `Large` +`Rp5.000`).
  - Camilan (`Snack`) otomatis menyimpan kustomisasi `'None'` tanpa tambahan biaya ukuran.
  - Menu berstatus `Habis` (`is_tersedia = 0`) tidak dapat ditambahkan ke keranjang maupun di-checkout.
- **Mode Pickup vs Dine-in (`RULE-04`):** Memilih `Dine-in` mewajibkan pengisian `Nomor meja` melalui bottom sheet keypad numerik sebelum tombol `Buat Pesanan` dapat memproses transaksi.
- **Promo Ganda Non-Stackable (`RULE-05`):** Maksimal **1 promo** aktif per transaksi:
  - **`LAKSANA20`** (`diskon_persen`): Memotong subtotal pesanan sebesar **20%** secara langsung.
  - **`CASHBACK30`** (`cashback_persen`): Memberikan estimasi cashback **30% s/d Rp30.000** dengan syarat minimal belanja **Rp60.000** (tanpa memotong total bayar). Halaman *cross-selling* `Tambah Produk` menyediakan progress bar menuju target Rp60.000.
- **Validasi Saldo E-Wallet Simulasi (`RULE-06`):** Mendukung 5 dompet digital (`OVO`, `GoPay`, `ShopeePay`, `DANA`, `Jenius Pay`). Metode dengan saldo cukup dapat menyelesaikan pembayaran dan langsung memotong saldo di MySQL; saldo kurang atau Rp0 ditolak dengan pesan jelas.
- **Status Pesanan 5 Tahap (`RULE-07`, `OQ-03`):** Urutan progres yaitu `Pesanan diterima` → `Pesanan dikonfirmasi` → `Sedang dibuat` → `Siap diambil` → `Selesai`. Status digerakkan nyata oleh Kasir/Barista dan dilengkapi switch **Timer Demo (`5 detik/tahap`)** di halaman `Status Pesanan` untuk kebutuhan presentasi.
- **Batas Data Persisten vs Simulasi (`RULE-08`):** `Edit Profil`, `Resep Favorit`, switch `Pengaturan Notifikasi`, dan status stok `Tersedia/Habis` tersimpan ke MySQL; layar `Lupa Kata Sandi / Cek Email`, `Foto Profil`, dan `Bahasa` berfungsi sebagai simulasi UI aman tanpa SMTP/upload multipart.

---

## 3. Arsitektur & Tech Stack

| Lapisan | Teknologi & Pola |
| :--- | :--- |
| **Mobile Frontend** | Flutter (Dart SDK `^3.13.2`), `http ^1.2.2`, `shared_preferences ^2.3.3`, `google_fonts ^6.2.1` (`Inter`), `flutter_lints ^6.0.0`, `flutter_test` |
| **State & Pola Kode** | Pola akademik linear (`Api` HTTP helper, `UserInfo` token lokal, `Bloc` per modul + `CartNotifier` berbasis `ChangeNotifier`) |
| **Backend REST API** | CodeIgniter `v4.7.4` (`PHP 8.2+`, ekstensi `intl` & `mysqli`), `RestfulController`, Query Builder & `CodeIgniter\Model`, CORS filter aktif |
| **Database** | MySQL 8 / MariaDB (`db_laksana_coffee`, `utf8mb4`) |
| **Design System** | `ThemeMode.light`, 52 swatch warna terpusat di `AppColors` (`#983E24` primary, `#F6F2E9` secondary, `#FCFCFC` background, `#F8F4EF` surfaceMuted) dan tipografi `Inter` |

---

## 4. Struktur Direktori Repositori

```text
projectPMO/
├── .agents/                        # Konstitusi AI, rules (ARCHITECTURE, DESIGN, GIT_WORKFLOW), & skills FORGE
├── backend/                        # REST API CodeIgniter 4
│   ├── .env                        # Konfigurasi lokal CI4 (CI_ENVIRONMENT=development, db_laksana_coffee)
│   ├── app/
│   │   ├── Config/
│   │   │   ├── Cors.php            # Konfigurasi CORS (GET, POST, PUT, DELETE, OPTIONS)
│   │   │   ├── Database.php        # Koneksi MySQLi ke 127.0.0.1:3306 / db_laksana_coffee
│   │   │   ├── Filters.php         # Registrasi global CORS filter
│   │   │   └── Routes.php          # Peta seluruh 40 rute endpoint REST API
│   │   ├── Controllers/            # RestfulController, Registrasi, Login, Profil, Produk, Favorit, Promo, Ewallet, Pesanan
│   │   └── Models/                 # MMember, MMemberToken, MProduk, MFavorit, MPromo, MEwalletSaldo, MPesanan, MPesananItem
│   ├── database/
│   │   └── db_laksana_coffee.sql   # Skema DDL + seeder awal (akun demo password: "12345678")
│   └── tests/
│       └── verify_api_contracts.php# Skrip verifikasi kontrak API <-> Routes <-> OpenAPI <-> SQL
├── database/
│   └── db_laksana_coffee.sql       # Ekspor phpMyAdmin MySQL lokal (akun demo password: "password")
├── docs/
│   ├── api/openapi.json            # Spesifikasi OpenAPI 3.0.3 seluruh modul API
│   └── specs/                      # Arsip Tech Spec per GitHub Issue (Epik 4)
├── mobile/                         # Aplikasi Mobile Flutter
│   ├── assets/images/              # 14 aset gambar produk, maskot, & ilustrasi splash
│   ├── lib/
│   │   ├── bloc/                   # login_bloc, logout_bloc, produk_bloc, profil_bloc, registrasi_bloc, transaksi_bloc
│   │   ├── config/                 # app_colors.dart (52 swatch), app_theme.dart (ThemeData Inter)
│   │   ├── helpers/                # api.dart, api_url.dart (--dart-define API_BASE_URL), app_exception.dart, currency_formatter.dart, user_info.dart
│   │   ├── model/                  # ewallet.dart, favorit_item.dart, login.dart, pesanan.dart, produk.dart, promo.dart, registrasi.dart
│   │   ├── state/                  # cart_notifier.dart (keranjang, Dine-in/Pickup, promo non-stackable)
│   │   ├── ui/
│   │   │   ├── auth/               # splash_promo, welcome, login, registrasi, lupa_kata_sandi, cek_email
│   │   │   ├── customer/           # customer_main_shell, home, menu, search, detail_produk, keranjang, checkout, detail_pembayaran, konfirmasi_pembayaran, status_pesanan, detail_pesanan, notifikasi, riwayat_pesanan, tambah_produk, kode_promo, bantuan, profil, pengaturan
│   │   │   ├── barista/            # barista_main_shell, barista_queue_page, barista_order_detail_page, barista_stock_page
│   │   │   ├── owner/              # owner_main_shell, owner_dashboard_page, owner_menu_page, owner_promo_page
│   │   │   └── widgets/            # staff_profile_page.dart
│   │   └── widget/                 # laksana_widgets.dart, success_dialog.dart, warning_dialog.dart
│   └── test/
│       └── widget_test.dart        # Unit & widget tests (12 skenario)
├── BLUEPRINT_DATABASE.md           # ERD, DDL langkah demi langkah, seeder, & kontrak endpoint
├── ONBOARDING.md                   # Panduan bootstrap lingkungan laptop tim
├── PRD.md                          # Single Source of Truth kebutuhan bisnis & aturan sistem
└── ROADMAP.md                      # Daftar Epik 0–4 dan status penyelesaian story
```

---

## 5. Skema Database & Kontrak REST API

Database `db_laksana_coffee` terdiri dari **8 tabel** relasional:
`member` → `member_token`, `favorit`, `ewallet_saldo`, `pesanan` → `pesanan_item`, serta master `produk` dan `promo`.

Seluruh endpoint mengembalikan format JSON seragam:
```json
{
  "code": 200,
  "status": true,
  "data": {}
}
```
Endpoint terproteksi mewajibkan header: `Authorization: Bearer <auth_key>`.

| Modul | Endpoint Utama | Akses Role | Pemilik |
| :--- | :--- | :--- | :--- |
| **Auth** | `POST /registrasi`, `POST /login`, `POST /logout` | Publik / Login | Job 1 |
| **Katalog** | `GET /produk` (`?kategori=`, `?search=`, `?is_new=1`, `?is_promo=1`), `GET /produk/{id}` | Publik / Login | Job 1 |
| **Profil** | `GET /profil`, `PUT /profil`, `POST /profil/update` | Semua Login | Job 1 |
| **Favorit** | `GET /favorit`, `POST /favorit`, `PUT /favorit/{id}`, `POST /favorit/{id}/update`, `DELETE /favorit/{id}` | Pelanggan | Job 2 |
| **Promo** | `GET /promo` (`?aktif=1`), `POST /promo/cek` | Pelanggan | Job 2 |
| **E-Wallet** | `GET /ewallet` | Pelanggan | Job 2 |
| **Pesanan** | `GET /pesanan`, `POST /pesanan`, `GET /pesanan/{id}`, `POST /pesanan/{id}/bayar`, `POST /pesanan/{id}/simulasi-status` | Pelanggan | Job 2 |
| **Barista** | `GET /barista/antrean`, `PUT /barista/pesanan/{id}/status`, `PUT /barista/produk/{id}/stok` | `barista`, `owner` | Job 3 |
| **Owner** | `POST /owner/produk`, `PUT /owner/produk/{id}`, `DELETE /owner/produk/{id}`, `POST /owner/promo`, `PUT /owner/promo/{id}`, `GET /owner/ringkasan` | `owner` | Job 3 |

Detail kontrak lengkap tersedia di [docs/api/openapi.json](./docs/api/openapi.json) dan [BLUEPRINT_DATABASE.md](./BLUEPRINT_DATABASE.md).

---

## 6. Panduan Instalasi & Menjalankan Aplikasi

### Prasyarat
- **Git**
- **Laragon** atau **XAMPP** dengan **MySQL** aktif di port `3306` dan **PHP 8.2+** (ekstensi `intl` dan `mysqli` aktif)
- **Flutter SDK** (`^3.13.2`, cek dengan `flutter doctor`)

### Langkah 1 — Clone Repositori
```bash
git clone https://github.com/enji01/ProjectPMO.git
cd ProjectPMO
```

### Langkah 2 — Setup Database MySQL
1. Jalankan service **MySQL** dari Laragon atau XAMPP.
2. Buat database bernama `db_laksana_coffee` (jika belum ada), lalu impor salah satu berkas SQL:
   - [database/db_laksana_coffee.sql](./database/db_laksana_coffee.sql) *(ekspor phpMyAdmin — impor ke database `db_laksana_coffee` yang sudah dibuat)*, **atau**
   - [backend/database/db_laksana_coffee.sql](./backend/database/db_laksana_coffee.sql) *(sudah menyertakan `CREATE DATABASE IF NOT EXISTS db_laksana_coffee`)*.
3. Pastikan pengaturan koneksi di [backend/.env](./backend/.env) sesuai dengan MySQL lokal kamu (`127.0.0.1:3306`, `database = db_laksana_coffee`, `username = root`, `password = `).

### Langkah 3 — Jalankan Server Backend CodeIgniter 4
```powershell
cd backend
php spark serve
```
Server API aktif di `http://localhost:8080`.  
*(Jika ingin menguji dari HP Android fisik dalam satu jaringan Wi-Fi, jalankan `php spark serve --host 0.0.0.0 --port 8080`.)*

### Langkah 4 — Pasang Dependensi & Jalankan Aplikasi Flutter
```powershell
cd mobile
flutter pub get
```
Pilih target perangkat sesuai kebutuhan:
- **Android Emulator** *(default `ApiUrl` sudah memakai `http://10.0.2.2:8080`)*:
  ```powershell
  flutter run
  ```
- **Browser Chrome (Lokal Windows/macOS):**
  ```powershell
  flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
  ```
- **HP Android Fisik (USB Debugging / Wi-Fi yang sama):**
  ```powershell
  flutter run --dart-define=API_BASE_URL=http://<IP_KOMPUTER>:8080
  ```

---

## 7. Akun Demo & Data Seeder

Setelah mengimpor SQL, tersedia 3 akun untuk masing-masing peran (ditambah 12 produk menu, promo `LAKSANA20` & `CASHBACK30`, 5 saldo E-Wallet pelanggan, 4 resep favorit, dan 1 pesanan contoh `#A0124`):

| Peran | Email | Sumber SQL & Kata Sandi |
| :--- | :--- | :--- |
| **Pelanggan** | `pelanggan@laksanacoffee.test` | [database/db_laksana_coffee.sql](./database/db_laksana_coffee.sql): **`password`** · [backend/database/db_laksana_coffee.sql](./backend/database/db_laksana_coffee.sql): **`12345678`** |
| **Kasir / Barista** | `barista@laksanacoffee.test` | Sama seperti di atas |
| **Owner** | `owner@laksanacoffee.test` | Sama seperti di atas |

*(Kamu juga dapat mendaftarkan akun pelanggan baru langsung lewat layar `Daftar` / `POST /registrasi`; akun baru otomatis mendapat 5 saldo E-Wallet simulasi: `OVO Rp223.000`, `GoPay Rp150.000`, `DANA Rp30.000`, `ShopeePay Rp0`, `Jenius Pay Rp0`.)*

---

## 8. Pengujian & Quality Gate

Jalankan perintah berikut dari terminal untuk memverifikasi kualitas kode sebelum membuka Pull Request:

```powershell
# 1. Cek syntax seluruh file PHP backend
cd backend
Get-ChildItem -Recurse -Filter "*.php" app | ForEach-Object { php -l $_.FullName }

# 2. Cek rute CodeIgniter 4 & kontrak API <-> Flutter <-> SQL
php spark routes
cd ..
php backend/tests/verify_api_contracts.php

# 3. Analisis statis & unit/widget test Flutter (12 skenario)
cd mobile
flutter analyze
flutter test

# 4. Build sanity Flutter (sesuai SDK target yang terpasang)
flutter build web --no-tree-shake-icons
# atau jika Android SDK sudah terpasang:
# flutter build apk --debug
```

---

## 9. Alur Kolaborasi Git & Dokumentasi Terkait

### Aturan Git Tim ([GIT_WORKFLOW.md](./.agents/rules/GIT_WORKFLOW.md))
- **Dilarang** melakukan `git commit` atau `git push` langsung ke branch `main`.
- Setiap pekerjaan fitur/perbaikan wajib menggunakan branch isolasi (`feature/issue-...` atau `fix/issue-...` atau `fitur/jobX-...`) dengan pesan **Conventional Commits** (`feat:`, `fix:`, `test:`, `docs:`, `refactor:`, `chore:`).
- Penggabungan ke `main` dilakukan melalui **Pull Request** dengan **Squash and Merge**, tanpa menghapus branch kerja sebagai arsip kolaborasi tim.

### Dokumen Acuan Proyek
- [PRD.md](./PRD.md) — Spesifikasi kebutuhan bisnis, alur pengguna, & aturan sistem (`RULE-01`..`RULE-10`)
- [ROADMAP.md](./ROADMAP.md) — Peta epik pengembangan (`Epik 0`–`Epik 4`) & status story
- [BLUEPRINT_DATABASE.md](./BLUEPRINT_DATABASE.md) — Skema database 8 tabel & baseline kontrak API
- [ONBOARDING.md](./ONBOARDING.md) — Panduan setup toolchain & konfigurasi lokal anggota tim
- [.agents/rules/ARCHITECTURE.md](./.agents/rules/ARCHITECTURE.md) — Arsitektur teknis & keputusan desain sistem
- [.agents/rules/DESIGN.md](./.agents/rules/DESIGN.md) — Design System 52 swatch `UI/Colors.png` & wireframe Kasir/Barista + Owner
- [docs/api/openapi.json](./docs/api/openapi.json) — Kontrak REST API OpenAPI 3.0.3
