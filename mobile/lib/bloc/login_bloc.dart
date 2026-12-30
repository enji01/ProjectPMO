import 'dart:convert';

import 'package:laksana_coffee/helpers/api.dart';
import 'package:laksana_coffee/helpers/api_url.dart';
import 'package:laksana_coffee/model/login.dart';

/// Bloc login satu pintu untuk Pelanggan, Barista, dan Owner (pola Pertemuan 13).
class LoginBloc {
  static Future<Login> login({
    required String email,
    required String password,
  }) async {
    final body = {'email': email, 'password': password};
    final response = await Api().post(ApiUrl.login, body);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    return Login.fromJson(jsonObj);
  }
}
