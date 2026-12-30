# ONBOARDING TIM — Laksana Coffee (Epik 0 Bootstrap)

> **Selamat datang di tim pengembang Laksana Coffee!**  
> Ikuti panduan *copy-paste* di bawah ini secara berurutan di laptop masing-masing (**Job 1**, **Job 2**, **Job 3**) pada **Epik 0** sebelum mulai mengoding **Epik 1**.  
> **Rujukan Utama:** [PRD.md](./PRD.md) | [ROADMAP.md](./ROADMAP.md) | [.agents/rules/ARCHITECTURE.md](./.agents/rules/ARCHITECTURE.md) | [.agents/rules/DESIGN.md](./.agents/rules/DESIGN.md) | [.agents/rules/GIT_WORKFLOW.md](./.agents/rules/GIT_WORKFLOW.md)

---

## 1. Prasyarat Wajib: Runtime Python 3.8+ (0 `pip install`)
Seluruh skrip otomasi dan validasi FORGE (`classify_blast_radius.py`, `finish_lint.py`, `changelog_generator.py`, `validate_constitution.py`, dll.) ditulis menggunakan **Python Standard Library murni** — **tidak perlu menjalankan `pip install` apa pun**.

1. Cek apakah Python sudah terpasang di terminal:
   ```bash
   python --version
   ```
   *(Pastikan muncul `Python 3.8` atau lebih baru).*
2. Jika belum terpasang atau muncul pesan error Windows Store:
   - **Windows (PowerShell):**
     ```powershell
     winget install Python.Python.3.12
     ```
     *(Jika memasang lewat installer `.exe`, pastikan mencentang **"Add Python to PATH"**, lalu tutup dan buka ulang terminal).*
   - **macOS (Homebrew):**
     ```bash
     brew install python3
     ```

---

## 2. Aktivasi MCP Global dari `.agents/mcp_config.example.json`
> ⚠️ **Penting:** Google Antigravity **HANYA memuat konfigurasi MCP dari file global `~/.gemini/config/mcp_config.json`** *(atau konfigurasi profil MCP aktif jika kamu memakai wrapper berprofil terisolasi)* dan **TIDAK membaca langsung file MCP di dalam folder repositori proyek**.

1. Buka file template aman di repositori ini: [.agents/mcp_config.example.json](./.agents/mcp_config.example.json).
2. Buka (atau buat jika belum ada) file konfigurasi global di laptopmu:
   - Windows: `C:\Users\<NAMA_USER>\.gemini\config\mcp_config.json`
   - macOS/Linux: `~/.gemini/config/mcp_config.json`
3. Salin atau gabungkan isi `mcpServers` (`github`, `mysql`, `agent-lsp`) ke file global tersebut, lalu ganti placeholder berikut dengan kredensial lokalmu sendiri:
   - `<YOUR_GITHUB_PAT>` ➔ Personal Access Token GitHub akun pribadimu
   - `<YOUR_MYSQL_USER>` / `<YOUR_MYSQL_PASSWORD>` ➔ User & password MySQL lokal Laragon/XAMPP (biasanya `root` dan `""`)
   - `<YOUR_LOCAL_PROJECT_PATH>` ➔ Path absolut folder `projectPMO` di laptopmu
4. **Hukum Keamanan:** **DILARANG KERAS** menaruh token asli atau password ke dalam folder repositori Git (`.agents/mcp_config.json` sudah otomatis diblokir di [.gitignore](./.gitignore)).

---

## 3. Setup Backend Lokal: CodeIgniter 4 + MySQL (Laragon / XAMPP)
Proyek ini menggunakan profil **`academic`** dengan REST API **CodeIgniter 4** (PHP 8.1+) dan database **MySQL** (selaras dengan modul `materi/Pertemuan-11` dan referensi `PMO/`).

1. Pastikan **Laragon** atau **XAMPP** sudah terpasang dan jalankan service **Apache/Nginx** + **MySQL** (port `3306`).
2. Pastikan PHP CLI aktif di terminal (`php -v` minimal PHP `8.1+`) serta ekstensi `intl` dan `mysqli` aktif di `php.ini`.
3. Setelah skema database `laksana_coffee` tersedia pada **Epik 1 (`E1-S1`)**, impor file `.sql` ke MySQL (via phpMyAdmin / HeidiSQL / CLI) lalu jalankan server CI4 lokal:
   ```bash
   php spark serve
   ```
   *(Atau akses via virtual host Laragon/XAMPP sesuai konfigurasi `ApiUrl` di Flutter)*.

---

## 4. Setup Toolchain Mobile UI & Pengujian: Flutter SDK
Aplikasi mobile **Laksana Coffee** dibangun dengan **Flutter** (tanpa tool web Playwright/npm).

1. Periksa kesehatan instalasi Flutter & Android SDK di laptopmu:
   ```bash
   flutter doctor
   ```
2. Pastikan seluruh dependensi proyek terunduh saat folder `mobile/` / proyek Flutter diinisialisasi pada `E1-S1`:
   ```bash
   flutter pub get
   ```
3. **Standar Verifikasi Wajib Sebelum Commit/PR (`Pragmatic Testing`):**
   - **Static Analysis (Wajib 0 error & 0 warning):**
     ```bash
     flutter analyze
     ```
   - **Unit & Widget Test Alur Kritikal (`flutter_test`):**
     ```bash
     flutter test
     ```
4. **Kalibrasi Design System 1× di Epik 0 (`E0-02`):**
   - Sebelum Epik 1 dimulai, Lead/Ketua mengkalibrasi [.agents/rules/DESIGN.md](./.agents/rules/DESIGN.md) dari [UI/Colors.png](./UI/Colors.png) (`52 swatch`), tabel Design System PDF UTS, serta blueprint UI **Kasir/Barista** & **Owner**, lalu melakukan commit langsung ke `main` agar ketiga anggota langsung memakai token warna dan tipografi `Inter` yang seragam.

---

## 5. Identitas Git & Alur Kerja Harian 3 Job
1. **Pastikan Identitas Git Sendiri Aktif** (agar riwayat kontribusi di GitHub tercatat atas nama masing-masing saat diperiksa dosen):
   ```bash
   git config user.name "Nama Lengkap GitHub Kamu"
   git config user.email "email-github-kamu@example.com"
   ```
2. **Alur Kerja Epik 1–3:**
   - Ambil story milik Job-mu dari [ROADMAP.md](./ROADMAP.md).
   - Jalankan siklus `/feature-spec` ➔ `/design-review` *(buka branch `fitur/jobX-...`)* ➔ `/plan` ➔ `/tdd` ➔ `/execute` ➔ `/review`.
   - `git push` branch fitur secara bertahap dan buka **Pull Request** ke `main` (minta minimal **1 anggota tim lain** melakukan *Approve & Merge*).

---

## 6. Literasi *Review Sub-Agent* (0 Instalasi Tambahan)
Pada tiket yang menyentuh logika bisnis, database, endpoint API, atau mengubah **≥ 4 berkas** saat fase `/plan` dan `/review`, AI secara otomatis menjalankan peninjauan terstruktur khas profil **`academic`** bernama ***Pedagogy Review 3-Sumbu CS50*** (*Correctness, Simplicity, Readability*) dengan nada membimbing ala Kakak Senior untuk memastikan kode bebas bug, mudah dipahami mahasiswa, dan sesuai aturan `PRD.md`. Fitur ini berjalan murni di sisi AI tanpa perlu instalasi alat tambahan apa pun di laptop kalian.
