# [TECH SPEC] [FIX] Issue #5: Kepatuhan Token AppColors, State Loading/Empty/Error Seragam, & Perluasan Widget Test
- **Target GitHub Issue:** #5
- **Branch Terkait:** fix/issue-5-ui-tokens-states-tests
- **Traceability (`PRD.md`):** [Covers: FR-03, FR-05, FR-09, FR-11, RULE-02]
- **Arsip Permanen:** `docs/specs/issue-05-fix-ui-tokens-states-tests.md`

---

## 1. Masalah yang Diperbaiki (Hasil Audit Fisik)
1. Masih terdapat 4 nilai `Color(0x...)` hardcoded di luar `app_colors.dart` (`login_page.dart`, `detail_produk_page.dart`, `home_page.dart`, `laksana_widgets.dart`).
2. `FutureBuilder` pada `MenuPage` (`_buildFavoritBody`), `RiwayatPesananPage`, `NotifikasiPage`, `TambahProdukPage`, `BaristaQueuePage`, `OwnerMenuListPage`, dan `OwnerPromoListPage` belum menangani `snapshot.hasError` (+ tombol ulangi) atau kondisi list kosong secara seragam.
3. `HomePage` tetap merender judul `Menu Baru!` ketika list kosong, dan memberi padding kiri+kanan ganda jika `menuBaru.length == 1`.
4. `DetailProdukPage` promo cards untuk `Dipsy` belum memberi umpan balik saat disentuh, dan cakupan unit/widget test belum menguji `Promo`, `Ewallet`, `FavoritItem`, `OwnerRingkasan`, serta komponen `LaksanaErrorState` / `KeranjangPage` empty state.

## 2. Kontrak Antarmuka & State
* **Komponen Bersama Baru (`laksana_widgets.dart`):**
  - `LaksanaErrorState(message, onRetry)`
  - `LaksanaEmptyState(message)`
* **5 State Wajib:** Loading (`CircularProgressIndicator`), Error (`LaksanaErrorState` + tombol `Coba lagi`), Empty (`LaksanaEmptyState`), Default/Success, Focus/Disabled.

## 3. Pedagogy Review (3-Sumbu CS50)
- **Correctness:** Semua layar berbasis API punya fallback visual saat server offline atau data kosong.
- **Design & Simplicity:** Duplikasi kartu error/empty di 7 halaman disatukan ke `LaksanaErrorState` & `LaksanaEmptyState`.
- **Readability:** Seluruh hex warna dikunci hanya di `AppColors` sesuai `DESIGN.md`.
