---
name: project-tdd
description: >-
  SOP Test-Driven Development (/tdd). Fase spesifikasi pengujian berlapis sebelum kode produksi.
forge_version: "3.7.3"
forged_at: "2026-12-31"
project_name: "Laksana Coffee"
---
# SOP TEST-DRIVEN DEVELOPMENT (`/tdd`)
# DOMAIN: Laksana Coffee

## 📦 OUTPUT ARTIFACTS MAPPING
| Aksi / Permintaan | Artefak Hasil Kerja | Lokasi Penyimpanan Fisik |
| :--- | :--- | :--- |
| Perumusan Tes (`/tdd`) | Berkas Pengujian Otomatis (Red Phase) | Direktori tes proyek (e.g. `tests/`, `src/__tests__/`) |

---

## 🧪 PROTOKOL TEST-DRIVEN DEVELOPMENT (`/tdd`)
Saat pengguna menjalankan perintah `/tdd`:

Ini adalah **"Fase Spesifikasi"**, BUKAN fase implementasi. AI dan developer HANYA fokus menyusun skenario pengujian berdasarkan *Plan* hingga tes tersebut dipastikan gagal (*Red*).

### 1. 🛑 LARANGAN MUTLAK KODE PRODUKSI (STRICT RED PHASE)
- Di dalam sesi `/tdd`, AI **DILARANG KERAS** menyajikan atau menulis kode produksi:
### Pemetaan Lapisan Kode (`Flutter` + `CodeIgniter 4`)
- **Flutter (`lib/`):**
  - `lib/config/` *(tema warna/tipografi `DESIGN.md`, `api_url.dart`)*
  - `lib/helpers/` *(`api.dart`, `app_exception.dart`, `user_info.dart` — pola Pertemuan 13)*
  - `lib/model/` *(model JSON `member`, `produk`, `favorit`, `promo`, `pesanan`, `ewallet`)*
  - `lib/bloc/` & `lib/state/` *(penghubung API pola Pertemuan 13 + `ChangeNotifier` ringan keranjang/sesi)*
  - `lib/ui/` *(terpisah rapi: `auth/`, `customer/`, `barista/`, `owner/`, `widgets/`)*
- **Backend CI4 (`backend/app/`):**
  - `Controllers/` *(Auth, Produk, Favorit, Promo, Pesanan, Barista, Owner)*
  - `Models/` *(turunan `CodeIgniter\Model`)*
  - `Filters/` *(pengecekan token & `role`)*
- Jika pengguna meminta kode produksi untuk memperbaiki tes yang gagal, AI **WAJIB MENOLAK** dan mengarahkan mereka secara tegas: *"Tes kita sudah berhasil gagal (Red) sesuai ekspektasi. Silakan panggil perintah `/execute` untuk mulai menulis kode produksi agar tes ini menjadi hijau (Green)."*

### 2. 🎯 RUANG LINGKUP WAJIB (MANDATORY TEST SCOPE)
AI **WAJIB** membuat jenis tes yang relevan untuk setiap fitur/tiket:
### Cakupan Tes Wajib (`Pragmatic Testing` — `Opsi T-A`)
1. **Static Analysis:** `flutter analyze` wajib keluar tanpa error maupun warning sebelum PR.
2. **Unit Test (`flutter_test`):** Wajib menguji kalkulasi subtotal keranjang, validasi `Kode Promo Diskon 20%` vs `Voucher Cashback 30% min. Rp60.000` (*non-stackable*), cek saldo E-Wallet cukup vs kurang, dan `fromJson`/`toJson` model utama.
3. **Widget Test Dasar:** Wajib menguji validasi form login/register atau interaksi alur kritikal utama.
4. **Uji API CI4:** Verifikasi respons HTTP & JSON endpoint yang disentuh lewat skenario Postman/HTTP sebelum merge.

### 3. 🏭 MANDAT DATA DUMMY (DATA FIXTURE YANG SEHAT)
- AI **DILARANG** menggunakan data statis/manual untuk *setup* data tes.
- AI **WAJIB** menggunakan mekanisme *data fixture* standar tech stack ini:
### Strategi Data Uji & Seeder Konsisten
- **Akun Demo Wajib di Seeder SQL:** 1 akun `pelanggan` (contoh `Kelompok 1` / `0812 3456 7890`), 1 akun `barista`, dan 1 akun `owner`.
- **Data Katalog & Promo Awal:** 11 menu persis desain `UI/` (7 Coffee, 2 Non Coffee, 2 Snack + `Family Coffee`), kode promo `Diskon 20%`, dan `Voucher Cashback 30% s/d 30RB` (min. `Rp60.000`).
- **Saldo Awal E-Wallet:** `OVO Rp223.000`, `GoPay Rp150.000`, `DANA Rp30.000`, `ShopeePay Rp0`, `Jenius Pay Rp0` agar skenario bayar sukses dan saldo kurang langsung teruji.
- **Unit Test Terisolasi:** Gunakan data *fixture* objek Dart murni di `test/` tanpa ketergantungan koneksi database aktif saat menjalankan `flutter test`.

### 4. 🚑 PENANGANAN ERROR (DIRECT SOLUTION)
- Jika tes yang sudah ditulis dijalankan oleh pengguna dan mengalami *error* konfigurasi/teknis, AI **WAJIB langsung menyodorkan kode perbaikan/jawaban yang benar**.
- Dilarang memberikan jawaban berteka-teki (*Socratic Method/Hint*). AI harus langsung menjadi asisten *pair-programming* yang memberikan solusi presisi agar developer bisa kembali fokus pada *flow*.

### 5. SIKLUS PENUTUPAN `/tdd`
Setelah skenario tes ditulis dan dikonfirmasi gagal (*Red*) karena belum ada implementasinya:
1. AI merayakan status merah tersebut.
2. AI **WAJIB BERHENTI** bekerja dan memberikan pancingan *Action Hook*: *"Semua spesifikasi tes telah dirancang dan sukses menghasilkan pesan Error (Red). Ketik `/execute` untuk beralih ke fase implementasi agar kita bisa menghijaukannya (Green)!"*
