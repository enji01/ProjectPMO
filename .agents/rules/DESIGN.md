---
trigger: model_decision
description: "Load whenever designing UI layouts, styling CSS/Tailwind/Flutter themes, selecting color tokens, typography, spacing, running /prototype, auditing visual UI quality, or recording Design Decision Records (DDR) for Laksana Coffee."
---
<!-- forge_meta: version="3.7.3" forged_at="2026-12-31" project="Laksana Coffee" -->
# DESIGN CONSTITUTION: Laksana Coffee

> 🎨 **KONSTITUSI VISUAL TUNGGAL PROYEK (KHUSUS FRONTEND / FULLSTACK)**
> Dokumen ini adalah kembaran `.agents/rules/ARCHITECTURE.md` khusus ranah visual & interaksi. Seluruh perancangan di `/prototype`, penulisan komponen di `/execute`, dan verifikasi di `/review` **WAJIB** selaras dengan seluruh pilar di dokumen ini agar halaman **Pelanggan**, **Kasir/Barista**, dan **Owner** memiliki satu jiwa visual yang utuh (*Zero Frankenstein UI & Zero AI Slop*).

---

## 1. Creative North Star & Brand Tone
- **Karakter Visual:** *Warm Earthy Artisan Coffee* — hangat, bersih, rapi, bersahabat, dengan hierarki visual yang tenang sehingga foto minuman menjadi fokus utama.
- **Tema Tunggal Terkunci (`ThemeMode.light`):** Aplikasi menggunakan tema terang hangat sesuai tangkapan layar [UI/](../../UI/) (tidak memakai mode gelap terpisah).
- **Hukum Dual-Mode Mutlak (`RULE-02`):**
  1. **Sisi Pelanggan:** 100% tata letak, warna, teks label, ikon, radius, dan urutan layar **wajib identik** dengan folder [UI/](../../UI/) tanpa penyimpangan.
  2. **Sisi Kasir/Barista & Owner:** Wajib dibangun menggunakan **100% token warna, font `Inter`, radius, dan komponen yang sama persis** dari dokumen ini.

---

## 2. Pemetaan Lengkap 52 Swatch Warna (`UI/Colors.png`)
Seluruh 52 swatch dari [UI/Colors.png](../../UI/Colors.png) diekstrak secara eksak per piksel dan dikelompokkan ke dalam token `AppColors` Flutter berikut:

### A. Brand Core (3 Swatch)
| No | Hex | Token Flutter (`AppColors`) | Penggunaan |
| :-: | :--- | :--- | :--- |
| 1 | `#983E24` | `primary` | Tombol utama, header banner beranda, chip aktif, tombol `+`, indikator aktif |
| 2 | `#F6F2E9` | `secondary` | Latar panel branding/informasi hangat, kartu info, promo ringan |
| 3 | `#A4836F` | `accent` | Aksen taupe pendukung, tautan ringan (`Daftar`, `Lupa kata sandi?`, `Lihat semua`) |

### B. Surface, Background, & Overlay (9 Swatch)
| No | Hex | Token Flutter (`AppColors`) | Penggunaan |
| :-: | :--- | :--- | :--- |
| 4 | `#FCFCFC` | `background` | Latar utama mayoritas halaman aplikasi |
| 5 | `#FFFFFF` | `surface` | Kartu konten, kolom input, bottom navigation bar |
| 6 | `#F2EEEA` | `surfaceSecondary` | Latar search field, wadah ikon kategori, stepper keranjang, tombol sekunder |
| 7 | `#F6F2E9` | `surfaceTertiary` | Permukaan bernuansa krem merek (sama dengan `secondary`) |
| 8 | `#F8F4EF` | `surfaceMuted` | Latar halaman pembuka, welcome screen, login, dan registrasi |
| 9 | `#251914` *(A=40% / `0x66251914`)* | `overlayBackdrop` | Lapisan peredup di belakang modal bottom sheet (`Nomor Meja · Dine-in`) |
| 10 | `#F7F5F3` | `surfaceSubtleWarm` | Latar kartu pendukung sangat lembut |
| 11 | `#F4EFEB` | `surfaceWarmTint` | Variasi latar kartu informasi ringan |
| 12 | `#F5EDE6` | `surfacePromoSoft` | Latar kartu banner promo/voucher |

### C. Text & Contrasts (9 Swatch)
| No | Hex | Token Flutter (`AppColors`) | Penggunaan |
| :-: | :--- | :--- | :--- |
| 13 | `#2D2927` | `textPrimary` | Judul halaman, nama produk, harga, label utama |
| 14 | `#70635D` | `textSecondary` | Subteks instruksi, rincian kustomisasi tersimpan |
| 15 | `#827A76` | `textTertiary` | Metadata pesanan, waktu, dan rincian pembayaran |
| 16 | `#8D8885` | `textMuted` | Placeholder input, deskripsi ringan, teks berprioritas rendah |
| 17 | `#FFFFFF` | `textInverse` | Teks putih di atas tombol primary `#983E24` dan header gelap |
| 18 | `#A4836F` | `textLink` | Tautan aksi teks sekunder |
| 19 | `#322725` | `borderSelectedDark` | Border gelap pilihan metode `Pickup` / `Dine-in` yang aktif |
| 20 | `#060605` | `textHighContrast` | Teks hitam pekat penekanan khusus |
| 21 | `#6E625B` | `textBodyWarm` | Teks isi bernuansa hangat |

### D. Buttons, Borders, Inputs, & Neutral Decor (13 Swatch)
| No | Hex | Token Flutter (`AppColors`) | Penggunaan |
| :-: | :--- | :--- | :--- |
| 22 | `#983E24` | `buttonPrimary` | Latar tombol aksi utama |
| 23 | `#F2EEEA` | `buttonSecondary` | Latar tombol pendamping / keypad nomor meja / tombol `Tutup` |
| 24 | `#D5D2C7` | `buttonDisabled` | Latar tombol nonaktif |
| 25 | `#E9E6E4` | `border` | Garis tepi kartu, chip unselected, dan panel |
| 26 | `#E9E6E4` | `divider` | Garis pemisah horizontal antarbagian |
| 27 | `#983E24` | `iconPrimary` | Ikon aksi atau ikon tab aktif |
| 28 | `#8D8885` | `iconSecondary` | Ikon pencarian, navigasi nonaktif, ikon pendukung |
| 29 | `#FFFFFF` | `inputBackground` | Latar kolom input formulir |
| 30 | `#E9E6E4` | `inputBorder` | Border kolom input formulir |
| 31 | `#C8C8C8` | `neutralIndicator` | Dot indikator carousel nonaktif & track switch nonaktif |
| 32 | `#827873` | `neutralIconMuted` | Ikon netral pendukung |
| 33 | `#D5C4B5` | `waveAccentSoft` | Gelombang dekorasi layar Welcome bagian tengah |
| 34 | `#DACBC1` | `waveAccentLight` | Aksen sudut dekoratif layar Welcome/Auth |

### E. Semantic, Status, & Voucher Highlights (13 Swatch)
| No | Hex | Token Flutter (`AppColors`) | Penggunaan |
| :-: | :--- | :--- | :--- |
| 35 | `#2DBE59` | `success` | Status berhasil, ceklis sukses, switch aktif/status selesai |
| 36 | `#E9A23B` | `warning` | Peringatan ringan & penanda bintang rating |
| 37 | `#D94B4B` | `error` | Kesalahan validasi, saldo kurang, aksi hapus / stok `Habis` |
| 38 | `#3986D7` | `info` | Informasi netral |
| 39 | `#28743B` | `badgeGreenText` | Teks badge hijau tua |
| 40 | `#3BB54A` | `badgeNew` | Latar badge `"New"` & status aktif hijau |
| 41 | `#20643C` | `voucherActiveText` | Teks hijau gelap penanda voucher aktif |
| 42 | `#EAF6ED` | `successSurface` | Latar lingkaran hijau lembut pada halaman `Pembayaran berhasil` |
| 43 | `#C0572A` | `voucherHighlight` | Teks penekanan countdown & kekurangan minimum voucher |
| 44 | `#FFF3EE` | `voucherAlertBg` | Latar banner peringatan minimum voucher & status `Sedang dibuat` |
| 45 | `#F0C9B8` | `voucherTrackBorder` | Divider bernuansa voucher & latar track progress bar |
| 46 | `#83520F` | `statusProcessText` | Teks badge status `Diproses` / `Sedang dibuat` |
| 47 | `#FFF2D9` | `statusProcessBg` | Latar badge pill status `Diproses` / `Sedang dibuat` |

### F. E-Wallet Brand Accents (5 Swatch)
| No | Hex | Token Flutter (`AppColors`) | Penggunaan |
| :-: | :--- | :--- | :--- |
| 48 | `#4B2D83` | `walletOvo` | Badge logo **OVO** |
| 49 | `#00AED6` | `walletGopay` | Badge logo **GoPay / GoPay Later** |
| 50 | `#EE4D2D` | `walletShopeePay` | Badge logo **ShopeePay** |
| 51 | `#118EEA` | `walletDana` | Badge logo **DANA** |
| 52 | `#2B6CB0` | `walletJenius` | Badge logo **Jenius Pay** |

---

## 3. Skala Tipografi (`Inter` via `google_fonts`)
Seluruh teks menggunakan `GoogleFonts.interTextTheme()`:
- **Heading Utama:** `24px`, `FontWeight.w700` (Bold), tinggi baris `1.2` (`"Senang bertemu lagi"`).
- **Heading / Sapaan:** `22px`, `FontWeight.w700`, tinggi baris `1.2` (`"Buat akunmu"`, `"Selamat datang!"`, `"Meja Barista"`, `"Dashboard Owner"`).
- **Heading Status / Countdown:** `20px`, `FontWeight.w700`, tinggi baris `1.2` (`"Menunggu pembayaran"`, `"03:26"`).
- **Judul Produk Detail:** `22px` / `18px`, `FontWeight.w400`–`w700`.
- **Judul Halaman AppBar:** `16px`, `FontWeight.w700` (`Keranjang`, `Checkout`, `Status Pesanan`, `Kelola Menu`).
- **Subheading Bagian:** `13–14px`, `FontWeight.w700` (`Menu`, `Promo`, `Menu Baru!`, `Ringkasan Penjualan`).
- **Nama Produk / Label Card:** `12px`, `FontWeight.w700`.
- **Body / Input Form / Harga:** `12–13px`, `FontWeight.w400`.
- **Tombol Utama:** `14px`, `FontWeight.w600` (SemiBold).
- **Label Form / Link Kecil:** `11px`, `FontWeight.w600`.
- **Caption / Komposisi:** `10–11px`, `FontWeight.w400`.
- **Navigasi Bawah / Microcopy / Badge:** `8–10px`, `FontWeight.w400`–`w700`.

---

## 4. Anatomi Komponen UI Bersama (Pelanggan, Barista, & Owner)
1. **Primary Pill Button:** Latar `#983E24`, teks `#FFFFFF` (`14px SemiBold`), `BorderRadius.circular(999)`, tinggi `50px` (aksi transaksi penuh) atau `40px` (compact button `"Tambah lagi"` / `"Tambah ke Keranjang"`).
2. **Outlined / Secondary Pill Button:** Latar `#FFFFFF` (border `#E9E6E4`) atau `#F2EEEA`, teks `#983E24` / `#2D2927`, `BorderRadius.circular(999)`.
3. **Input Field & Search Field:** `BorderRadius.circular(12)`, tinggi `48–52px` (input putih border `#E9E6E4`) atau `42px` (search latar `#F2EEEA` tanpa border tegas).
4. **Filter / Choice Chips:** Tinggi `30px`, `BorderRadius.circular(999)`, jarak antarchip `8px`. Aktif: latar `#983E24` teks `#FFFFFF`; tidak aktif: latar `#FFFFFF` border `#E9E6E4` teks `#2D2927`.
5. **Summary / Info Card:** Latar `#FFFFFF` (atau `#F6F2E9` untuk banner info), border `1px #E9E6E4`, `BorderRadius.circular(12)`, padding `12–14px`.
6. **App Header:** Tinggi `52px`, padding horizontal `20px`, tombol kembali pill/ikon kiri, judul tengah/kiri `Inter 16 Bold`.
7. **Bottom Navigation:** Tinggi `68px`, latar `#FFFFFF`, border atas tipis `#E9E6E4`, ikon `20x20` + label `9px`. Item aktif memakai `#983E24`, nonaktif `#8D8885`.
8. **Status Badge Pill:** `BorderRadius.circular(999)`, padding horizontal `10px` vertikal `4px`:
   - `Pesanan diterima` / `Dikonfirmasi`: latar `#F6F2E9`, teks `#983E24`.
   - `Sedang dibuat` / `Diproses`: latar `#FFF2D9`, teks `#83520F`.
   - `Siap diambil` / `Selesai` / `Tersedia`: latar `#EAF6ED`, teks `#20643C`.
   - `Habis` / `Saldo Kurang`: latar `#FFF3EE`, teks `#D94B4B`.

---

## 5. Blueprint Layout Detail UI Baru: **Kasir/Barista** & **Owner**
*(100% mewarisi token & komponen di Bagian 2–4 agar identik dengan UI Pelanggan)*

### A. Ruang Kerja **Kasir / Barista** (`Bottom Nav 3 Tab: Antrean | Stok | Profil`)

#### 1. `BaristaQueuePage` (Tab `Antrean`)
```text
+----------------------------------------------------+
| [Header Terracotta #983E24 - gaya persis Home]     |
| Meja Barista                          [Refresh]    |
| Pantau dan proses pesanan masuk secara real-time.  |
+----------------------------------------------------+
| [Semua] [Diterima] [Dikonfirmasi] [Dibuat] [Siap]  |  <- Filter Chips tinggi 30, pill
+----------------------------------------------------+
| +------------------------------------------------+ |
| | Pesanan #A0124               [Sedang dibuat]   | |  <- Badge #FFF2D9/#83520F
| | Pickup • Ambil di counter   | 02 Okt, 09:45    | |  <- atau "Dine-in • Meja 04"
| | ---------------------------------------------- | |
| | • 1x Caramel Machiato (Normal Sugar, Less Ice) | |
| | • 1x Butterscoth Sea Salt (Less Sugar, Reg)    | |
| | ---------------------------------------------- | |
| | Total: Rp 50.000   [Detail]   [Siap Diambil >] | |  <- Compact Pill #983E24
| +------------------------------------------------+ |
| ...                                                |
+----------------------------------------------------+
|   [Antrean]          [Stok]           [Profil]     |  <- Bottom Nav 68px putih
+----------------------------------------------------+
```

#### 2. `BaristaOrderDetailPage` (Detail Antrean & Stepper 5 Tahap)
* **Layout:** Menggunakan struktur persis `Status Pesanan` + `Detail Pesanan` milik Pelanggan (`App Header < Detail Pesanan`, kartu info `#A0124` + badge cara menikmati `Pickup` / `Dine-in • Meja XX`, timeline 5 tahap vertikal di sebelah kiri, daftar item + takaran *Sugar/Ice/Size* lengkap).
* **Bottom Action Bar:** 1 tombol *Primary Pill* (`#983E24`, tinggi `50px`) yang teksnya otomatis menyesuaikan langkah berikutnya (`"Konfirmasi Pesanan"` ➔ `"Mulai Racik"` ➔ `"Tandai Siap Diambil"` ➔ `"Selesaikan Pesanan"`).

#### 3. `BaristaStockPage` (Tab `Stok`)
* **Layout:** Identik dengan halaman `Menu` Pelanggan (`AppBar "Ketersediaan Menu"`, `Search Field` `#F2EEEA`, `Filter Chips`: `Semua | Coffee | Non Coffee | Snack`).
* **Baris Item (`product list row`):** Foto kiri `56x56 radius 8`, nama produk (`12 Bold`) + deskripsi + badge status kecil (`Tersedia` `#EAF6ED` atau `Habis` `#FFF3EE`) di tengah, dan **`Switch` gaya Pengaturan Notifikasi (`07`)** di kanan untuk mengubah `is_tersedia` ke MySQL secara instan.

---

### B. Ruang Kerja **Owner** (`Bottom Nav 4 Tab: Ringkasan | Menu | Promo | Profil`)

#### 1. `OwnerDashboardPage` (Tab `Ringkasan`)
```text
+----------------------------------------------------+
| [Header Terracotta #983E24 - gaya persis Home]     |
| Dashboard Owner                       [Refresh]    |
| Pantau omzet dan performa Laksana Coffee.          |
+----------------------------------------------------+
| [Hari ini]  [Minggu ini]  [Semua]                  |  <- Filter Chips periode
+----------------------------------------------------+
| +----------------------+  +----------------------+ |
| | Total Omzet          |  | Total Pesanan        | |  <- Card putih border #E9E6E4
| | Rp 1.250.000         |  | 28 Transaksi         | |     radius 12, aksen #983E24
| +----------------------+  +----------------------+ |
| +----------------------+  +----------------------+ |
| | Pesanan Aktif        |  | Menu Terlaris        | |
| | 3 Diproses           |  | Caramel Machiato     | |
| +----------------------+  +----------------------+ |
|                                                    |
| Menu Terlaris                                      |  <- Subheading 14 Bold
| [Foto] Caramel Machiato     18 terjual • Rp450.000 |  <- product list row
| [Foto] Dipsy                12 terjual • Rp276.000 |
|                                                    |
| Transaksi Terbaru                                  |
| [Order #A0124 • Lunas OVO]  Rp75.000  [Selesai]    |  <- gaya kartu Riwayat Pesanan
+----------------------------------------------------+
|  [Ringkasan]    [Menu]      [Promo]     [Profil]   |  <- Bottom Nav 68px putih
+----------------------------------------------------+
```

#### 2. `OwnerMenuListPage` & `OwnerMenuFormPage` (Tab `Menu` — CRUD Produk)
* **List:** Memakai `Search Field` + `Filter Chips` (`Semua`, `Coffee`, `Non Coffee`, `Snack`), setiap baris produk memiliki ikon edit (pensil `#983E24`) dan hapus (tempat sampah `#D94B4B`), plus tombol *floating/bottom pill* `+ Tambah Menu` (`#983E24`).
* **Form (`OwnerMenuFormPage`):** Memakai komponen `Input Field` (`radius 12`, border `#E9E6E4`, label `Inter 11 SemiBold` di atas kotak — persis form `Buat akunmu` di `01`): Nama Menu, Kode Produk, Kategori (chip pilihan `Coffee` / `Non Coffee` / `Snack`), Harga (numerik), Komposisi/Deskripsi, Switch `Menu Baru ("New")`, Switch `Tersedia`, dan tombol *Primary Pill* `Simpan Menu`.

#### 3. `OwnerPromoListPage` & `OwnerPromoFormPage` (Tab `Promo`)
* **List:** Daftar kartu bergaya `Voucher Card` (`radius 12`, border `#E9E6E4` / `#F0C9B8`) menampilkan kode promo (`LAKSANA20`, `CASHBACK30`), tipe (`Diskon 20%` / `Cashback 30%`), syarat minimum, masa berlaku, dan switch `Aktif / Nonaktif`.
* **Form:** Input Kode Promo, Judul, Tipe Promo (`Diskon Persen` / `Cashback Persen`), Nilai Persen, Maksimal Potongan, Minimal Belanja, Tanggal Berlaku, dan tombol *Primary Pill* `Simpan Promo`.

#### 4. `StaffProfilePage` (Tab `Profil` untuk Barista & Owner)
* Memakai tata letak **100% identik** layar `Profil` Pelanggan (`07`): `Profile Card` (Avatar lingkaran `#F2EEEA`, Nama staf, Email & Role badge), menu informasi akun/bantuan, dan tombol *Primary Pill* `#983E24` `Keluar`.

---

## 6. Spacing, Radius, & Layout Metrics
- **Horizontal Page Padding:** `20px` standar di semua halaman.
- **Card Padding:** `12px`–`15px`; jarak antar-kartu vertikal `12px`.
- **Radius Standar:** `12px` (kartu, input, search), `18px` (promo banner beranda), `999px` (tombol utama, chip filter, badge status, stepper keranjang).

---

## 7. Protokol Perubahan Desain (Design Decision Records / DDR)
Jika di tengah pengembangan tim menyepakati perubahan besar pada palet warna, pasangan font, atau anatomi komponen inti, AI dan UI Lead **WAJIB** mencatatnya sebagai entri DDR di bawah ini.

<!-- DDR_LOG_START -->
### [DDR-2026-12-31]: Kalibrasi Penuh 52 Swatch Colors.png & Blueprint UI Kasir/Barista + Owner (E0-02)
- **Status:** Disahkan
- **Alasan Perubahan:** Melengkapi fondasi Design System dengan pemetaan eksak 52 swatch dari `UI/Colors.png` (menutup `OQ-02`) serta menyediakan wireframe teks detail agar halaman baru Kasir/Barista dan Owner seragam 100% dengan UI Pelanggan.
- **Keputusan Token / Aturan Baru:** Seluruh 52 hex warna resmi dipetakan ke token `AppColors` (termasuk 5 warna E-Wallet, warna overlay `#251914` alpha 40%, dan badge status), serta struktur layar `BaristaQueuePage`, `BaristaOrderDetailPage`, `BaristaStockPage`, `OwnerDashboardPage`, `OwnerMenuListPage`/`Form`, `OwnerPromoListPage`/`Form`, dan `StaffProfilePage` dikunci memakai komponen identik.
- **Komponen Terdampak:** `.agents/rules/DESIGN.md`, seluruh widget `lib/config/app_colors.dart`, `lib/ui/barista/`, dan `lib/ui/owner/`.
<!-- DDR_LOG_END -->
