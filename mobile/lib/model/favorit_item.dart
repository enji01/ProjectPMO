/// [DI LUAR MATERI] Model resep favorit tersimpan pada tab Favorit.
class FavoritItem {
  final int id;
  final int produkId;
  final String namaProduk;
  final String deskripsi;
  final String kategori;
  final String gambar;
  final int hargaDasar;
  final int hargaTotal;
  final String sugarLevel;
  final String iceLevel;
  final String size;
  final bool isTersedia;

  const FavoritItem({
    required this.id,
    required this.produkId,
    required this.namaProduk,
    required this.deskripsi,
    required this.kategori,
    required this.gambar,
    required this.hargaDasar,
    required this.hargaTotal,
    required this.sugarLevel,
    required this.iceLevel,
    required this.size,
    this.isTersedia = true,
  });

  factory FavoritItem.fromJson(Map<String, dynamic> obj) {
    return FavoritItem(
      id: obj['id'] is int ? obj['id'] as int : int.tryParse('${obj['id']}') ?? 0,
      produkId: obj['produk_id'] is int
          ? obj['produk_id'] as int
          : int.tryParse('${obj['produk_id']}') ?? 0,
      namaProduk: obj['nama_produk']?.toString() ?? '',
      deskripsi: obj['deskripsi']?.toString() ?? '',
      kategori: obj['kategori']?.toString() ?? 'Coffee',
      gambar: obj['gambar']?.toString() ?? 'caramel_machiato.png',
      hargaDasar: obj['harga_dasar'] is int
          ? obj['harga_dasar'] as int
          : int.tryParse('${obj['harga_dasar']}') ?? 0,
      hargaTotal: obj['harga_total'] is int
          ? obj['harga_total'] as int
          : int.tryParse('${obj['harga_total']}') ?? 0,
      sugarLevel: obj['sugar_level']?.toString() ?? 'Normal',
      iceLevel: obj['ice_level']?.toString() ?? 'Normal Ice',
      size: obj['size']?.toString() ?? 'Regular',
      isTersedia: obj['is_tersedia'] == null
          ? true
          : (obj['is_tersedia'] == true || obj['is_tersedia'] == 1),
    );
  }
}
