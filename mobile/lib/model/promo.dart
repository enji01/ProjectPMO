/// [DI LUAR MATERI] Model promo dan voucher (Kode Promo Diskon 20% & Cashback 30%).
class Promo {
  final int id;
  final String kodePromo;
  final String judul;
  final String deskripsi;
  final String tipePromo; // 'diskon_persen' atau 'cashback_persen'
  final int nilaiPersen;
  final int maksPotongan;
  final int minBelanja;
  final String berlakuSampai;
  final bool isAktif;

  const Promo({
    required this.id,
    required this.kodePromo,
    required this.judul,
    required this.deskripsi,
    required this.tipePromo,
    required this.nilaiPersen,
    required this.maksPotongan,
    required this.minBelanja,
    required this.berlakuSampai,
    this.isAktif = true,
  });

  bool get isDiskon => tipePromo == 'diskon_persen';
  bool get isCashback => tipePromo == 'cashback_persen';

  factory Promo.fromJson(Map<String, dynamic> obj) {
    return Promo(
      id: obj['id'] is int ? obj['id'] as int : int.tryParse('${obj['id']}') ?? 0,
      kodePromo: obj['kode_promo']?.toString() ?? '',
      judul: obj['judul']?.toString() ?? '',
      deskripsi: obj['deskripsi']?.toString() ?? '',
      tipePromo: obj['tipe_promo']?.toString() ?? 'diskon_persen',
      nilaiPersen: obj['nilai_persen'] is int
          ? obj['nilai_persen'] as int
          : int.tryParse('${obj['nilai_persen']}') ?? 0,
      maksPotongan: obj['maks_potongan'] is int
          ? obj['maks_potongan'] as int
          : int.tryParse('${obj['maks_potongan']}') ?? 0,
      minBelanja: obj['min_belanja'] is int
          ? obj['min_belanja'] as int
          : int.tryParse('${obj['min_belanja']}') ?? 0,
      berlakuSampai: obj['berlaku_sampai']?.toString() ?? '2027-12-31',
      isAktif: obj['is_aktif'] == null
          ? true
          : (obj['is_aktif'] == true || obj['is_aktif'] == 1),
    );
  }
}
