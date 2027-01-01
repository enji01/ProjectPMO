# [TECH SPEC] [FIX] Issue #1: Hardening Validasi Backend CI4, Safe Delete Guard, & Integritas Status Pesanan
- **Target GitHub Issue:** #1
- **Branch Terkait:** fix/issue-1-backend-validation-rbac
- **Traceability (`PRD.md`):** [Covers: FR-05, FR-07, FR-08, FR-10, RULE-01, RULE-05, RULE-07, RULE-08]
- **Arsip Permanen:** `docs/specs/issue-01-fix-backend-validation-rbac.md`

---

## 1. Masalah yang Diperbaiki (Hasil Audit Fisik)
1. `ProdukController::hapus()` langsung memanggil `$model->delete($id)` padahal tabel `pesanan_item` memiliki `ON DELETE RESTRICT` (`fk_item_produk`), memicu HTTP 500 mentah jika menu sudah pernah dipesan.
2. `ProdukController::ubah()` dan `PromoController::ubah()` belum memvalidasi string kosong, `harga <= 0`, duplikasi kode unik milik record lain, maupun format tanggal/enum.
3. `ProfilController::update()` membolehkan `no_hp` di-set `null` (melanggar `NOT NULL` pada tabel `member`) dan tidak memvalidasi format tanggal `YYYY-MM-DD` pada `tanggal_lahir`.
4. `PesananController::create()` belum memvalidasi enum kustomisasi & metode pembayaran sebelum `INSERT`, dan `PesananController::ubahStatusBarista()` tidak menolak pesanan yang belum `Lunas`.
5. Pengambilan payload JSON/Form/RawInput terduplikasi tidak seragam di 6 controller.

## 2. Langkah Implementasi Bottom-Up
1. Tambahkan helper `getInputArray()` pada `RestfulController` agar pembacaan payload JSON, POST, dan PUT `RawInput` konsisten.
2. Perbarui `ProdukController` (`ubah`, `hapus`, `ubahStok`) dengan cek pra-hapus `MPesananItem` dan validasi update.
3. Perbarui `PromoController` (`create`, `ubah`) dengan validasi range persen, kode unik, dan format tanggal.
4. Perbarui `PesananController` (`create`, `bayar`, `ubahStatusBarista`) dengan validasi enum item/wallet serta guard status `Lunas`.
5. Perbarui `ProfilController::update()` (`no_hp` non-kosong & tanggal `YYYY-MM-DD`) dan `FavoritController::ubah()` (validasi enum + `getInputArray()`).

## 3. Pedagogy Review (3-Sumbu CS50)
- **Correctness:** Seluruh kasus input invalid, FK delete, dan status belum lunas ditangani dengan HTTP 400 JSON yang jelas.
- **Design & Simplicity:** Hanya mengekstrak 1 helper konkret `getInputArray()` di `RestfulController` tanpa menambah layer abstraksi/Repository baru; mudah dijelaskan dalam < 2 menit.
- **Readability:** Menggunakan *early return* datar agar alur validasi mudah dipahami mahasiswa.
