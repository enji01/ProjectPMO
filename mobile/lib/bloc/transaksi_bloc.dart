import 'dart:convert';

import 'package:laksana_coffee/helpers/api.dart';
import 'package:laksana_coffee/helpers/api_url.dart';
import 'package:laksana_coffee/model/ewallet.dart';
import 'package:laksana_coffee/model/favorit_item.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/model/promo.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';

/// [DI LUAR MATERI] Bloc penghubung API untuk Favorit, Promo, E-Wallet,
/// Pesanan Pelanggan, Antrean Barista, dan Ringkasan Owner.
class TransaksiBloc {
  static Future<List<FavoritItem>> getFavorit() async {
    final response = await Api().get(ApiUrl.listFavorit);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final listData = jsonObj['data'] as List<dynamic>? ?? [];
    return listData
        .map((e) => FavoritItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> tambahFavorit({
    required int produkId,
    String sugarLevel = 'Normal',
    String iceLevel = 'Normal Ice',
    String size = 'Regular',
  }) async {
    await Api().post(ApiUrl.createFavorit, {
      'produk_id': produkId,
      'sugar_level': sugarLevel,
      'ice_level': iceLevel,
      'size': size,
    });
  }

  static Future<void> updateFavorit({
    required int id,
    required String sugarLevel,
    required String iceLevel,
    required String size,
  }) async {
    await Api().put(ApiUrl.updateFavorit(id), {
      'sugar_level': sugarLevel,
      'ice_level': iceLevel,
      'size': size,
    });
  }

  static Future<void> hapusFavorit(int id) async {
    await Api().delete(ApiUrl.deleteFavorit(id));
  }

  static Future<List<Promo>> getPromos({bool hanyaAktif = false}) async {
    final url =
        hanyaAktif ? '${ApiUrl.listPromo}?aktif=1' : ApiUrl.listPromo;
    final response = await Api().get(url);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final listData = jsonObj['data'] as List<dynamic>? ?? [];
    return listData
        .map((e) => Promo.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<Map<String, dynamic>> cekKodePromo({
    required String kodePromo,
    required int subtotal,
  }) async {
    final response = await Api().post(ApiUrl.cekPromo, {
      'kode_promo': kodePromo,
      'subtotal': subtotal,
    });
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonObj['data'] as Map<String, dynamic>;
  }

  static Future<Promo> simpanPromoOwner({
    int? id,
    required String kodePromo,
    required String judul,
    required String deskripsi,
    required String tipePromo,
    required int nilaiPersen,
    required int maksPotongan,
    required int minBelanja,
    bool isAktif = true,
  }) async {
    final body = {
      'kode_promo': kodePromo,
      'judul': judul,
      'deskripsi': deskripsi,
      'tipe_promo': tipePromo,
      'nilai_persen': nilaiPersen,
      'maks_potongan': maksPotongan,
      'min_belanja': minBelanja,
      'is_aktif': isAktif,
    };
    final response = id == null
        ? await Api().post(ApiUrl.ownerCreatePromo, body)
        : await Api().put(ApiUrl.ownerUpdatePromo(id), body);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return Promo.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }

  static Future<List<Ewallet>> getEwallets() async {
    final response = await Api().get(ApiUrl.listEwallet);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final listData = jsonObj['data'] as List<dynamic>? ?? [];
    return listData
        .map((e) => Ewallet.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<PesananModel> buatPesanan(CartNotifier cart) async {
    final payload = {
      'cara_menikmati': cart.caraMenikmati,
      'nomor_meja': cart.nomorMeja,
      'kode_promo': cart.promoAktif?.kodePromo,
      'metode_pembayaran': cart.metodePembayaran,
      'items': cart.items.map((e) => e.toOrderItemJson()).toList(),
    };
    final response = await Api().post(ApiUrl.createPesanan, payload);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return PesananModel.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }

  static Future<PesananModel> bayarPesanan({
    required int pesananId,
    required String metodePembayaran,
  }) async {
    final response = await Api().post(
      ApiUrl.bayarPesanan(pesananId),
      {'metode_pembayaran': metodePembayaran},
    );
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return PesananModel.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }

  static Future<List<PesananModel>> getRiwayatPesanan() async {
    final response = await Api().get(ApiUrl.listPesanan);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final listData = jsonObj['data'] as List<dynamic>? ?? [];
    return listData
        .map((e) => PesananModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<PesananModel> getDetailPesanan(int id) async {
    final response = await Api().get(ApiUrl.detailPesanan(id));
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return PesananModel.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }

  static Future<PesananModel> simulasiMajuStatus(int id) async {
    final response = await Api().post(ApiUrl.simulasiStatusPesanan(id), {});
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return PesananModel.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }

  static Future<List<PesananModel>> getAntreanBarista({String? status}) async {
    final uri = Uri.parse(ApiUrl.baristaAntrean).replace(
      queryParameters: (status != null && status != 'Semua')
          ? {'status': status}
          : null,
    );
    final response = await Api().get(uri.toString());
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final listData = jsonObj['data'] as List<dynamic>? ?? [];
    return listData
        .map((e) => PesananModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<PesananModel> ubahStatusBarista({
    required int pesananId,
    required String statusBaru,
  }) async {
    final response = await Api().put(
      ApiUrl.baristaUbahStatus(pesananId),
      {'status_pesanan': statusBaru},
    );
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return PesananModel.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }

  static Future<OwnerRingkasan> getRingkasanOwner(String periode) async {
    final response = await Api().get(ApiUrl.ownerRingkasan(periode));
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return OwnerRingkasan.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }
}
