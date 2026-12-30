---
trigger: model_decision
description: "Load whenever designing features, modifying core/database/auth/API/state architecture, checking system actors or third-party integrations, or recording Architecture Decision Records (ADR) for Laksana Coffee."
---
<!-- forge_meta: version="3.7.3" forged_at="2026-12-31" project="Laksana Coffee" -->
# ARCHITECTURE BLUEPRINT: Laksana Coffee

> Dokumen ini memetakan rancangan makro sistem. Seluruh tiket dan fitur yang digarap melalui `/feature-spec` wajib berkiblat pada fondasi arsitektur di dokumen ini.

## 1. Peta Aktor & Peran (Role-Based Access)
1) Pelanggan (pelanggan): login/register satu pintu, jelajah menu, kustomisasi, favorit, keranjang, checkout Pickup/Dine-in, bayar E-Wallet, lacak status 5 tahap, kelola profil. 2) Kasir/Barista (barista): login akun seeder, pantau antrean masuk, majukan status 5 tahap, toggle stok Tersedia/Habis. 3) Owner (owner): login akun seeder, CRUD katalog menu & promo, pantau ringkasan omzet & menu terlaris. 4) System: validasi token, promo non-stackable, saldo E-Wallet, & timer simulasi status opsional.

## 2. Desain Sistem & Infrastruktur
- **Pendekatan Arsitektur:** Monolith terpisah Frontend Flutter Mobile dan Backend REST API CodeIgniter 4 + MySQL. Mengadopsi standar akademik (ZPD Guard): struktur kode konkret linear, pemisahan jelas antar 3 Job (Job 1 Etalase/Auth/Profil, Job 2 Mesin Transaksi Pelanggan, Job 3 Dapur Kasir/Barista & Owner), serta penanda wajib untuk setiap kode di luar materi kuliah.
- **Pola Komunikasi (FE/BE):** Frontend Flutter hanya berkomunikasi dengan backend CodeIgniter 4 melalui REST API JSON (pola ApiUrl, Api helper, dan Bloc per modul + ChangeNotifier ringan untuk state UI keranjang/sesi). Backend CI4 memegang seluruh logika persistensi MySQL, validasi role, kalkulasi promo server-side, dan pemotongan saldo simulasi.

## 3. Lapisan Keamanan & Autentikasi
Autentikasi satu pintu via halaman Login UI Pelanggan menggunakan email & kata sandi dengan verifikasi password_hash di server, menghasilkan auth_key pada tabel member_token yang disimpan di shared_preferences (UserInfo). Setiap endpoint Barista dan Owner memeriksa role akun pada header Authorization token di backend CI4.

## 4. Penanganan Celah Bisnis & Edge Cases
1) Sumber Data (1A): Full REST API CI4 + MySQL. 2) Status 5 Tahap (2A + Barista): Digerakkan aksi Kasir/Barista via API dengan dukungan mode timer simulasi otomatis opsional. 3) Promo & E-Wallet (3A): Promo non-stackable (Diskon 20% potong subtotal ATAU Cashback 30% min. Rp60.000 tanpa potong total); semua E-Wallet bersaldo cukup (OVO, GoPay, DANA) aktif bayar & potong saldo. 4) Batas Simulasi (4A): Edit Profil, Favorit, Toggle Notifikasi, & Stok tersimpan ke MySQL; Lupa Sandi/Cek Email, Unggah Foto, & Bahasa tetap layar simulasi UI. 5) Navigasi & Dapur: Tab Pesanan ke Riwayat (Opsi P1), Barista fokus antrean+stok (D1-A), akun staf via seeder (D2-A), pembagian 3 Job Model J2.

*(Catatan Sumber Kebenaran Bisnis: Rincian lengkap aturan bisnis `RULE-N`, kamus istilah `Glossary`, `User Journeys (UJ-N)`, batas `Non-Goals`, dan log revisi bisnis `BDR` hidup di berkas **`PRD.md`** di root proyek—dokumen ini fokus pada arsitektur teknis & ADR.)*

## 5. Integrasi Eksternal & Layanan Pihak Ketiga
Lingkungan lokal mahasiswa: Flutter SDK + Android Emulator/Perangkat Fisik, Laragon/XAMPP (Apache/Nginx + PHP 8.1+ + MySQL 8), serta MCP lokal (Agent-LSP, MCP GitHub, MCP MySQL). Tanpa payment gateway eksternal, SMTP email, atau server upload cloud.

## 6. Protokol Perubahan Arsitektur (Architecture Decision Records / ADR)
Dokumen ini bukan artefak statis mati. Jika dalam perjalanan pengembangan terjadi perubahan arsitektur fundamental (misal penggantian library/framework, perubahan pola state management, migrasi autentikasi, atau penambahan integrasi infrastruktur baru), tim dan AI **WAJIB** mencatatnya dalam bentuk ADR di bagian bawah dokumen ini.

AI dan Developer **DILARANG KERAS** merombak arsitektur sistem secara diam-diam tanpa mencatat riwayat keputusan ADR!

### Format Entri ADR:
Setiap keputusan arsitektur baru dicatat secara berurutan kronologis menggunakan format baku:

```markdown
### [ADR-YYYY-MM-DD]: <Judul Keputusan Singkat>
- **Status:** [Disahkan / Digantikan]
- **Konteks & Masalah:** <Mengapa perubahan ini diperlukan?>
- **Pilihan yang Dipertimbangkan:** <Daftar opsi yang dievaluasi beserta trade-off-nya>
- **Keputusan:** <Solusi yang dipilih dan disahkan oleh Tech Lead>
- **Konsekuensi & Dampak:** <Dampak positif, harga teknis/trade-off, dan area berkas yang terdampak>
```

<!-- ADR_LOG_START -->
<!-- Catatan: Entri ADR baru ditambahkan tepat di bawah baris ini oleh tim saat evolusi sistem berlangsung. -->
<!-- ADR_LOG_END -->

