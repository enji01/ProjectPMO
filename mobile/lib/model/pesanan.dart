/// [DI LUAR MATERI] Model pesanan, item pesanan, dan ringkasan omzet Owner.
class PesananItemModel {
  final int id;
  final int produkId;
  final String namaProduk;
  final String gambar;
  final int hargaSatuan;
  final String sugarLevel;
  final String iceLevel;
  final String size;
  final int tambahanHargaSize;
  final int jumlah;
  final int subtotalItem;

  const PesananItemModel({
    required this.id,
    required this.produkId,
    required this.namaProduk,
    required this.gambar,
    required this.hargaSatuan,
    required this.sugarLevel,
    required this.iceLevel,
    required this.size,
    required this.tambahanHargaSize,
    required this.jumlah,
    required this.subtotalItem,
  });

  String get customRingkasan {
    if (sugarLevel == 'None' || size == 'None') {
      return 'Camilan';
    }
    return '$sugarLevel sugar • $iceLevel • $size';
  }

  factory PesananItemModel.fromJson(Map<String, dynamic> obj) {
    return PesananItemModel(
      id: obj['id'] is int ? obj['id'] as int : int.tryParse('${obj['id']}') ?? 0,
      produkId: obj['produk_id'] is int
          ? obj['produk_id'] as int
          : int.tryParse('${obj['produk_id']}') ?? 0,
      namaProduk: obj['nama_produk']?.toString() ?? '',
      gambar: obj['gambar']?.toString() ?? 'caramel_machiato.png',
      hargaSatuan: obj['harga_satuan'] is int
          ? obj['harga_satuan'] as int
          : int.tryParse('${obj['harga_satuan']}') ?? 0,
      sugarLevel: obj['sugar_level']?.toString() ?? 'Normal',
      iceLevel: obj['ice_level']?.toString() ?? 'Normal Ice',
      size: obj['size']?.toString() ?? 'Regular',
      tambahanHargaSize: obj['tambahan_harga_size'] is int
          ? obj['tambahan_harga_size'] as int
          : int.tryParse('${obj['tambahan_harga_size']}') ?? 0,
      jumlah: obj['jumlah'] is int
          ? obj['jumlah'] as int
          : int.tryParse('${obj['jumlah']}') ?? 1,
      subtotalItem: obj['subtotal_item'] is int
          ? obj['subtotal_item'] as int
          : int.tryParse('${obj['subtotal_item']}') ?? 0,
    );
  }
}

class PesananModel {
  final int id;
  final String kodeOrder;
  final String namaPelanggan;
  final String noHpPelanggan;
  final String caraMenikmati;
  final String? nomorMeja;
  final String? kodePromoDipakai;
  final String metodePembayaran;
  final String? idTransaksiWallet;
  final int subtotal;
  final int potonganDiskon;
  final int estimasiCashback;
  final int totalBayar;
  final String statusPesanan;
  final String statusPembayaran;
  final String createdAt;
  final List<PesananItemModel> items;

  const PesananModel({
    required this.id,
    required this.kodeOrder,
    required this.namaPelanggan,
    required this.noHpPelanggan,
    required this.caraMenikmati,
    this.nomorMeja,
    this.kodePromoDipakai,
    required this.metodePembayaran,
    this.idTransaksiWallet,
    required this.subtotal,
    required this.potonganDiskon,
    required this.estimasiCashback,
    required this.totalBayar,
    required this.statusPesanan,
    required this.statusPembayaran,
    required this.createdAt,
    required this.items,
  });

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.jumlah);

  String get caraMenikmatiLabel => caraMenikmati == 'Dine-in'
      ? 'Dine-in • Meja ${nomorMeja ?? '-'}'
      : 'Pickup • Ambil di counter';

  factory PesananModel.fromJson(Map<String, dynamic> obj) {
    final rawItems = (obj['items'] as List<dynamic>? ?? []);
    return PesananModel(
      id: obj['id'] is int ? obj['id'] as int : int.tryParse('${obj['id']}') ?? 0,
      kodeOrder: obj['kode_order']?.toString() ?? '#A0124',
      namaPelanggan: obj['nama_pelanggan']?.toString() ?? 'Pelanggan',
      noHpPelanggan: obj['no_hp_pelanggan']?.toString() ?? '-',
      caraMenikmati: obj['cara_menikmati']?.toString() ?? 'Pickup',
      nomorMeja: obj['nomor_meja']?.toString(),
      kodePromoDipakai: obj['kode_promo_dipakai']?.toString(),
      metodePembayaran: obj['metode_pembayaran']?.toString() ?? 'OVO',
      idTransaksiWallet: obj['id_transaksi_wallet']?.toString(),
      subtotal: obj['subtotal'] is int
          ? obj['subtotal'] as int
          : int.tryParse('${obj['subtotal']}') ?? 0,
      potonganDiskon: obj['potongan_diskon'] is int
          ? obj['potongan_diskon'] as int
          : int.tryParse('${obj['potongan_diskon']}') ?? 0,
      estimasiCashback: obj['estimasi_cashback'] is int
          ? obj['estimasi_cashback'] as int
          : int.tryParse('${obj['estimasi_cashback']}') ?? 0,
      totalBayar: obj['total_bayar'] is int
          ? obj['total_bayar'] as int
          : int.tryParse('${obj['total_bayar']}') ?? 0,
      statusPesanan: obj['status_pesanan']?.toString() ?? 'Pesanan diterima',
      statusPembayaran: obj['status_pembayaran']?.toString() ?? 'Menunggu',
      createdAt: obj['created_at']?.toString() ?? '',
      items: rawItems
          .map((e) => PesananItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MenuTerlarisItem {
  final int produkId;
  final String namaProduk;
  final String gambar;
  final int totalTerjual;
  final int totalPendapatan;

  const MenuTerlarisItem({
    required this.produkId,
    required this.namaProduk,
    required this.gambar,
    required this.totalTerjual,
    required this.totalPendapatan,
  });

  factory MenuTerlarisItem.fromJson(Map<String, dynamic> obj) {
    return MenuTerlarisItem(
      produkId: obj['produk_id'] is int
          ? obj['produk_id'] as int
          : int.tryParse('${obj['produk_id']}') ?? 0,
      namaProduk: obj['nama_produk']?.toString() ?? '',
      gambar: obj['gambar']?.toString() ?? 'caramel_machiato.png',
      totalTerjual: obj['total_terjual'] is int
          ? obj['total_terjual'] as int
          : int.tryParse('${obj['total_terjual']}') ?? 0,
      totalPendapatan: obj['total_pendapatan'] is int
          ? obj['total_pendapatan'] as int
          : int.tryParse('${obj['total_pendapatan']}') ?? 0,
    );
  }
}

class OwnerRingkasan {
  final String periode;
  final int totalOmzet;
  final int totalPesanan;
  final int pesananAktif;
  final List<MenuTerlarisItem> menuTerlaris;
  final List<PesananModel> transaksi;

  const OwnerRingkasan({
    required this.periode,
    required this.totalOmzet,
    required this.totalPesanan,
    required this.pesananAktif,
    required this.menuTerlaris,
    required this.transaksi,
  });

  factory OwnerRingkasan.fromJson(Map<String, dynamic> obj) {
    final topRaw = obj['menu_terlaris'] as List<dynamic>? ?? [];
    final trxRaw = obj['transaksi'] as List<dynamic>? ?? [];
    return OwnerRingkasan(
      periode: obj['periode']?.toString() ?? 'semua',
      totalOmzet: obj['total_omzet'] is int
          ? obj['total_omzet'] as int
          : int.tryParse('${obj['total_omzet']}') ?? 0,
      totalPesanan: obj['total_pesanan'] is int
          ? obj['total_pesanan'] as int
          : int.tryParse('${obj['total_pesanan']}') ?? 0,
      pesananAktif: obj['pesanan_aktif'] is int
          ? obj['pesanan_aktif'] as int
          : int.tryParse('${obj['pesanan_aktif']}') ?? 0,
      menuTerlaris: topRaw
          .map((e) => MenuTerlarisItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      transaksi: trxRaw
          .map((e) => PesananModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
