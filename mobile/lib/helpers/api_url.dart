/// Daftar alamat endpoint REST API CodeIgniter 4 (pola Pertemuan 13).
class ApiUrl {
  // 10.0.2.2 menunjuk ke localhost komputer dari Emulator Android.
  // Untuk HP fisik / Windows / Chrome tanpa mengubah kode, jalankan:
  // flutter run --dart-define=API_BASE_URL=http://<IP_KOMPUTER>:8080
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  // Auth & Profil (Job 1)
  static const String registrasi = '$baseUrl/registrasi';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String profil = '$baseUrl/profil';
  static const String updateProfil = '$baseUrl/profil/update';

  // Katalog Produk (Job 1 & Job 3)
  static const String listProduk = '$baseUrl/produk';
  static const String createProduk = '$baseUrl/owner/produk';

  static String showProduk(int id) => '$baseUrl/produk/$id';
  static String updateProduk(int id) => '$baseUrl/owner/produk/$id/update';
  static String deleteProduk(int id) => '$baseUrl/owner/produk/$id';

  // [DI LUAR MATERI] Favorit, Promo, E-Wallet, & Pesanan (Job 2)
  static const String listFavorit = '$baseUrl/favorit';
  static const String createFavorit = '$baseUrl/favorit';
  static String updateFavorit(int id) => '$baseUrl/favorit/$id/update';
  static String deleteFavorit(int id) => '$baseUrl/favorit/$id';

  static const String listPromo = '$baseUrl/promo';
  static const String cekPromo = '$baseUrl/promo/cek';
  static const String listEwallet = '$baseUrl/ewallet';

  static const String listPesanan = '$baseUrl/pesanan';
  static const String createPesanan = '$baseUrl/pesanan';
  static String detailPesanan(int id) => '$baseUrl/pesanan/$id';
  static String bayarPesanan(int id) => '$baseUrl/pesanan/$id/bayar';
  static String simulasiStatusPesanan(int id) =>
      '$baseUrl/pesanan/$id/simulasi-status';

  // [DI LUAR MATERI] Kasir/Barista & Owner (Job 3)
  static const String baristaAntrean = '$baseUrl/barista/antrean';
  static String baristaUbahStatus(int id) =>
      '$baseUrl/barista/pesanan/$id/status';
  static String baristaUbahStok(int id) =>
      '$baseUrl/barista/produk/$id/stok';

  static const String ownerCreatePromo = '$baseUrl/owner/promo';
  static String ownerUpdatePromo(int id) => '$baseUrl/owner/promo/$id/update';
  static String ownerRingkasan(String periode) =>
      '$baseUrl/owner/ringkasan?periode=$periode';
}
