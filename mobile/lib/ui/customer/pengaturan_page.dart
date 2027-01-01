import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/profil_bloc.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/helpers/user_info.dart';
import 'package:laksana_coffee/model/ewallet.dart';
import 'package:laksana_coffee/model/login.dart';
import 'package:laksana_coffee/ui/auth/lupa_kata_sandi_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';
import 'package:laksana_coffee/widget/success_dialog.dart';
import 'package:laksana_coffee/widget/warning_dialog.dart';

/// Halaman Metode Pembayaran (UI/07 Layar 3).
class MetodePembayaranPage extends StatelessWidget {
  const MetodePembayaranPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Metode Pembayaran'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilihan pembayaran',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Metode dipilih saat checkout. Berikut opsi yang ditampilkan pada aplikasi.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<Ewallet>>(
                    future: TransaksiBloc.getEwallets(),
                    builder: (context, snapshot) {
                      final wallets = snapshot.data ?? [];
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }
                      return Column(
                        children: wallets.map((w) {
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        w.namaWallet,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Saldo ${formatRupiah(w.saldo)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (w.saldo > 0)
                                  const LaksanaStatusBadge(status: 'Tersedia'),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman Pengaturan Utama (UI/07 Baris 2 Layar 1).
class PengaturanPage extends StatefulWidget {
  final UserProfile? profile;

  const PengaturanPage({super.key, this.profile});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final fresh = await ProfilBloc.getProfil();
      if (mounted) setState(() => _profile = fresh);
    } catch (_) {
      if (_profile == null) {
        final id = await UserInfo().getUserID() ?? 0;
        final nama = await UserInfo().getNama();
        final email = await UserInfo().getEmail();
        final hp = await UserInfo().getNoHp();
        final role = await UserInfo().getRole();
        if (mounted) {
          setState(() {
            _profile = UserProfile(
              id: id,
              nama: nama,
              email: email,
              noHp: hp,
              role: role,
            );
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Pengaturan'),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _row(
                        Icons.person_outline_rounded,
                        'Ubah profil',
                        'Atur identitas dan foto profil kamu',
                        () async {
                          if (_profile == null) return;
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditProfilPage(profile: _profile!),
                            ),
                          );
                          _refresh();
                        },
                      ),
                      const Divider(height: 1),
                      _row(
                        Icons.lock_outline_rounded,
                        'Keamanan akun',
                        'Kelola kata sandi dan akses akun',
                        () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KeamananAkunPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _row(
                        Icons.translate_rounded,
                        'Bahasa',
                        'Lihat bahasa yang digunakan aplikasi',
                        () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const BahasaPage(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _row(
                        Icons.notifications_none_rounded,
                        'Notifikasi',
                        'Atur pemberitahuan pesanan dan promo',
                        () async {
                          if (_profile == null) return;
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PengaturanNotifikasiPage(
                                profile: _profile!,
                              ),
                            ),
                          );
                          _refresh();
                        },
                      ),
                      const Divider(height: 1),
                      _row(
                        Icons.shield_outlined,
                        'Privasi akun',
                        'Lihat pengaturan data pribadi',
                        () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PrivasiAkunPage(profile: _profile),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 17, color: AppColors.textPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 17,
              color: AppColors.iconSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Edit Profil (UI/07 Baris 2 Layar 2) + Simpan ke MySQL.
class EditProfilPage extends StatefulWidget {
  final UserProfile profile;

  const EditProfilPage({super.key, required this.profile});

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  late UserProfile _p;

  @override
  void initState() {
    super.initState();
    _p = widget.profile;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Edit Profil'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                children: [
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceSecondary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.iconSecondary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const FotoProfilPage(),
                            ),
                          ),
                          child: const Text(
                            'Ubah foto profil',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Info profil',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  _groupCard([
                    _item('Nama', _p.nama, _openInfoProfil),
                    _item('Nama pengguna', _p.username ?? 'Belum diisi', _openInfoProfil),
                    _item('Bio', _p.bio ?? 'Belum diisi', _openInfoProfil),
                  ]),
                  const SizedBox(height: 14),
                  const Text(
                    'Info pribadi',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  _groupCard([
                    _item('ID pengguna', '#${_p.id}', null),
                    _item('Email', _p.email, _openInfoPribadi),
                    _item('Nomor HP', _p.noHp, _openInfoPribadi),
                    _item('Jenis kelamin', _p.jenisKelamin ?? 'Belum diisi', _openInfoPribadi),
                    _item('Tanggal lahir', _p.tanggalLahir ?? 'Belum diisi', _openInfoPribadi),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openInfoProfil() async {
    final updated = await Navigator.of(context).push<UserProfile>(
      MaterialPageRoute(builder: (_) => InfoProfilPage(profile: _p)),
    );
    if (updated != null && mounted) setState(() => _p = updated);
  }

  Future<void> _openInfoPribadi() async {
    final updated = await Navigator.of(context).push<UserProfile>(
      MaterialPageRoute(builder: (_) => InfoPribadiPage(profile: _p)),
    );
    if (updated != null && mounted) setState(() => _p = updated);
  }

  Widget _groupCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _item(String label, String value, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: AppColors.iconSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

class InfoProfilPage extends StatefulWidget {
  final UserProfile profile;

  const InfoProfilPage({super.key, required this.profile});

  @override
  State<InfoProfilPage> createState() => _InfoProfilPageState();
}

class _InfoProfilPageState extends State<InfoProfilPage> {
  late final TextEditingController _nama = TextEditingController(text: widget.profile.nama);
  late final TextEditingController _username = TextEditingController(text: widget.profile.username ?? '');
  late final TextEditingController _bio = TextEditingController(text: widget.profile.bio ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _nama.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _saving = true);
    try {
      final updated = await ProfilBloc.updateProfil({
        'nama': _nama.text.trim(),
        'username': _username.text.trim(),
        'bio': _bio.text.trim(),
      });
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => SuccessDialog(
          description: 'Info profil berhasil diperbarui.',
          okClick: () => Navigator.of(context).pop(updated),
        ),
      );
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => WarningDialog(description: e.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Info Profil'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Info profil', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        SizedBox(height: 3),
                        Text('Informasi yang tampil pada profil pelanggan.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _field('Nama', _nama, 'Masukkan nama'),
                  _field('Nama pengguna', _username, 'Isi nama pengguna'),
                  _field('Bio', _bio, 'Tulis bio singkat'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: LaksanaPrimaryButton(
                label: 'Simpan & Kembali ke Edit Profil',
                isLoading: _saving,
                onPressed: _simpan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoPribadiPage extends StatefulWidget {
  final UserProfile profile;

  const InfoPribadiPage({super.key, required this.profile});

  @override
  State<InfoPribadiPage> createState() => _InfoPribadiPageState();
}

class _InfoPribadiPageState extends State<InfoPribadiPage> {
  late final TextEditingController _hp = TextEditingController(text: widget.profile.noHp);
  late final TextEditingController _gender = TextEditingController(text: widget.profile.jenisKelamin ?? '');
  late final TextEditingController _tgl = TextEditingController(text: widget.profile.tanggalLahir ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _hp.dispose();
    _gender.dispose();
    _tgl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _saving = true);
    try {
      final updated = await ProfilBloc.updateProfil({
        'no_hp': _hp.text.trim(),
        'jenis_kelamin': _gender.text.trim(),
        'tanggal_lahir': _tgl.text.trim(),
      });
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => WarningDialog(description: e.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Info Pribadi'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Info pribadi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text('Email akun: ${widget.profile.email}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _field('Nomor HP', _hp, '0812 3456 7890'),
                  _field('Jenis kelamin', _gender, 'Laki-laki / Perempuan'),
                  _field('Tanggal lahir (YYYY-MM-DD)', _tgl, '2005-01-01'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: LaksanaPrimaryButton(
                label: 'Simpan & Kembali',
                isLoading: _saving,
                onPressed: _simpan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FotoProfilPage extends StatelessWidget {
  const FotoProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Foto Profil'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.surface,
                          child: Icon(Icons.person_outline_rounded, color: AppColors.iconSecondary),
                        ),
                        SizedBox(height: 10),
                        Text('Foto profil', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('Akun ini belum menggunakan foto.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Unggah foto tidak disimulasikan pada prototype ini.',
                    style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: LaksanaPrimaryButton(
                label: 'Kembali ke Edit Profil',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KeamananAkunPage extends StatelessWidget {
  const KeamananAkunPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Keamanan Akun'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Lindungi akses akun', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        SizedBox(height: 3),
                        Text('Gunakan kata sandi yang berbeda dari akun lain.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LupaKataSandiPage(
                          title: 'Atur Ulang Kata Sandi',
                          returnLabel: 'Kembali ke Pengaturan',
                        ),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock_outline_rounded, size: 18),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Atur ulang kata sandi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                Text('Lanjutkan dengan email akun', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.iconSecondary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BahasaPage extends StatelessWidget {
  const BahasaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Bahasa'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bahasa aplikasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        SizedBox(height: 3),
                        Text('Bahasa antarmuka yang tersedia pada prototype ini.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Bahasa Indonesia', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              Text('Sedang digunakan', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PengaturanNotifikasiPage extends StatefulWidget {
  final UserProfile profile;

  const PengaturanNotifikasiPage({super.key, required this.profile});

  @override
  State<PengaturanNotifikasiPage> createState() => _PengaturanNotifikasiPageState();
}

class _PengaturanNotifikasiPageState extends State<PengaturanNotifikasiPage> {
  late bool _pesanan;
  late bool _promo;

  @override
  void initState() {
    super.initState();
    _pesanan = widget.profile.notifPesanan;
    _promo = widget.profile.notifPromo;
  }

  Future<void> _save({required bool prevPesanan, required bool prevPromo}) async {
    try {
      await ProfilBloc.updateProfil({
        'notif_pesanan': _pesanan,
        'notif_promo': _promo,
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _pesanan = prevPesanan;
          _promo = prevPromo;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan notifikasi: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Pengaturan Notifikasi'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notifikasi aplikasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        SizedBox(height: 3),
                        Text('Pilih jenis pemberitahuan yang ingin diterima.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.primary,
                          title: const Text('Pembaruan pesanan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          subtitle: const Text('Perubahan status dan kesiapan pesanan.', style: TextStyle(fontSize: 10)),
                          value: _pesanan,
                          onChanged: (v) {
                            final prevP = _pesanan;
                            final prevPr = _promo;
                            setState(() => _pesanan = v);
                            _save(prevPesanan: prevP, prevPromo: prevPr);
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.primary,
                          title: const Text('Promo dan penawaran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          subtitle: const Text('Kabar voucher dan penawaran LAKSANA COFFEE.', style: TextStyle(fontSize: 10)),
                          value: _promo,
                          onChanged: (v) {
                            final prevP = _pesanan;
                            final prevPr = _promo;
                            setState(() => _promo = v);
                            _save(prevPesanan: prevP, prevPromo: prevPr);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrivasiAkunPage extends StatelessWidget {
  final UserProfile? profile;

  const PrivasiAkunPage({super.key, this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Privasi Akun'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Data dan privasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        SizedBox(height: 3),
                        Text('Lihat informasi akun yang digunakan untuk memproses pesanan.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _infoBox('Informasi pribadi', 'Nama dan nomor HP membantu barista mengenali pesanan. Nomor meja digunakan untuk Dine-in.'),
                  const SizedBox(height: 8),
                  _infoBox('Riwayat pesanan', 'Detail menu dan pembayaran dapat dilihat kembali dari Riwayat Pesanan.'),
                  if (profile != null) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => InfoPribadiPage(profile: profile!),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.person_outline_rounded, size: 18),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Info pribadi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  Text('Lihat nama kontak dan informasi akun', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.iconSecondary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoBox(String t, String d) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(d, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class TentangAplikasiPage extends StatelessWidget {
  const TentangAplikasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Tentang Aplikasi'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        ClipOval(
                          child: Image.asset(
                            'assets/images/mascot.png',
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'LAKSANA COFFEE',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          'Good Coffee, Better Days',
                          style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Laksanakan harimu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text(
                          'Jelajahi kopi, minuman, dan camilan, lalu pantau pesananmu sampai siap.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
