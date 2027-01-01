# DEVELOPMENT ROADMAP — Laksana Coffee

> **Kompas Eksekusi & Urutan Kerja Tim (3 Job)**  
> **Sumber Kebenaran Bisnis, Aktor, Aturan (`RULE-N`), & Fitur Ditunda (`Non-Goals`):** [PRD.md](./PRD.md)  
> **Sumber Kebenaran Arsitektur Teknis:** [.agents/rules/ARCHITECTURE.md](./.agents/rules/ARCHITECTURE.md)  
> **Sumber Kebenaran Visual & Token Warna:** [.agents/rules/DESIGN.md](./.agents/rules/DESIGN.md)  
> **Blueprint Database & Kontrak API:** [BLUEPRINT_DATABASE.md](./BLUEPRINT_DATABASE.md)

---

## ⚡ Epik 0: Pra-Sprint & Bootstrap Lingkungan
> ⚡ Mode Bootstrap: Item di Epik 0 tidak perlu melalui SOP `/feature-spec`–`/review`. Cukup minta AI mengeksekusinya langsung lalu commit ke `main` sebelum memulai Epik 1.

- [ ] **E0-01** `[Manual/Setup]` Eksekusi `ONBOARDING.md` di laptop masing-masing anggota (verifikasi Flutter SDK, Python 3.8+, PHP/MySQL lokal, serta aktivasi MCP/LSP lokal).
- [x] **E0-02** Kalibrasi final `.agents/rules/DESIGN.md` (pemetaan lengkap 52 swatch `UI/Colors.png`, tipografi `Inter`, komponen tombol/kartu identik, & blueprint layout baru Kasir/Barista serta Owner) dan baseline kontrak endpoint REST API CodeIgniter 4 ([BLUEPRINT_DATABASE.md](./BLUEPRINT_DATABASE.md)).

---

## 🧱 Epik 1: Fondasi Aplikasi & MVP Inti (*Foundational — Memblokir Epik 2+*)
> 🛡️ Mulai Epik 1–3, setiap item WAJIB masuk lewat `/feature-spec` (tautkan `(Issue #X)`) dan hanya dicentang `- [x]` setelah lulus `/review`.

- [x] **E1-S1** *(Blocking Prerequisite)* **[Covers: FR-01, FR-03, FR-08, FR-10, RULE-01, RULE-03]** — Inisialisasi proyek Flutter & backend REST API CodeIgniter 4, skema database MySQL inti (`member`, `member_token`, `produk`, `favorit`, `promo`, `pesanan`, `pesanan_item`, `ewallet`), plus seeder 11 menu awal, promo aktif, saldo E-Wallet simulasi, dan 3 akun demo (`Pelanggan`, `Kasir/Barista`, `Owner`).
- [x] **E1-S2** *(Depends: E1-S1)* **[Covers: FR-01, FR-02, RULE-01, RULE-02, RULE-03, RULE-08]** — **[Job 1]** Gerbang pembuka (`Splash`, `Welcome`) dan autentikasi satu pintu berbasis `role` (`Login`, `Register`, plus layar simulasi `Lupa Kata Sandi` & `Cek Email`) dengan penyimpanan token sesi lokal.
- [x] **E1-S3** *(Depends: E1-S2)* **[Covers: FR-03, FR-04, RULE-01, RULE-02, RULE-09]** — **[Job 1]** Etalase `Home`, penjelajahan `Menu` multi-tab (`Baru`, `Coffee`, `Non Coffee`, `Snack`), fitur `Search` menu, serta halaman `Detail Produk` beserta kustomisasi (*Sugar Level*, *Ice Level*, *Size*) persis `UI/`.
- **🏁 Checkpoint Demo Epik 1:** Akun `Pelanggan`, `Kasir/Barista`, dan `Owner` dapat login dari satu halaman `Masuk` yang persis `UI/`; Pelanggan sudah bisa menjelajahi katalog menu asli dari MySQL, mencari produk, dan memilih kustomisasi minuman.

---

## 🛠️ Epik 2: Dapur Operasional (`Kasir/Barista` & `Owner`) & Mesin Transaksi (*Riskiest Path First*)

- [x] **E2-S1** `[P]` *(Depends: E1-S3)* **[Covers: FR-10, RULE-01, RULE-02, RULE-05]** — **[Job 3]** Ruang Kerja **Owner — Kelola Menu & Promo**: CRUD katalog produk (`Tambah/Ubah/Hapus` adaptasi materi `Pertemuan 11–14`) serta manajemen aturan & aktivasi `Kode Promo Diskon 20%` dan `Voucher Cashback 30%`.
- [x] **E2-S2** `[P]` *(Depends: E1-S3)* **[Covers: FR-08, FR-09, RULE-01, RULE-02, RULE-07, RULE-08]** — **[Job 3]** Ruang Kerja **Kasir/Barista — Antrean & Kontrol Stok**: Daftar antrean pesanan masuk berdasarkan filter status (`Pickup` vs `Dine-in` Nomor Meja), detail racikan kustomisasi, pemajuan status 5 tahap, serta switch cepat ketersediaan menu `Tersedia / Habis`.
- [x] **E2-S3** `[P]` *(Depends: E1-S3)* **[Covers: FR-05, RULE-01, RULE-02, RULE-05, RULE-08, RULE-09]** — **[Job 2]** Mesin **Favorit, Keranjang, & Promo Ganda Pelanggan**: Tab `Favorit` (simpan resep kustomisasi & `+ Tambah lagi`), halaman `Kode Promo 20%`, halaman `Keranjang` (+ konfirmasi `Kosongkan Keranjang?`), serta layar *cross-selling* `Tambah Produk` (progress bar min. Rp60.000).
- [x] **E2-S4** *(Depends: E2-S2, E2-S3)* **[Covers: FR-06, RULE-04, RULE-05, RULE-06]** — **[Job 2 — Jalur Transaksi Paling Berisiko]** Alur **Checkout (`Pickup` / `Dine-in` Modal Keypad Nomor Meja) & Pembayaran E-Wallet**: Validasi promo non-stackable, pengecekan kecukupan & pemotongan saldo simulasi (`OVO`, `GoPay`, `DANA`, dll.), hingga pencatatan order baru `#A0124` di MySQL.
- **🏁 Checkpoint Demo Epik 2:** Owner dapat mengelola menu & promo nyata di MySQL, Barista dapat menandai menu `Habis` & memantau antrean masuk, dan Pelanggan dapat menyelesaikan checkout `Pickup`/`Dine-in` hingga saldo E-Wallet terpotong dan transaksi tersimpan.

---

## 🚀 Epik 3: Pelacakan Status, Ringkasan Owner, Profil, & Paket Panduan Tim

- [x] **E3-S1** `[P]` *(Depends: E2-S4)* **[Covers: FR-07, RULE-02, RULE-07, RULE-08, RULE-09]** — **[Job 2]** **Status Pesanan 5 Tahap, Notifikasi, & Bantuan**: Pelacakan timeline 5 tahap (sinkronisasi update Barista + timer simulasi otomatis opsional), `Detail Pesanan`, halaman `Notifikasi`, dan halaman `Bantuan`.
- [x] **E3-S2** `[P]` *(Depends: E2-S4)* **[Covers: FR-07, RULE-01, RULE-02, RULE-08]** — **[Job 1]** **Riwayat, Profil, & Pengaturan Pelanggan**: Halaman `Riwayat Pesanan`, `Metode Pembayaran` (tampilan saldo E-Wallet), serta sub-layar `Pengaturan` (`Edit Profil` persisten ke DB, toggle notifikasi, plus layar simulasi `Foto Profil`, `Keamanan Akun`, `Bahasa`, `Privasi Akun`, `Tentang Aplikasi`).
- [x] **E3-S3** `[P]` *(Depends: E2-S4)* **[Covers: FR-11, RULE-01, RULE-02]** — **[Job 3]** **Dashboard Ringkasan Penjualan Owner**: Filter periode (`Hari ini`, `Minggu ini`, `Semua`), kartu KPI omzet & jumlah pesanan, daftar produk terlaris, dan daftar riwayat transaksi kafe.
- [x] **E3-S4** *(Depends: E3-S1, E3-S2, E3-S3)* **[Covers: FR-12, RULE-01, RULE-10]** — **Uji End-to-End 3 Peran, Penyusunan Paket `panduan-kelompok/` (Peta GitHub 3 Job, Step-by-Step, Penjelasan Kode di Luar Materi, & Simulasi Tanya-Jawab Dosen), & Rilis `/ship`**.
- **🏁 Checkpoint Demo Epik 3:** Seluruh layar Pelanggan 100% identik `UI/`, UI Kasir/Barista & Owner konsisten Design System, terintegrasi penuh ke CI4 + MySQL, dan paket panduan lengkap 3 Job siap dipakai presentasi & responsi dosen.

---

## 🛡️ Epik 4: Hardening, Verifikasi End-to-End, & Bugfix
> 🤖 Eksperimen Autonomous Closed-Loop: Setiap temuan audit dipecah menjadi tiket Level 3 terukur, dikerjakan di branch isolasi, diaudit 4-Tier Gate, dan digabungkan via PR Squash Merge ke `main`.

- [x] **E4-S1** (Issue #1) *(Audit Backend)* **[Covers: FR-05, FR-07, FR-08, FR-10, RULE-01, RULE-08]** — Hardening validasi input update CI4, pencegahan crash Foreign Key (`ON DELETE RESTRICT`) pada `ProdukController::hapus`, serta penjagaan status `Lunas` sebelum diproses Barista.
- [x] **E4-S2** (Issue #3) *(Audit State & Error Handling)* **[Covers: FR-03, FR-06, FR-07, RULE-04, RULE-06]** — Penanganan error terstruktur pada form Profil/Checkout/Barista/Owner, sinkronisasi ulang tab filter `MenuPage`, reset state `CartNotifier`, dan penjagaan batas waktu pembayaran.
- [x] **E4-S3** (Issue #5) *(Audit UI & Testing)* **[Covers: FR-03, FR-05, FR-09, FR-11, RULE-02]** — Kepatuhan penuh token `AppColors` (`DESIGN.md`), perbaikan edge-case layout `HomePage`, penambahan Empty/Error/Loading state UI, serta perluasan `flutter_test` unit & widget tests.
- [x] **E4-S4** (Issue #7) *(Verifikasi End-to-End)* **[Covers: FR-01..FR-11, RULE-01..RULE-10]** — Penambahan skrip verifikasi kontrak API & payload CI4, sinkronisasi kontrak `docs/api/openapi.json`, serta uji build & regresi penuh di `main`.

---

## 🤝 Execution Order & Parallel Team Strategy
1. **Fase Blocking (Kerja Bersama di Awal):** Seluruh tim menyelesaikan **Epik 0 (`E0-01`, `E0-02`)** dan **Epik 1 (`E1-S1` s.d. `E1-S3`)** lebih dulu agar skema MySQL, API Auth/Produk, Design System, dan navigasi dasar stabil.
2. **Fase Paralel (Setelah Epik 1 Hijau):** Item bertanda **`[P]`** di Epik 2 dan Epik 3 dikerjakan serempak oleh **3 anggota** pada branch fitur GitHub masing-masing:
   - **Anggota Job 1 (Enzi Naufal Faiz):** Mengawal Fondasi (`E1-S1`, `E1-S2`, `E1-S3`) lalu lanjut paralel ke Profil & Pengaturan (`E3-S2`).
   - **Anggota Job 2 (Eqy Priska Rahmadhani):** Fokus pada seluruh mesin transaksi Pelanggan secara paralel (`E2-S3` ➔ `E2-S4` ➔ `E3-S1`).
   - **Anggota Job 3 (Aditya Tri Prasetyo):** Fokus pada seluruh Dapur Operasional Kasir/Barista & Owner (`E2-S1`, `E2-S2`, `E3-S3`) tanpa bersinggungan file UI dengan Job 1 maupun Job 2.
3. **Aturan Centang:** Setiap story Epik 1–3 dikerjakan lewat `/feature-spec` (tautkan nomor Issue GitHub) dan hanya dicentang `- [x]` setelah lulus `/review` dan ter-merge ke `main`.
