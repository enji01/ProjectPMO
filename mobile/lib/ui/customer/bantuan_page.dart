import 'package:flutter/material.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/detail_pesanan_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman Bantuan Pelanggan (UI/05, UI/06, & UI/07).
class BantuanPage extends StatelessWidget {
  final PesananModel? pesanan;
  final CartNotifier? cart;

  const BantuanPage({super.key, this.pesanan, this.cart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Bantuan'),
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
                          'Ada yang bisa dibantu?',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Informasi pembayaran, Pickup, dan Dine-in.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _faqCard(
                    'Bagaimana saya tahu pesanan siap?',
                    'Cek Status Pesanan. Untuk Pickup, ambil di counter saat siap. Untuk Dine-in, tunggu di meja.',
                  ),
                  _faqCard(
                    'Di mana bukti pembayaran?',
                    'Buka Detail Pesanan untuk melihat metode dan total pembayaran.',
                  ),
                  _faqCard(
                    'Pesanan belum ditemukan?',
                    'Sebutkan nomor pesanan atau nomor meja kepada barista.',
                  ),
                ],
              ),
            ),
            if (pesanan != null && cart != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: LaksanaPrimaryButton(
                  label: 'Lihat Detail Pesanan',
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => DetailPesananPage(
                          pesanan: pesanan!,
                          cart: cart!,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _faqCard(String q, String a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            a,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
