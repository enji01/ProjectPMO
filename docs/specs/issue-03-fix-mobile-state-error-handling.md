# [TECH SPEC] [FIX] Issue #3: Hardening State Keranjang, Koneksi API Fleksibel, Sinkronisasi Tab, & Error Feedback Mobile
- **Target GitHub Issue:** #3
- **Branch Terkait:** fix/issue-3-mobile-state-error-handling
- **Traceability (`PRD.md`):** [Covers: FR-03, FR-06, FR-07, RULE-04, RULE-06]
- **Arsip Permanen:** `docs/specs/issue-03-fix-mobile-state-error-handling.md`

---

## 1. Masalah yang Diperbaiki (Hasil Audit Fisik)
1. `ApiUrl.baseUrl` mengunci literal `'http://10.0.2.2:8080'` sehingga pengujian di perangkat fisik atau Chrome/Windows memerlukan edit manual source code.
2. `CartNotifier.kosongkanKeranjang()` tidak mereset `caraMenikmati` (`Dine-in`), `nomorMeja`, dan `metodePembayaran`, sehingga nomor meja lama terbawa ke pesanan berikutnya / akun setelah logout; `StaffProfilePage` juga belum mengosongkan keranjang saat logout.
3. `CustomerMainShell` -> `MenuPage` tidak memicu pembaruan tab filter jika pengguna kembali ke `Home` lalu mengetuk kategori yang sama dengan `initialChip` sebelumnya (karena `widget.initialChip == oldWidget.initialChip`).
4. `CheckoutPage._loadMeta()` menelan error koneksi secara senyap; `CheckoutPage` memakai `w.kodeWallet.substring(0, 3)` tanpa cek panjang string; `DetailPembayaranPage` tetap mengizinkan tombol bayar ditekan saat countdown mencapai `00:00`.
5. `InfoProfilPage._simpan()`, `InfoPribadiPage._simpan()`, `PengaturanNotifikasiPage._save()`, `OwnerPromoListPage._toggleAktif()`, dan `BaristaOrderDetailPage._setStatus()` memakai `try ... finally` tanpa blok `catch` sehingga error API melempar unhandled async exception.
6. `ProfilPage._loadProfil()` & `PengaturanPage._refresh()` memblokir tap `Edit Profil` / `Notifikasi` (`if (_profile == null) return;`) jika fetch `/profil` gagal, padahal data lokal `UserInfo` tersedia.

## 2. Kontrak Antarmuka & State
* **Fields/State:** `ApiUrl.baseUrl` (`String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8080')`), `MenuPage.selectionRevision` (`int`), `CheckoutPage._metaError` (`String?`).
* **5 State Wajib:** Loading (`CircularProgressIndicator`), Error (`WarningDialog` / `SnackBar` + tombol `"Muat Ulang"` pada `CheckoutPage`), Empty (aman), Default/Focus (tidak ada crash asinkron).

## 3. Pedagogy Review (3-Sumbu CS50)
- **Correctness:** Semua aksi mutasi asinkron memiliki `catch (e)` yang aman terhadap `mounted` dan menampilkan pesan ramah.
- **Design & Simplicity:** Tidak menambah library pihak ketiga atau state manager baru; tetap memakai `CartNotifier` (`ChangeNotifier`) + `setState` konkret.
- **Readability:** Penamaan variabel jelas (`_metaError`, `selectionRevision`) dan komentar singkat untuk kode `--dart-define`.
