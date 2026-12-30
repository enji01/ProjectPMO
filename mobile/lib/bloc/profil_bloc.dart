import 'dart:convert';

import 'package:laksana_coffee/helpers/api.dart';
import 'package:laksana_coffee/helpers/api_url.dart';
import 'package:laksana_coffee/helpers/user_info.dart';
import 'package:laksana_coffee/model/login.dart';

/// [DI LUAR MATERI] Bloc pengelola baca & ubah profil serta preferensi notifikasi.
class ProfilBloc {
  static Future<UserProfile> getProfil() async {
    final response = await Api().get(ApiUrl.profil);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final profile =
        UserProfile.fromJson(jsonObj['data'] as Map<String, dynamic>);
    await UserInfo().setUserSession(
      role: profile.role,
      nama: profile.nama,
      email: profile.email,
      noHp: profile.noHp,
    );
    return profile;
  }

  static Future<UserProfile> updateProfil(Map<String, dynamic> payload) async {
    final response = await Api().put(ApiUrl.profil, payload);
    final jsonObj = jsonDecode(response.body) as Map<String, dynamic>;
    final profile =
        UserProfile.fromJson(jsonObj['data'] as Map<String, dynamic>);
    await UserInfo().setUserSession(
      role: profile.role,
      nama: profile.nama,
      email: profile.email,
      noHp: profile.noHp,
    );
    return profile;
  }
}
