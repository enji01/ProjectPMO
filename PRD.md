---
title: "PRD — Laksana Coffee Mobile App"
template: prd
version: 1.0.0
status: approved-baseline
rigor_tier: academic
created: "2026-12-31"
updated: "2026-12-31"
---

# PRD — Laksana Coffee Mobile App

## Document Purpose
Dokumen ini menjadi sumber kebenaran tunggal (*Single Source of Truth*) untuk kebutuhan bisnis, alur pengguna, aturan sistem (`RULE-N`), batas cakupan MVP, dan keputusan produk aplikasi mobile **Laksana Coffee** (Flutter + REST API CodeIgniter 4 + MySQL).

Rujukan input proyek:
- Laporan konsep awal & Design System: [UTS_DAI_KELOMPOK1 oke (2).pdf](./UTS_DAI_KELOMPOK1%20oke%20(2).pdf)
- Acuan UI final Pelanggan & palet warna: [UI/](./UI) dan [UI/Colors.png](./UI/Colors.png)
- Modul praktikum acuan kode: [materi/](./materi) (`Pertemuan 06–14`) & referensi `PMO/`

Dokumen delegasi FORGE (tidak diduplikasi di sini):
- **Arsitektur Teknis & Konvensi Kode:** [.agents/rules/ARCHITECTURE.md](./.agents/rules/ARCHITECTURE.md)
- **Design System & Token Visual:** [.agents/rules/DESIGN.md](./.agents/rules/DESIGN.md)
- **Skema Database & Kontrak API:** [BLUEPRINT_DATABASE.md](./BLUEPRINT_DATABASE.md)
- **Peta Jalan Pengembangan & Pembagian Epik:** [ROADMAP.md](./ROADMAP.md)

---

## Vision
**Laksana Coffee** (*"Laksanakan Harimu — Good Coffee, Better Days"*) adalah aplikasi mobile pemesanan kopi dan camilan yang dirancang untuk memotong waktu antrean di kasir, memberi kejelasan estimasi penyajian, dan menyajikan kustomisasi minuman yang presisi (*Sugar Level*, *Ice Level*, *Size*) secara real-time.

Aplikasi ini menghubungkan tiga sisi operasional kafe dalam satu sistem terintegrasi: **Pelanggan** yang memesan mandiri via mode *Pickup* maupun *Dine-in* (nomor meja), **Kasir/Barista** yang menerima antrean masuk dan mengontrol ketersediaan stok menu, serta **Owner** yang mengelola katalog produk, promo, dan memantau performa penjualan kafe—dibangun dengan keterbacaan kode tingkat akademik agar seluruh anggota kelompok menguasai 100% implementasinya.

---

## Users and Journeys

### Peta Aktor & Peran
1. **Pelanggan (`pelanggan`):** Pengguna akhir yang mendaftar/masuk, menjelajahi menu, mengatur kustomisasi & resep favorit, memakai promo/voucher, memilih *Pickup* atau *Dine-in*, membayar via E-Wallet simulasi, memantau status 5 tahap, dan mengelola profil.
2. **Kasir / Barista (`barista`):** Staf operasional yang masuk lewat akun seeder, memantau antrean pesanan masuk (beserta detail racikan & nomor meja), memajukan status 5 tahap, serta menandai menu `Tersedia / Habis`.
3. **Owner (`owner`):** Pengelola bisnis yang masuk lewat akun seeder untuk melakukan CRUD katalog menu, mengelola aturan & aktivasi promo/voucher, serta meninjau ringkasan omzet dan menu terlaris.
4. **Sistem Otomatis (`System`):** Menjalankan autentikasi token berbasis role, validasi aturan promo & saldo E-Wallet, pembuatan kode pesanan (`#A0124`), serta opsi timer simulasi progres status untuk kebutuhan demo.

### Alur Bisnis End-to-End
```mermaid
flowchart LR
    U[Pelanggan Login] --> K[Jelajah Menu & Kustomisasi]
    K --> C[Keranjang & Pilih Promo]
    C --> CO[Checkout: Pickup / Dine-in Meja]
    CO --> PAY[Bayar E-Wallet]
    PAY --> BAR[Antrean Kasir/Barista]
    BAR -->|5 Tahap Status| DONE[Selesai & Rekap Omzet Owner]
```

### User Journeys (`UJ-N`)
- **UJ-1. Pelanggan memesan kopi kustom & melacak pesanan (`Pickup` / `Dine-in`):** Pelanggan membuka aplikasi (`Splash` ➔ `Welcome`), masuk ke akunnya (`Login`), memilih kopi dari `Home`/`Menu`, mengatur `Sugar Level`, `Ice Level`, dan `Size` di `Detail Produk`, lalu menambahkannya ke `Keranjang` atau menyimpan ke `Favorit`. Saat `Checkout`, ia memilih `Pickup` atau `Dine-in` (mengisi nomor meja lewat modal keypad angka), menerapkan `Kode Promo Diskon 20%` atau mengejar minimum Rp60.000 untuk `Voucher Cashback 30%`, membayar dengan E-Wallet bersaldo cukup, lalu memantau status 5 tahap di `Status Pesanan` hingga selesai. *(Realized by: FR-01 s.d. FR-07)*.
- **UJ-2. Kasir/Barista memproses antrean & menjaga akurasi stok:** Barista login melalui halaman `Masuk` yang sama lalu otomatis diarahkan ke ruang kerja `Kasir/Barista`. Ia melihat pesanan baru berstatus `Pesanan diterima` lengkap dengan rincian kustomisasi dan nomor meja (*jika Dine-in*), menekan tombol aksi untuk menggeser status hingga `Siap diambil`/`Selesai`, serta mematikan switch stok menu ke `Habis` jika bahan baku sedang kosong. *(Realized by: FR-01, FR-08, FR-09)*.
- **UJ-3. Owner mengelola menu, promo, & mengevaluasi omzet:** Owner login melalui halaman `Masuk` yang sama lalu otomatis diarahkan ke `Dashboard Owner`. Ia memantau total omzet dan menu terlaris berdasarkan rentang waktu, menambah atau memperbarui harga menu di `Kelola Menu`, serta mengaktifkan/mengatur promo di `Kelola Promo`. *(Realized by: FR-01, FR-10, FR-11)*.

---

## Glossary
- **Pickup:** Metode pengambilan pesanan secara mandiri di counter kafe (`Ambil di counter`).
- **Dine-in:** Metode makan/minum di tempat yang mewajibkan pengisian **Nomor Meja** via modal keypad numerik.
- **Kustomisasi Minuman:** Pilihan takaran per item minuman meliputi `Sugar Level` (`Normal`, `Less`, `No Sugar`), `Ice Level` (`Normal Ice`, `Less Ice`, `No Ice`), dan `Size` (`Regular`, `Large +5k`).
- **Resep Favorit:** Produk beserta konfigurasi kustomisasi tersimpan di tab `Favorit` agar pelanggan dapat menekan `+ Tambah lagi` tanpa mengatur ulang.
- **Kode Promo Diskon 20%:** Promo berbasis input kode yang memotong subtotal pesanan sebesar 20%.
- **Voucher Cashback 30%:** Voucher promo (`Cashback 30% s/d 30RB`) dengan syarat minimal belanja `Rp60.000` yang menampilkan estimasi cashback tanpa memotong total pembayaran.
- **Status Pesanan 5 Tahap:** Urutan progres pesanan yaitu `Pesanan diterima` ➔ `Pesanan dikonfirmasi` ➔ `Sedang dibuat` ➔ `Siap diambil` ➔ `Selesai`.
- **Login Satu Pintu:** Satu halaman `Masuk` persis UI Pelanggan yang membedakan pengalihan halaman berdasarkan `role` akun dari API (`pelanggan`, `barista`, `owner`).
- **Kode di Luar Materi:** Fitur/pustaka Flutter atau endpoint API yang tidak tercantum di modul `materi/` atau `PMO/` sehingga wajib diberi penanda dan penjelasan khusus pada panduan tim.

---

## Features and Requirements

### F1 — Autentikasi Satu Pintu & Gerbang Pembuka
- **FR-01:** Pengguna (`Pelanggan`, `Kasir/Barista`, `Owner`) dapat login melalui satu halaman `Masuk` menggunakan email dan kata sandi, lalu sistem mengalihkan ke ruang kerja sesuai `role` akun dan menyimpan token sesi lokal.
- **FR-02:** `Pelanggan` dapat mendaftarkan akun baru lewat halaman `Buat akunmu` (nama lengkap, email, nomor telepon `+62`, kata sandi, konfirmasi kata sandi) serta mengakses alur simulasi `Lupa Kata Sandi` ➔ `Cek Email`.

### F2 — Beranda, Katalog Menu, Pencarian, & Detail Kustomisasi
- **FR-03:** `Pelanggan` dapat menjelajahi `Home` (banner promo, 4 shortcut kategori, section `Promo`, `Menu Baru!`), memfilter katalog di `Menu` (`Baru`, `Favorit`, `Coffee`, `Non Coffee`, `Snack`), dan mencari item lewat halaman `Search`.
- **FR-04:** `Pelanggan` dapat membuka `Detail Produk`, mengatur kustomisasi (`Sugar Level`, `Ice Level`, `Size`), jumlah item, menandai produk ke daftar favorit/resep tersimpan, dan menambahkan item ke `Keranjang` (dengan proteksi item berstatus `Habis` tidak dapat dipesan).

### F3 — Resep Favorit, Keranjang, Promo Ganda, & Checkout E-Wallet
- **FR-05:** `Pelanggan` dapat mengelola resep tersimpan di tab `Favorit` (`Ubah kustomisasi` & `+ Tambah lagi`), mengatur jumlah atau mengosongkan `Keranjang` (dengan konfirmasi `Kosongkan Keranjang?`), serta menambah item *cross-selling* di halaman `Tambah Produk` untuk memenuhi batas minimum voucher `Rp60.000`.
- **FR-06:** `Pelanggan` dapat melakukan `Checkout` dengan memilih mode `Pickup` atau `Dine-in` (wajib mengisi `Nomor meja`), menerapkan maksimal 1 promo (`Kode Promo Diskon 20%` atau `Voucher Cashback 30%`), memilih E-Wallet bersaldo cukup, dan menyelesaikan pembayaran hingga terbentuk nomor pesanan.

### F4 — Pelacakan Status, Notifikasi, Bantuan, & Profil Pelanggan
- **FR-07:** `Pelanggan` dapat memantau progres pesanan 5 tahap di `Status Pesanan`, melihat `Detail Pesanan`, membaca daftar `Notifikasi`, membuka `Bantuan`, meninjau `Riwayat Pesanan` & `Metode Pembayaran`, serta memperbarui data di `Edit Profil` dan switch `Pengaturan Notifikasi` yang tersimpan ke database (plus layar simulasi `Foto Profil`, `Keamanan Akun`, `Bahasa`, `Privasi Akun`, `Tentang Aplikasi`).

### F5 — Ruang Kerja Operasional Kasir/Barista
- **FR-08:** `Kasir/Barista` dapat melihat daftar antrean pesanan masuk berdasarkan filter status, memeriksa rincian item/kustomisasi/nomor meja, dan memajukan status pesanan 5 tahap melalui REST API.
- **FR-09:** `Kasir/Barista` dapat mencari produk dan mengubah status ketersediaan menu (`Tersedia` / `Habis`) secara langsung yang berdampak ke katalog Pelanggan.

### F6 — Ruang Kerja Manajemen Owner
- **FR-10:** `Owner` dapat membuat, membaca, mengubah, dan menghapus menu (`CRUD Produk` termasuk kategori, deskripsi, harga, flag `Menu Baru`, dan status `Tersedia`) serta mengelola aktivasi dan parameter `Promo / Voucher`.
- **FR-11:** `Owner` dapat memantau ringkasan performa penjualan (`Total Omzet`, jumlah pesanan selesai/aktif, daftar `Menu Terlaris`, dan riwayat transaksi) dengan filter periode (`Hari ini`, `Minggu ini`, `Semua`).

### F7 — Dokumentasi Kolaborasi Kelompok & Kesiapan Ujian
- **FR-12:** Kelompok pengembang memiliki paket panduan terstruktur 3 Job (`panduan-kelompok/` untuk Job 1, Job 2, Job 3) yang memuat peta commit/push GitHub, langkah pengerjaan, full code + penjelasan file, penanda kode di luar materi, serta simulasi ujian dosen.

### Inventaris Layar Terkunci
1. **Sisi Pelanggan (100% Persis [UI/](./UI)):** `Splash`, `Welcome`, `Login`, `Register`, `Lupa Kata Sandi`, `Cek Email`, `Home`, `Kode Promo`, `Menu` (5 tab filter), `Search`, `Notifikasi`, `Detail Produk`, `Keranjang` (+ empty state & `Kosongkan Keranjang?`), `Checkout`, `Modal Nomor Meja`, `Opsi Pembayaran`, `Tambah Produk`, `Detail Pembayaran`, `Konfirmasi Pembayaran`, `Status Pesanan`, `Detail Pesanan`, `Bantuan`, `Profil`, `Riwayat Pesanan`, `Metode Pembayaran`, `Pengaturan` (`Edit Profil`, `Info Profil`, `Info Pribadi`, `Foto Profil`, `Keamanan Akun`, `Atur Ulang Kata Sandi`, `Cek Email`, `Bahasa`, `Pengaturan Notifikasi`, `Privasi Akun`), `Tentang Aplikasi`.
2. **Sisi Kasir/Barista (Desain Baru, Design System Identik):** `Antrean Pesanan` (`BaristaQueuePage`), `Detail Pesanan Barista` (`BaristaOrderDetailPage`), `Ketersediaan Menu` (`BaristaStockPage`), `Profil Barista` (`StaffProfilePage`).
3. **Sisi Owner (Desain Baru, Design System Identik):** `Ringkasan Penjualan` (`OwnerDashboardPage`), `Kelola Menu` (`OwnerMenuListPage` & `OwnerMenuFormPage`), `Kelola Promo` (`OwnerPromoListPage` & `OwnerPromoFormPage`), `Profil Owner` (`StaffProfilePage`).

---

## Rules
- **RULE-01 (Profil Akademik & Penanda Materi):** Seluruh kode memakai arsitektur konkret `academic` selaras pola `materi/` (`http`, `shared_preferences`, `Api` helper, `Bloc` sederhana + `ChangeNotifier` ringan); setiap kode di luar materi kuliah wajib diberi penanda dan penjelasan fungsi.
- **RULE-02 (Kepatuhan Desain Mutlak):** 100% tampilan Pelanggan wajib identik dengan [UI/](./UI) dan [UI/Colors.png](./UI/Colors.png); UI baru Kasir/Barista dan Owner wajib menggunakan Design System (palet warna, font `Inter`, radius, bentuk tombol *pill*) yang sama persis.
- **RULE-03 (Autentikasi Satu Pintu & Seeder Staf):** Halaman `Login` tidak berubah secara visual; pengalihan ke Pelanggan, Barista, atau Owner ditentukan dari `role` akun di MySQL. Akun `barista` dan `owner` disiapkan melalui seeder SQL (`D2-A`).
- **RULE-04 (Wajib Nomor Meja untuk Dine-in):** Pada `Checkout`, memilih `Dine-in` mewajibkan `Nomor meja` terisi sebelum `Buat Pesanan` dapat diproses.
- **RULE-05 (Promo Non-Stackable):** Maksimal 1 promo aktif per transaksi. `Kode Promo Diskon 20%` memotong subtotal langsung sebesar 20%, sedangkan `Voucher Cashback 30% s/d 30RB` memerlukan subtotal minimal `Rp60.000` dan tidak memotong total bayar (hanya menampilkan estimasi cashback).
- **RULE-06 (Validasi Saldo Simulasi E-Wallet):** Semua metode E-Wallet yang memiliki saldo cukup (`OVO`, `GoPay`, `DANA`) dapat menyelesaikan transaksi dan memotong saldo di MySQL; metode bersaldo Rp0 atau di bawah total tagihan menolak pembayaran dengan pesan saldo tidak cukup.
- **RULE-07 (Sinkronisasi Status 5 Tahap):** Perubahan status pesanan dari `Pesanan diterima` hingga `Selesai` dikendalikan oleh aksi Kasir/Barista melalui API dan didukung mode timer simulasi otomatis opsional saat demo satu perangkat.
- **RULE-08 (Batas Persisten DB vs Simulasi Aman):** `Edit Profil`, `Resep Favorit`, toggle `Pengaturan Notifikasi`, dan status stok `Tersedia/Habis` disimpan nyata ke MySQL; `Lupa Kata Sandi / Cek Email`, `Unggah Foto Profil`, dan pilihan `Bahasa` dipertahankan sebagai layar simulasi sesuai teks pada `UI/`.
- **RULE-09 (Navigasi Tab Pesanan & Keranjang):** Tab bawah `Pesanan` membuka `Riwayat Pesanan` (konsisten dengan UI `07`), sedangkan akses ke `Keranjang` disediakan via bar/ikon cepat ketika terdapat item aktif di keranjang.
- **RULE-10 (Pembagian Paralel 3 Job):** Pekerjaan dibagi menjadi Job 1 (Fondasi, Auth, Katalog, Profil Pelanggan), Job 2 (Mesin Transaksi Pelanggan: Favorit, Promo, Keranjang, Checkout, Bayar, Status, Notifikasi, Bantuan), dan Job 3 (Dapur Operasional: Kasir/Barista & Owner).

---

## Non-Goals & MVP Scope

### In-Scope (MVP)
Seluruh fitur **F1 s.d. F7** di atas (mencakup Masalah Kartu 1 s.d. Kartu 6 hasil Fase 2.1): alur lengkap Pelanggan dari Splash hingga Pengaturan, ruang kerja Kasir/Barista (`Antrean` + `Stok`), ruang kerja Owner (`Dashboard Omzet` + `CRUD Menu` + `Kelola Promo`), backend REST API CodeIgniter 4 + MySQL, dan paket panduan 3 Job.

### Out-of-Scope / Ditunda (Pasca-MVP)
- **Top-Up Saldo E-Wallet Dinamis dalam Aplikasi & Pengurangan Stok Bahan Baku per Resep/BOM (Kartu 7):** Ditunda demi menjaga fokus dan menghindari *scope creep*; pengisian ulang saldo uji dilakukan via reset seeder SQL dan ketersediaan menu memakai flag `Tersedia/Habis`.
- **Mode Pesan Kasir *Walk-in* Offline (`D1-B`):** Ditunda agar Barista fokus memproses antrean masuk dari aplikasi sesuai konsep *self-service* kafe.
- **Layar Manajemen Akun Staf di UI Owner (`D2-B`):** Ditunda; akun staf dikelola lewat seeder database.
- **Pengiriman Email SMTP Nyata, Upload Foto Multipart, & Payment Gateway Asli:** Di luar cakupan akademik (`RULE-08`).

---

## Decisions
- **Pemilihan Profil `academic`:** Dipilih agar seluruh 3 anggota kelompok dapat menjelaskan 100% baris kode saat ujian dosen, mengalahkan profil `production` yang menuntut abstraksi & *locking* kompleks.
- **Deviasi Sadar atas Dokumen UTS PDF (`Delivery` ➔ `Pickup / Dine-in`):** Mengikuti desain final [UI/](./UI) dan [Nomor Meja · Dine-in.png](./UI/Nomor%20Meja%20%C2%B7%20Dine-in.png) yang mengganti opsi `Delivery` + alamat rumah pada PDF UTS lama menjadi `Pickup` dan `Dine-in` dengan keypad nomor meja.
- **Deviasi Sadar atas Catatan Prototype Figma (`Opsi Pembayaran`):** Mengaktifkan transaksi untuk seluruh E-Wallet yang bersaldo cukup (`OVO`, `GoPay`, `DANA`) alih-alih mengunci hanya `OVO`, agar skenario uji saldo cukup vs tidak cukup berjalan realistis.
- **Perluasan 3 Peran (`Pelanggan`, `Kasir/Barista`, `Owner`):** Dipilih menggantikan sistem 1 peran pelanggan saja agar data menu, stok, promo, dan progres pesanan benar-benar hidup antarperan dari MySQL.
- **Pembagian 3 Job Model J2:** Dipilih memisahkan Etalase Katalog/Profil (Job 1), Mesin Transaksi (Job 2), dan Dapur Operasional Barista/Owner (Job 3) agar beban antaranggota seimbang dan minim konflik merge GitHub.

---

## Open Questions
*(Seluruh `OQ-01` s.d. `OQ-04` telah dikunci pada Epik 0 `E0-02` tanggal `2026-12-31`)*
- **OQ-01 *(Resolved)*:** Kode promo resmi Diskon 20% dikunci sebagai **`LAKSANA20`** (dipasangkan dengan voucher default **`CASHBACK30`** min. `Rp60.000` maks. `Rp30.000` di seeder `promo` pada [BLUEPRINT_DATABASE.md](./BLUEPRINT_DATABASE.md)).
- **OQ-02 *(Resolved)*:** Seluruh **52 swatch warna** dari `UI/Colors.png` telah diekstrak per piksel dan dipetakan lengkap ke token `AppColors` pada [.agents/rules/DESIGN.md](./.agents/rules/DESIGN.md).
- **OQ-03 *(Resolved)*:** Mode timer simulasi otomatis status 5 tahap menggunakan interval **`5 detik per tahap`** dilengkapi **tombol toggle demo** (aktif/nonaktif) saat presentasi.
- **OQ-04 *(Resolved)*:** Pembagian pemilik resmi 3 Job Kelompok 1:
  - **Job 1:** **Enzi Naufal Faiz** (`250302104`) — Fondasi, Auth, Katalog, & Profil Pelanggan
  - **Job 2:** **Eqy Priska Rahmadhani** (`250202105`) — Mesin Transaksi Pelanggan (Favorit, Promo, Keranjang, Checkout, Bayar, Status, Notifikasi, Bantuan)
  - **Job 3:** **Aditya Tri Prasetyo** (`250102096`) — Dapur Operasional (Kasir/Barista & Owner)

---

## Business Decision & Revision Log (BDR)
<!-- PRD_REVISION_LOG_START -->
- **[2026-12-31] [BDR-002 — Penguncian OQ-01 s.d. OQ-04 & Epik 0 E0-02]:** Mengunci kode promo `LAKSANA20`, interval timer simulasi status `5 detik/tahap + tombol toggle demo`, pemilik 3 Job (`Enzi`, `Eqy`, `Aditya`), pemetaan penuh 52 swatch `UI/Colors.png` di `DESIGN.md`, serta skema database 8 tabel di `BLUEPRINT_DATABASE.md`.
- **[2026-12-31] [BDR-001 — Baseline PRD]:** Pengesahan spesifikasi produk awal hasil `/forge-constitution` Tahap 1–2 (`academic`, 3 aktor, Flutter pola `materi/` + CI4 + MySQL).
<!-- PRD_REVISION_LOG_END -->
