import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/produk_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/produk.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/detail_produk_page.dart';
import 'package:laksana_coffee/ui/customer/kode_promo_page.dart';
import 'package:laksana_coffee/ui/customer/notifikasi_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman Beranda Pelanggan (UI/02 Layar 1).
class HomePage extends StatefulWidget {
  final CartNotifier cart;
  final void Function(String chip) onSelectCategory;

  const HomePage({
    super.key,
    required this.cart,
    required this.onSelectCategory,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Produk>> _futureProduk;

  @override
  void initState() {
    super.initState();
    _futureProduk = ProdukBloc.getProduks();
  }

  void _reload() {
    setState(() {
      _futureProduk = ProdukBloc.getProduks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => _reload(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 84),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Terracotta
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.of(context).padding.top + 16,
                  20,
                  20,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(18),
                  ),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textInverse,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Mau pesan apa hari ini?',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NotifikasiPage(cart: widget.cart),
                          ),
                        );
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.textInverse,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Banner Promo Laksana Diskon 20%
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => KodePromoPage(cart: widget.cart),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF7B2E19)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'PROMO LAKSANA',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: AppColors.secondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Diskon 20%',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textInverse,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Pakai kode promo saat pesan.',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.secondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Masukkan kode',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 12,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const LaksanaProductImage(
                          gambar: 'lotus.png',
                          size: 98,
                          radius: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Dot indikator banner
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 14,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppColors.neutralIndicator,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Section 4 Kategori Shortcut
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Menu',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _categoryTile(
                      Icons.local_cafe_outlined,
                      'Coffee',
                      () => widget.onSelectCategory('Coffee'),
                    ),
                    _categoryTile(
                      Icons.local_drink_outlined,
                      'Non Coffee',
                      () => widget.onSelectCategory('Non Coffee'),
                    ),
                    _categoryTile(
                      Icons.bakery_dining_outlined,
                      'Snack',
                      () => widget.onSelectCategory('Snack'),
                    ),
                    _categoryTile(
                      Icons.favorite_border_rounded,
                      'Favorit',
                      () => widget.onSelectCategory('Favorit'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Data Dinamis dari API Produk
              FutureBuilder<List<Produk>>(
                future: _futureProduk,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.voucherAlertBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Gagal memuat menu. Pastikan server CI4 aktif.',
                                style: TextStyle(fontSize: 12, color: AppColors.error),
                              ),
                            ),
                            TextButton(
                              onPressed: _reload,
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final semua = snapshot.data ?? [];
                  final promoProduk = semua.where((p) => p.isPromo).toList();
                  final menuBaru = semua.where((p) => p.isNew).take(2).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (promoProduk.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Promo',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...promoProduk.map((p) => _promoCard(p)),
                        const SizedBox(height: 18),
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            const Text(
                              'Menu Baru!',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const LaksanaNewBadge(),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => widget.onSelectCategory('Baru'),
                              child: const Text(
                                'Lihat semua',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textLink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: menuBaru
                              .map(
                                (p) => Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: p == menuBaru.first ? 8 : 0,
                                      left: p == menuBaru.last ? 8 : 0,
                                    ),
                                    child: _newMenuCard(p),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryTile(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.textPrimary, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoCard(Produk p) {
    return GestureDetector(
      onTap: () => _openDetail(p),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            LaksanaProductImage(gambar: p.gambar, size: 58, radius: 10),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.namaProduk ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.deskripsi,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(p.hargaProduk ?? 0, withSpace: true),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: p.isTersedia ? () => _quickAdd(p) : null,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: p.isTersedia ? AppColors.primary : AppColors.buttonDisabled,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AppColors.textInverse,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _newMenuCard(Produk p) {
    return GestureDetector(
      onTap: () => _openDetail(p),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Center(
                  child: LaksanaProductImage(
                    gambar: p.gambar,
                    size: 126,
                    radius: 10,
                  ),
                ),
                const Positioned(top: 6, left: 6, child: LaksanaNewBadge()),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              p.namaProduk ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              formatRupiah(p.hargaProduk ?? 0, withSpace: true),
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(Produk p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailProdukPage(produk: p, cart: widget.cart),
      ),
    );
  }

  void _quickAdd(Produk p) {
    widget.cart.tambahItem(p);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.namaProduk} ditambahkan ke keranjang'),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}
