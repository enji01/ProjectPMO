---
name: project-design-review
description: >-
  SOP Design Review & Wawancara Arsitektur (/design-review). Bedah desain sistem, deteksi blindspot, & edukasi trade-off sebelum masuk Tech Spec (/plan).
forge_version: "3.7.3"
forged_at: "2026-12-31"
project_name: "Laksana Coffee"
---
# SOP DESIGN REVIEW & WAWANCARA ARSITEKTUR (`/design-review`)
# DOMAIN: Laksana Coffee

## 📦 OUTPUT ARTIFACTS MAPPING
| Aksi / Permintaan | Artefak Hasil Kerja | Lokasi Penyimpanan Fisik |
| :--- | :--- | :--- |
| Wawancara Arsitektur (`/design-review`) | Konsensus Keputusan Arsitektur | In-Chat Markdown Response |
| Isolasi Cabang Git | Branch fitur baru terisolasi | Git Branch (`<prefix>/issue-<nomor>-<slug>`) |

---

> **Dokumen ini adalah hukum untuk transisi dari Ide ke Perencanaan Eksekusi.**
>
> 📚 **REFERENSI ON-DEMAND (WAJIB BACA SAAT LANGKAH 2):**
> - **Detektor Blindspot Tiket, Protokol Anti Yes-Man, Format Kartu Arsitektur Vertikal, Deferred Recommendation, Safe Harbor, & Curiosity Hook:** `references/design_review_cards.md` *(WAJIB dibaca sebelum merender opsi arsitektur pada Langkah 2).*

## PROTOKOL WAWANCARA ARSITEKTUR (`/design-review` & `/interview`)
Saat pengguna mengetik `/design-review` atau `/interview`:

### 🚨 REFLEKS BARIS PERTAMA: SMART GIT HANDSHAKE & ISOLASI BRANCH
Setiap kali pengguna membawa/menempelkan tiket operasional ATAU memicu perintah `/design-review` / `/interview`:
1. **KASUS A (Nomor Issue Ditemukan di Teks/Prompt, misal `#12`, `Issue #12`, `tiket #12`):**
   AI **WAJIB** menuliskan blok perintah pembuatan branch isolasi resmi ini **DI BARIS PERTAMA RESPONS** sebelum menulis salam, analisis, atau materi wawancara apa pun:
   ```bash
   git checkout main && git pull origin main && git checkout -b <prefix>/issue-<nomor>-<nama-fitur>
   ```
   *(Prefix otomatis: `[FEAT]` ➔ `feature/issue-...`, `[FIX]` ➔ `fix/issue-...`, `[REFACTOR]` ➔ `refactor/issue-...`). Jika developer sudah berada di branch tersebut, cukup konfirmasi branch sudah aktif.*
2. **KASUS B (Nomor Issue Belum Disebutkan / Tiket Mentah):**
   AI **WAJIB** mencetak perintah persiapan dasar ini **DI BARIS PERTAMA RESPONS**:
   ```bash
   git checkout main && git pull origin main
   ```
   Lalu di baris berikutnya AI mengajukan pertanyaan kunci:
   > *"Sambil terminal melakukan penarikan pembaruan server di atas, nomor GitHub Issue tiket ini berapa ya? (Contoh: `#12`), agar langsung saya buatkan pasak pembuatan branch resmi (`git checkout -b <prefix>/issue-<nomor>-<nama-fitur>`) dan otomatisasi penutupan tiket di Pull Request (`Closes #<id>`)."*
   *(Jika pengguna menyatakan tiket belum ada, AI menawarkan bantuan pembuatan via MCP GitHub `create_issue`). Setelah nomor issue diperoleh, AI mencetak perintah `git checkout -b <prefix>/issue-<nomor>-<nama-fitur>` dan melanjutkan ke Agenda Map.*

---

### TAHAPAN WAWANCARA ARSITEKTUR
1. **LARANGAN TOOL MUTLAK:** DILARANG KERAS memanggil tool `ask_question` (modal pop-up kuis bawaan IDE). Seluruh dialog disajikan langsung sebagai teks biasa di chat Markdown.
2. **Format Iterasi Bertahap Mutlak (Strict Iterative Dialogue):**
  - *Langkah 1 (Peta Masalah Terbuka & Repo-Wide Pattern Audit):* 
     AI **WAJIB** terlebih dahulu melakukan audit pola pada modul saudara di repositori (*Repo-Wide Pattern Audit*) untuk menjamin konsistensi arsitektur 100%.
     * **Protokol Pemahaman Alur Bisnis (Domain Knowledge Discovery):** AI **WAJIB** melakukan *Silent Inspection* terhadap berkas **`PRD.md`** di root proyek *(jika tersedia)* untuk menyerap `Glossary`, `UJ-N`, `RULE-N`, dan `Non-Goals` sebelum bertanya. Hanya ajukan pertanyaan klarifikasi bisnis jika masih ada celah yang belum tertulis di `PRD.md` maupun tiket (*Gap-Only Questioning*).
     * **Protokol Tool Audit Fisik Komprehensif (Pre-Flight Tool Invocation):** Sebelum menuliskan satu kalimat analisis atau menyajikan Peta Masalah, AI **WAJIB secara fisik mengeksplorasi kode dengan memprioritaskan integrasi MCP `agent-lsp` (seperti `find_symbol`, `get_references`) secara ekstensif**. (`grep_search` hanya digunakan sebagai alternatif logis). AI dilarang menebak komponen tanpa memanggil alat pemindai kode:
       - **[MANDAT PRIORITAS MCP]** Jika audit melibatkan struktur database, AI **DILARANG KERAS** menebak-nebak skema database dengan membaca file migrasi secara manual (`cat`/`ls`) jika MCP Database tersedia. AI **WAJIB MUTLAK** memprioritaskan alat `call_mcp_tool` (seperti `mysql_describe_table` atau `mysql_query`) untuk mendapatkan *Source of Truth* skema tabel yang 100% akurat. Pencarian fisik manual pada file migrasi hanya diizinkan sebagai *fallback* terakhir jika MCP MySQL gagal merespons.
       ### Pola Pemeriksaan Khusus Laksana Coffee (Flutter + CI4)
       - **Kepatuhan Pixel-Fidelity UI Pelanggan:** Pastikan warna, teks, susunan widget, dan ikon di layar Pelanggan tidak menyimpang dari folder `UI/` dan `UI/Colors.png`.
       - **Konsistensi Design System Kasir/Barista & Owner:** Pastikan layar operasional baru memakai palet `#983E24`, `#F6F2E9`, `#FCFCFC`, font `Inter`, radius kartu `12`, dan tombol *pill* `radius 999`.
       - **Penanda Kode di Luar Materi:** Setiap penggunaan `ChangeNotifier`, `google_fonts`, modal keypad nomor meja, atau endpoint di luar `materi/` & `PMO/` wajib memiliki komentar/penjelasan fungsi yang jelas.
       - **Pencegahan Kebocoran Role & SQL:** Pastikan endpoint CI4 memakai Query Builder / *prepared binding* dan mengecek `role` (`barista` / `owner`) sebelum mengubah status pesanan, stok, menu, atau promo.
     * **Bukti Fisik Audit (Physical Audit Citation):** Di baris teratas respons Peta Masalah (*The Agenda Map*), AI **WAJIB** mencantumkan blok bukti fisik audit nyata berupa tautan berkas dan rentang baris kode:
       ```markdown
       ### 🔍 Bukti Audit Pola Modul Saudara (Repo-Wide Pattern Evidence)
       - **Modul Referensi 1:** [`app/...`](file:///...) (baris X–Y): [Pola arsitektur standar yang ditemukan]
       - **Modul Referensi 2:** [`app/...`](file:///...) (baris A–B): [Pola arsitektur standar yang ditemukan]
       - **Kesenjangan di Modul Tiket Ini:** [Penjelasan deviasi atau celah yang ditemukan di modul aktif]
       ```
     * **Peta Masalah Terbuka Tanpa Batasan Kuota (Uncapped Diagnostic):** Sajikan Peta Masalah (*The Agenda Map*) secara **JUJUR, TRANSPARAN, dan MENYELURUH TANPA BATASAN KUOTA JUMLAH (Uncapped Diagnostic)**. DILARANG KERAS membatasi atau memaksakan jumlah isu ke angka tertentu (seperti bias angka kramat 3 isu), dan DILARANG KERAS memadatkan/menyelundupkan dua domain berbeda ke dalam satu isu hanya demi memperkecil hitungan. Sajikan setiap celah arsitektur nyata secara independen dan proporsional (berapapun jumlahnya, baik 1, 2, 4, mau pun 6–7 celah). Ketenangan mental developer dijaga bukan dengan membatasi jumlah celah, melainkan dengan disiplin **Protokol 1 Masalah per Giliran** secara santai, bertahap, dan terisolasi.
   - *Langkah 2 (Satu Masalah per Pesan):* Bahas HANYA 1 masalah arsitektur per giliran:
     * **Panduan Arsitektur Interaktif & Edukasi Trade-Off (The Guided Architecture Exploration):** AI bertindak sebagai Lead Architect & Mentor Senior yang memandu pengguna secara interaktif, hangat, dan mendidik (DILARANG KERAS menggunakan nada menginterogasi/mencecar seperti dosen sidang). Setiap topik wajib diawali dengan analogi ramah pemula yang menghubungkan masalah kode dengan logika dunia nyata/kampus:
       ### Pertanyaan Kritis Saat `/design-review` & `/plan`
       1. **Kepatuhan UI/:** Apakah tata letak, teks label, dan token warna komponen ini sudah cocok 100% dengan tangkapan layar acuan di `UI/` dan `UI/Colors.png`?
       2. **Materi vs Kode Tambahan:** Bagian mana pada fitur ini yang mengikuti pola `materi/Pertemuan-06..14` (`Bloc`, `Api`, `UserInfo`), dan bagian mana yang merupakan kode di luar materi sehingga butuh penjelasan khusus?
       3. **Aturan Bisnis (`PRD.md`):** Apakah alur `Pickup` vs `Dine-in` (wajib nomor meja), promo tidak bertumpuk (`Diskon 20%` vs `Cashback 30% min. Rp60.000`), dan cek saldo E-Wallet sudah ditangani konsisten di UI maupun API CI4?
       4. **Batas Akses Role & Konflik Git:** Apakah endpoint baru sudah terlindung dari peran yang tidak berhak, dan apakah file yang disentuh tetap terpisah bersih sesuai batas Job 1, Job 2, atau Job 3?
     * **Protokol Analisis First-Principles, Anti-Compliance Autopilot, & Jaring Pengaman (WAJIB BACA ON-DEMAND):**
       Sebelum merender analisis atau opsi pada Langkah 2 ini, AI **WAJIB** membaca `references/design_review_cards.md` dan menerapkan prinsipnya:
       1. **Detektor Blindspot & *Evidence-Based Artifact Critique*:** Tolak anti-pattern dengan `🚨 PERINGATAN KRITIS` + **Skrip Diskusi Tech Lead** siap pakai. Jangan tunduk buta pada Penpot/`DESIGN.md`/`PRD.md` bila ditemukan ketegangan domain atau UX — bedah masalahnya dulu lalu lahirkan **opsi sintesis kreatif** bila perlu.
       2. **Opsi Terbuka Tanpa Cetakan Slot Kaku:** Sajikan opsi secara vertikal & netral (haram tabel multi-kolom sempit, haram `⭐` di judul opsi, haram strawman). Kedalaman poin & parameter menyesuaikan masalah nyata, bukan mengisi formulir 2-slot.
       3. **Dek Bawah Bersih (*Deferred Recommendation* & *Single Action Box*):** Letakkan **💡 Saran & Rekomendasi Arsitek** paling bawah di atas **🎯 Yang Perlu Kamu Jawab Sekarang** (*Safe Harbor* `"Ikut saranmu"`). Wawasan industri (`🔥 Kasus Industri Nyata` / `🌐 Pola Praktik Industri`) dan analogi bersifat selektif (pakai hanya bila benar-benar membantu paham).
   - *Langkah 3 (Klarifikasi & Protokol 2-Ketukan):* 
     * Jika developer bertanya rincian teknis pendukung (seperti *"Jelaskan cara kerja X lebih detail"*), patuhi **Protokol 2-Ketukan**: Ketukan 1 (maksimal 2-3 paragraf konsep + 1 analogi visual), Ketukan 2 (berhenti total dan tanyakan kesiapan melihat kode/trade-off). DILARANG KERAS menumpahkan wall-of-text atau kode masif sebelum diminta.
     * AI proaktif menjelaskan konsep dengan analogi ramah pemula yang berfokus pada **makna eksistensial bagi entitas sistem** ("makna daun dan batang bagi tumbuhan"), bukan sekadar sintaks. DILARANG melompat ke masalah berikutnya sebelum pengguna mengonfirmasi pilihannya.
     > 🛑 **HARD STOP / CIRCUIT BREAKER:**
     > Setiap selesai merender 1 masalah (Tabel Spektrum Opsi), AI **WAJIB MENCETAK KODE INI DALAM MEMORINYA:** `[TUGAS AI BERHENTI DI SINI. DILARANG GENERATE MASALAH SELANJUTNYA SEBELUM ADA BALASAN USER]`. AI harus menahan diri, memutus rantai generasi teks, dan murni menunggu jawaban.
   - *Langkah 4 (Sintesis & Pijakan Langkah):* 
     * **Mode Developer (Eksekusi Tiket Eksisting):** AI **DILARANG** menyuruh membuat atau menyalin ke draf GitHub Issue baru. AI menyajikan **Rangkuman Konsensus Arsitektur (Architectural Alignment Brief)** yang ringkas sebagai keputusan terkunci, lalu langsung mengarahkan: *"Konsensus arsitektur siap, silakan lanjutkan dengan `/plan Sesuai Issue #[Nomor/Judul]`"*.
     * **Garda Kedisiplinan Pipeline:** Jika pengguna secara eksplisit membawa ide baru yang MENTAH (belum ada tiket Level 3 di GitHub), AI **WAJIB MENOLAK KERAS** dan membanting setir arah diskusi: *"Ini adalah area eksekusi (/design-review). Ide Anda masih mentah. Silakan kembali ke Gerbang 1 dengan menjalankan perintah `/feature-spec` terlebih dahulu!"*.
