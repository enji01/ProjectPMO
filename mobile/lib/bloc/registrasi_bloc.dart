import 'dart:convert';

import 'package:laksana_coffee/helpers/api.dart';
import 'package:laksana_coffee/helpers/api_url.dart';
import 'package:laksana_coffee/model/registrasi.dart';

/// Bloc registrasi akun baru (pola Pertemuan 13).
class RegistrasiBloc {
  static Future<Registrasi> registrasi({
    required String nama,
    required String email,
    required String noHp,
    required String password,
  }) async {
    final body = {
      'nama': nama,
      'email': email,
      'no_hp': noHp,
      'password': password,
    };
    final response = await Api().post(ApiUrl.registrasi, body);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return Registrasi.fromJson(jsonObj);
  }
}
