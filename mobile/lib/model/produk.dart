/// Model menu produk Laksana Coffee (pola Pertemuan 12 + kategori, badge & stok).
class Produk {
  final int? id;
  final String? kodeProduk;
  final String? namaProduk;
  final String kategori;
  final String deskripsi;
  final int? hargaProduk;
  final double rating;
  final String gambar;
  final bool isNew;
  final bool isPromo;
  final bool isTersedia;

  const Produk({
    this.id,
    this.kodeProduk,
    this.namaProduk,
    this.kategori = 'Coffee',
    this.deskripsi = '',
    this.hargaProduk,
    this.rating = 4.8,
    this.gambar = 'caramel_machiato.png',
    this.isNew = false,
    this.isPromo = false,
    this.isTersedia = true,
  });

  bool get isSnack => kategori == 'Snack';

  factory Produk.fromJson(Map<String, dynamic> obj) {
    return Produk(
      id: obj['id'] is int ? obj['id'] as int : int.tryParse('${obj['id']}'),
      kodeProduk: obj['kode_produk']?.toString(),
      namaProduk: obj['nama_produk']?.toString(),
      kategori: obj['kategori']?.toString() ?? 'Coffee',
      deskripsi: obj['deskripsi']?.toString() ?? '',
      hargaProduk: obj['harga'] is int
          ? obj['harga'] as int
          : int.tryParse('${obj['harga']}') ?? 0,
      rating: obj['rating'] is num
          ? (obj['rating'] as num).toDouble()
          : double.tryParse('${obj['rating']}') ?? 4.8,
      gambar: obj['gambar']?.toString() ?? 'caramel_machiato.png',
      isNew: obj['is_new'] == true || obj['is_new'] == 1,
      isPromo: obj['is_promo'] == true || obj['is_promo'] == 1,
      isTersedia: obj['is_tersedia'] == null
          ? true
          : (obj['is_tersedia'] == true || obj['is_tersedia'] == 1),
    );
  }
}
