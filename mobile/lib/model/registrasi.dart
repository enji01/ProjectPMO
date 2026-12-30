/// Model respons registrasi akun baru (pola Pertemuan 12).
class Registrasi {
  final int? code;
  final bool? status;
  final String? data;

  Registrasi({this.code, this.status, this.data});

  factory Registrasi.fromJson(Map<String, dynamic> obj) {
    return Registrasi(
      code: obj['code'] is int ? obj['code'] as int : int.tryParse('${obj['code']}'),
      status: obj['status'] == true,
      data: obj['data']?.toString(),
    );
  }
}
