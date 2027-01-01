import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/logout_bloc.dart';
import 'package:laksana_coffee/bloc/profil_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/user_info.dart';
import 'package:laksana_coffee/model/login.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/auth/welcome_page.dart';
import 'package:laksana_coffee/ui/customer/bantuan_page.dart';
import 'package:laksana_coffee/ui/customer/pengaturan_page.dart';
import 'package:laksana_coffee/ui/customer/riwayat_pesanan_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman Profil Utama Pelanggan (UI/07 Layar 1).
class ProfilPage extends StatefulWidget {
  final CartNotifier cart;

  const ProfilPage({super.key, required this.cart});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  String _nama = 'Kelompok 1';
  String _noHp = '0812 3456 7890';
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfil();
  }

  Future<void> _loadProfil() async {
    final idLokal = await UserInfo().getUserID() ?? 0;
    final namaLokal = await UserInfo().getNama();
    final emailLokal = await UserInfo().getEmail();
    final hpLokal = await UserInfo().getNoHp();
    final roleLokal = await UserInfo().getRole();
    if (mounted) {
      setState(() {
        _nama = namaLokal;
        _noHp = hpLokal;
        _profile ??= UserProfile(
          id: idLokal,
          nama: namaLokal,
          email: emailLokal,
          noHp: hpLokal,
          role: roleLokal,
        );
      });
    }
    try {
      final p = await ProfilBloc.getProfil();
      if (mounted) {
        setState(() {
          _profile = p;
          _nama = p.nama;
          _noHp = p.noHp;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),

              // Profile Card
              GestureDetector(
                onTap: () async {
                  if (_profile == null) return;
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EditProfilPage(profile: _profile!),
                    ),
                  );
                  _loadProfil();
                },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceSecondary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.iconSecondary,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _nama,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _noHp,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.iconSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _menuRow(
                      Icons.history_rounded,
                      'Riwayat Pesanan',
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RiwayatPesananPage(
                            cart: widget.cart,
                            showBackArrow: true,
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    _menuRow(
                      Icons.account_balance_wallet_outlined,
                      'Metode Pembayaran',
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MetodePembayaranPage(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    _menuRow(
                      Icons.settings_outlined,
                      'Pengaturan',
                      () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PengaturanPage(profile: _profile),
                          ),
                        );
                        _loadProfil();
                      },
                    ),
                    const Divider(height: 1),
                    _menuRow(
                      Icons.help_outline_rounded,
                      'Bantuan',
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BantuanPage(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    _menuRow(
                      Icons.info_outline_rounded,
                      'Tentang Aplikasi',
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TentangAplikasiPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              LaksanaPrimaryButton(
                label: 'Keluar',
                leadingIcon: Icons.logout_rounded,
                onPressed: () async {
                  await LogoutBloc.logout();
                  widget.cart.kosongkanKeranjang();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => WelcomePage(cart: widget.cart),
                    ),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuRow(IconData icon, String title, VoidCallback onTap) {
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
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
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
