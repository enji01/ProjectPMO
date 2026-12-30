import 'dart:convert';

import 'package:laksana_coffee/helpers/api.dart';
import 'package:laksana_coffee/helpers/api_url.dart';
import 'package:laksana_coffee/model/produk.dart';

/// Bloc katalog dan CRUD menu produk (pola Pertemuan 13 + filter & kontrol stok).
class ProdukBloc {
  static Future<List<Produk>> getProduks({
    String? kategori,
    String? search,
  }) async {
    final params = <String, String>{};
    if (kategori != null && kategori.isNotEmpty && kategori != 'Semua') {
      params['kategori'] = kategori;
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    final uri = Uri.parse(ApiUrl.listProduk).replace(
      queryParameters: params.isEmpty ? null : params,
    );
    final response = await Api().get(uri.toString());
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final listData = (jsonObj['data'] as List<dynamic>? ?? []);
    return listData
        .map((e) => Produk.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<Produk> getProdukById(int id) async {
    final response = await Api().get(ApiUrl.showProduk(id));
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return Produk.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }

  static Future<bool> addProduk({required Produk produk}) async {
    final body = {
      'kode_produk': produk.kodeProduk,
      'nama_produk': produk.namaProduk,
      'kategori': produk.kategori,
      'deskripsi': produk.deskripsi,
      'harga': produk.hargaProduk,
      'gambar': produk.gambar,
      'is_new': produk.isNew,
      'is_promo': produk.isPromo,
      'is_tersedia': produk.isTersedia,
    };
    final response = await Api().post(ApiUrl.createProduk, body);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonObj['status'] == true;
  }

  static Future<bool> updateProduk({required Produk produk}) async {
    final body = {
      'kode_produk': produk.kodeProduk,
      'nama_produk': produk.namaProduk,
      'kategori': produk.kategori,
      'deskripsi': produk.deskripsi,
      'harga': produk.hargaProduk,
      'is_new': produk.isNew,
      'is_promo': produk.isPromo,
      'is_tersedia': produk.isTersedia,
    };
    final response = await Api().post(ApiUrl.updateProduk(produk.id!), body);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonObj['status'] == true;
  }

  static Future<bool> deleteProduk({required int id}) async {
    final response = await Api().delete(ApiUrl.deleteProduk(id));
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return jsonObj['status'] == true;
  }

  // [DI LUAR MATERI] Toggle cepat ketersediaan menu oleh Kasir/Barista
  static Future<Produk> ubahStokBarista({
    required int id,
    required bool isTersedia,
  }) async {
    final response = await Api().put(
      ApiUrl.baristaUbahStok(id),
      {'is_tersedia': isTersedia},
    );
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return Produk.fromJson(jsonObj['data'] as Map<String, dynamic>);
  }
}
