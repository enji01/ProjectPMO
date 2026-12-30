import 'package:laksana_coffee/helpers/api.dart';
import 'package:laksana_coffee/helpers/api_url.dart';
import 'package:laksana_coffee/helpers/user_info.dart';

/// Bloc logout penghapus token sesi lokal & server (pola Pertemuan 13).
class LogoutBloc {
  static Future<void> logout() async {
    try {
      await Api().post(ApiUrl.logout, {});
    } catch (_) {
      // Tetap hapus sesi lokal meski server sedang tidak terjangkau
    }
    await UserInfo().logout();
  }
}
