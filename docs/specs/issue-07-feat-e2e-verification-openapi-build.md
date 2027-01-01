# [TECH SPEC] [FEAT/TEST] Issue #7: Verifikasi Kontrak End-to-End API-Flutter, OpenAPI Spec, & Build APK Sanity
- **Target GitHub Issue:** #7
- **Branch Terkait:** feat/issue-7-e2e-verification-openapi-build
- **Traceability (`PRD.md`):** [Covers: FR-01..FR-11, RULE-01..RULE-10]
- **Arsip Permanen:** `docs/specs/issue-07-feat-e2e-verification-openapi-build.md`

---

## 1. Masalah & Target Verifikasi
1. Menyelaraskan enum `FavoritController::ubah()` agar persis dengan kolom ENUM pada tabel `favorit` (`Normal`/`Less`/`No Sugar`, `Normal Ice`/`Less Ice`/`No Ice`, `Regular`/`Large`) di `db_laksana_coffee.sql`.
2. Menyediakan kontrak resmi `docs/api/openapi.json` untuk seluruh modul API (Auth, Katalog, Profil, Favorit, Promo, E-Wallet, Pesanan, Barista, Owner).
3. Menyediakan skrip verifikasi otomatis `backend/tests/verify_api_contracts.php` untuk memeriksa kecocokan 100% URL Flutter (`ApiUrl`) terhadap `Routes.php`, struktur payload JSON controller vs model Dart, dan hash password kedua file SQL.
4. Menjalankan uji build sanity Flutter (`flutter build apk --debug`) serta regresi penuh `flutter analyze` & `flutter test`.

## 2. Pedagogy Review (3-Sumbu CS50)
- **Correctness:** Setiap endpoint Flutter dipastikan terdaftar di CI4 beserta metode HTTP (`GET`/`POST`/`PUT`/`DELETE`) dan penjagaan RBAC (`401`/`403`).
- **Design & Simplicity:** Skrip verifikasi memakai PHP standar murni tanpa dependensi eksternal agar bisa dijalankan kapan saja di Laragon/XAMPP.
- **Readability:** OpenAPI JSON dan skrip tes kontrak disusun per modul (Job 1, Job 2, Job 3).
