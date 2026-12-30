/// Model respons login & profil akun (pola Pertemuan 12 + role & biodata).
class UserProfile {
  final int id;
  final String nama;
  final String? username;
  final String? bio;
  final String email;
  final String noHp;
  final String? jenisKelamin;
  final String? tanggalLahir;
  final String role;
  final bool notifPesanan;
  final bool notifPromo;

  const UserProfile({
    required this.id,
    required this.nama,
    this.username,
    this.bio,
    required this.email,
    required this.noHp,
    this.jenisKelamin,
    this.tanggalLahir,
    required this.role,
    this.notifPesanan = true,
    this.notifPromo = true,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      nama: json['nama']?.toString() ?? '',
      username: json['username']?.toString(),
      bio: json['bio']?.toString(),
      email: json['email']?.toString() ?? '',
      noHp: json['no_hp']?.toString() ?? '0812 3456 7890',
      jenisKelamin: json['jenis_kelamin']?.toString(),
      tanggalLahir: json['tanggal_lahir']?.toString(),
      role: json['role']?.toString() ?? 'pelanggan',
      notifPesanan: json['notif_pesanan'] == true || json['notif_pesanan'] == 1,
      notifPromo: json['notif_promo'] == true || json['notif_promo'] == 1,
    );
  }

  UserProfile copyWith({
    String? nama,
    String? username,
    String? bio,
    String? noHp,
    String? jenisKelamin,
    String? tanggalLahir,
    bool? notifPesanan,
    bool? notifPromo,
  }) {
    return UserProfile(
      id: id,
      nama: nama ?? this.nama,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      email: email,
      noHp: noHp ?? this.noHp,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      role: role,
      notifPesanan: notifPesanan ?? this.notifPesanan,
      notifPromo: notifPromo ?? this.notifPromo,
    );
  }
}

class Login {
  final int? code;
  final bool? status;
  final String? token;
  final UserProfile? user;

  Login({this.code, this.status, this.token, this.user});

  factory Login.fromJson(Map<String, dynamic> obj) {
    final data = obj['data'] as Map<String, dynamic>?;
    final userMap = data?['user'] as Map<String, dynamic>?;
    return Login(
      code: obj['code'] is int ? obj['code'] as int : int.tryParse('${obj['code']}'),
      status: obj['status'] == true,
      token: data?['token']?.toString(),
      user: userMap != null ? UserProfile.fromJson(userMap) : null,
    );
  }
}
