import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/produk_bloc.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/favorit_item.dart';
import 'package:laksana_coffee/model/produk.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/detail_produk_page.dart';
import 'package:laksana_coffee/ui/customer/search_menu_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman Katalog Menu Multi-Tab: Baru, Favorit, Coffee, Non Coffee, Snack (UI/02).
class MenuPage extends StatefulWidget {
  final CartNotifier cart;
  final String initialChip;
  final int selectionRevision;

  const MenuPage({
    super.key,
    required this.cart,
    this.initialChip = 'Baru',
    this.selectionRevision = 0,
  });

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  static const List<String> _chips = [
    'Baru',
    'Favorit',
    'Coffee',
    'Non Coffee',
    'Snack',
  ];

  late String _activeChip;
  late Future<List<Produk>> _futureProduk;
  late Future<List<FavoritItem>> _futureFavorit;

  @override
  void initState() {
    super.initState();
    _activeChip = _chips.contains(widget.initialChip) ? widget.initialChip : 'Baru';
    _loadAll();
  }

  @override
  void didUpdateWidget(covariant MenuPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.initialChip != oldWidget.initialChip ||
            widget.selectionRevision != oldWidget.selectionRevision) &&
        _chips.contains(widget.initialChip)) {
      _activeChip = widget.initialChip;
    }
  }

  void _loadAll() {
    _futureProduk = ProdukBloc.getProduks();
    _futureFavorit = TransaksiBloc.getFavorit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            setState(_loadAll);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Text(
                  'Menu',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              // Search Field (UI/02)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SearchMenuPage(cart: widget.cart),
                      ),
                    );
                  },
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 17,
                          color: AppColors.iconSecondary,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Cari menu',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Text(
                          'Cari',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Filter Chips
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _chips.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final chip = _chips[index];
                    final selected = chip == _activeChip;
                    return GestureDetector(
                      onTap: () => setState(() => _activeChip = chip),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Text(
                          chip,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.textInverse
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: _activeChip == 'Favorit'
                    ? _buildFavoritBody()
                    : _buildProdukBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProdukBody() {
    return FutureBuilder<List<Produk>>(
      future: _futureProduk,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        if (snapshot.hasError) {
          return LaksanaErrorState(
            message: 'Gagal memuat menu. Ketuk ulangi untuk mencoba lagi.',
            onRetry: () => setState(_loadAll),
          );
        }

        final semua = snapshot.data ?? [];
        if (_activeChip == 'Baru') {
          final minuman = semua
              .where((p) => p.isNew && p.kategori != 'Snack')
              .toList();
          final makanan = semua
              .where((p) => p.isNew && p.kategori == 'Snack')
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 88),
            children: [
              const Text(
                'Minuman',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _buildGrid(minuman),
              const SizedBox(height: 16),
              const Text(
                'Makanan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _buildGrid(makanan),
            ],
          );
        }

        final filtered = semua.where((p) => p.kategori == _activeChip).toList();
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 88),
          itemCount: filtered.length + 1,
          separatorBuilder: (_, idx) =>
              idx == 0 ? const SizedBox(height: 8) : const Divider(height: 16),
          itemBuilder: (context, idx) {
            if (idx == 0) {
              return Text(
                _activeChip,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              );
            }
            return _buildListRow(filtered[idx - 1]);
          },
        );
      },
    );
  }

  Widget _buildGrid(List<Produk> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final p = items[index];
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
                        size: 112,
                        radius: 10,
                      ),
                    ),
                    if (p.isNew)
                      const Positioned(top: 6, left: 6, child: LaksanaNewBadge()),
                    if (!p.isTersedia)
                      const Positioned(
                        top: 6,
                        right: 6,
                        child: LaksanaStatusBadge(status: 'Habis'),
                      ),
                  ],
                ),
                const Spacer(),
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
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatRupiah(p.hargaProduk ?? 0, withSpace: true),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: p.isTersedia ? () => _quickAdd(p) : null,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: p.isTersedia
                              ? AppColors.primary
                              : AppColors.buttonDisabled,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 15,
                          color: AppColors.textInverse,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildListRow(Produk p) {
    return GestureDetector(
      onTap: () => _openDetail(p),
      child: Row(
        children: [
          LaksanaProductImage(gambar: p.gambar, size: 58, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        p.namaProduk ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (p.isNew) ...[
                      const SizedBox(width: 6),
                      const LaksanaNewBadge(),
                    ],
                    if (!p.isTersedia) ...[
                      const SizedBox(width: 6),
                      const LaksanaStatusBadge(status: 'Habis'),
                    ],
                  ],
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
                const SizedBox(height: 3),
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
          const SizedBox(width: 10),
          InkWell(
            onTap: p.isTersedia ? () => _quickAdd(p) : null,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: p.isTersedia ? AppColors.primary : AppColors.buttonDisabled,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 16,
                color: AppColors.textInverse,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritBody() {
    return FutureBuilder<List<FavoritItem>>(
      future: _futureFavorit,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        if (snapshot.hasError) {
          return LaksanaErrorState(
            message: 'Gagal memuat resep favorit.',
            onRetry: () => setState(_loadAll),
          );
        }
        final favs = snapshot.data ?? [];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 88),
          children: [
            const Text(
              'Favorit',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Menu yang sering kamu pesan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tambah lagi pakai kustomisasi tersimpan, tanpa atur ulang.',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (favs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'Belum ada resep favorit tersimpan.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              ),
            ...favs.map(_buildFavoritCard),
          ],
        );
      },
    );
  }

  Widget _buildFavoritCard(FavoritItem fav) {
    final sizeLabel = fav.size == 'Large' ? 'Large +Rp5.000' : 'Regular';
    final sugarLabel =
        fav.sugarLevel == 'No Sugar' ? 'No Sugar' : '${fav.sugarLevel} Sugar';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LaksanaProductImage(gambar: fav.gambar, size: 50, radius: 8),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fav.namaProduk,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      fav.deskripsi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(fav.hargaTotal, withSpace: true),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _miniTag(sugarLabel),
              _miniTag(fav.iceLevel),
              _miniTag(sizeLabel),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              GestureDetector(
                onTap: () => _openDetail(
                  Produk(
                    id: fav.produkId,
                    namaProduk: fav.namaProduk,
                    kategori: fav.kategori,
                    deskripsi: fav.deskripsi,
                    hargaProduk: fav.hargaDasar,
                    gambar: fav.gambar,
                    isTersedia: fav.isTersedia,
                  ),
                  favoritId: fav.id,
                  initialSugar: fav.sugarLevel,
                  initialIce: fav.iceLevel,
                  initialSize: fav.size,
                ),
                child: const Text(
                  'Ubah kustomisasi',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textLink,
                  ),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: fav.isTersedia
                      ? AppColors.primary
                      : AppColors.buttonDisabled,
                  foregroundColor: AppColors.textInverse,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                onPressed: fav.isTersedia
                    ? () {
                        widget.cart.tambahItem(
                          Produk(
                            id: fav.produkId,
                            namaProduk: fav.namaProduk,
                            kategori: fav.kategori,
                            deskripsi: fav.deskripsi,
                            hargaProduk: fav.hargaDasar,
                            gambar: fav.gambar,
                            isTersedia: fav.isTersedia,
                          ),
                          sugarLevel: fav.sugarLevel,
                          iceLevel: fav.iceLevel,
                          size: fav.size,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${fav.namaProduk} ditambahkan'),
                            duration: const Duration(seconds: 1),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    : null,
                icon: const Icon(Icons.add_rounded, size: 14),
                label: const Text(
                  'Tambah lagi',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 9.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  void _openDetail(
    Produk p, {
    int? favoritId,
    String? initialSugar,
    String? initialIce,
    String? initialSize,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailProdukPage(
          produk: p,
          cart: widget.cart,
          favoritId: favoritId,
          initialSugar: initialSugar,
          initialIce: initialIce,
          initialSize: initialSize,
        ),
      ),
    );
    if (mounted) setState(_loadAll);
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
