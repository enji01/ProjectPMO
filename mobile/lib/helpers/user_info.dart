import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan sesi lokal token & profil ringkas pengguna (pola Pertemuan 13 + role & kontak).
class UserInfo {
  Future<bool> setToken(String value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setString('token', value);
  }

  Future<String?> getToken() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('token');
  }

  Future<bool> setUserID(int value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.setInt('userID', value);
  }

  Future<int?> getUserID() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getInt('userID');
  }

  // [DI LUAR MATERI] Menyimpan role & ringkasan akun untuk pengalihan 3 peran satu pintu
  Future<void> setUserSession({
    required String role,
    required String nama,
    required String email,
    required String noHp,
  }) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString('role', role);
    await pref.setString('nama', nama);
    await pref.setString('email', email);
    await pref.setString('no_hp', noHp);
  }

  Future<String> getRole() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('role') ?? 'pelanggan';
  }

  Future<String> getNama() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('nama') ?? 'Kelompok 1';
  }

  Future<String> getEmail() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('email') ?? 'pelanggan@laksanacoffee.test';
  }

  Future<String> getNoHp() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString('no_hp') ?? '0812 3456 7890';
  }

  Future<void> logout() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.clear();
  }
}
