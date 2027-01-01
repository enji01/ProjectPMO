import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/produk_bloc.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/produk.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman Detail Produk & Kustomisasi Minuman (UI/03 · Detail produk.png).
class DetailProdukPage extends StatefulWidget {
  final Produk produk;
  final CartNotifier cart;
  final int? favoritId;
  final String? initialSugar;
  final String? initialIce;
  final String? initialSize;

  const DetailProdukPage({
    super.key,
    required this.produk,
    required this.cart,
    this.favoritId,
    this.initialSugar,
    this.initialIce,
    this.initialSize,
  });

  @override
  State<DetailProdukPage> createState() => _DetailProdukPageState();
}

class _DetailProdukPageState extends State<DetailProdukPage> {
  late String _sugarLevel;
  late String _iceLevel;
  late String _size;
  int _qty = 1;
  bool _isFavorite = false;
  List<Produk> _rekomendasiLain = [];

  @override
  void initState() {
    super.initState();
    _sugarLevel = widget.initialSugar ?? 'Normal';
    _iceLevel = widget.initialIce ?? 'Normal Ice';
    _size = widget.initialSize ?? 'Regular';
    _isFavorite = widget.favoritId != null;
    _loadRelated();
  }

  Future<void> _loadRelated() async {
    try {
      final list = await ProdukBloc.getProduks();
      if (mounted) {
        setState(() {
          _rekomendasiLain = list
              .where((p) => p.id != widget.produk.id)
              .take(3)
              .toList();
        });
      }
    } catch (_) {}
  }

  int get _hargaEfektif {
    final base = widget.produk.hargaProduk ?? 0;
    final extra = (!widget.produk.isSnack && _size == 'Large') ? 5000 : 0;
    return base + extra;
  }

  Future<void> _simpanFavorit() async {
    try {
      if (widget.favoritId != null) {
        await TransaksiBloc.updateFavorit(
          id: widget.favoritId!,
          sugarLevel: _sugarLevel,
          iceLevel: _iceLevel,
          size: _size,
        );
      } else if (widget.produk.id != null) {
        await TransaksiBloc.tambahFavorit(
          produkId: widget.produk.id!,
          sugarLevel: widget.produk.isSnack ? 'Normal' : _sugarLevel,
          iceLevel: widget.produk.isSnack ? 'Normal Ice' : _iceLevel,
          size: widget.produk.isSnack ? 'Regular' : _size,
        );
      }
      if (!mounted) return;
      setState(() => _isFavorite = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resep disimpan ke tab Favorit!'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan favorit: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;
    final isDipsy = (p.namaProduk ?? '').toLowerCase() == 'dipsy';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Image Container dengan tombol kembali & favorit bulat putih
                    Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 240,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSecondary,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.asset(
                              'assets/images/${p.gambar}',
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.local_cafe_rounded,
                                size: 64,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: _circleBtn(
                            Icons.chevron_left_rounded,
                            () => Navigator.of(context).pop(),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: _circleBtn(
                            _isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            _simpanFavorit,
                            color: _isFavorite
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Nama Produk & Rating
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            p.namaProduk ?? '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          p.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(_hargaEfektif, withSpace: true),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.deskripsi,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Divider(height: 24),

                    if (!p.isSnack) ...[
                      _optionSection(
                        'Sugar Level',
                        ['Normal', 'Less', 'No Sugar'],
                        _sugarLevel,
                        (v) => setState(() => _sugarLevel = v),
                      ),
                      const SizedBox(height: 12),
                      _optionSection(
                        'Ice Level',
                        ['Normal Ice', 'Less Ice', 'No Ice'],
                        _iceLevel,
                        (v) => setState(() => _iceLevel = v),
                      ),
                      const SizedBox(height: 12),
                      _optionSection(
                        'Size',
                        ['Regular', 'Large'],
                        _size,
                        (v) => setState(() => _size = v),
                        displayLabel: (v) => v == 'Large' ? 'Large +5k' : v,
                      ),
                      const SizedBox(height: 18),
                    ],

                    // Section Bawah: Spesial Hari Ini (Dipsy) / Teman Ngopi (Snack) / Pilihan Lain
                    Text(
                      isDipsy
                          ? 'Spesial Hari Ini'
                          : (p.isSnack ? 'Teman Ngopi' : 'Pilihan Lain'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (isDipsy)
                      Row(
                        children: [
                          _promoMiniCard('Free Upsize Large', 25000, p.gambar),
                          const SizedBox(width: 8),
                          _promoMiniCard('Buy 2 Disc 25%', 37500, p.gambar),
                          const SizedBox(width: 8),
                          _promoMiniCard('2 Dipsy Hanya', 39000, p.gambar),
                        ],
                      )
                    else
                      Row(
                        children: _rekomendasiLain.map((rel) {
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => DetailProdukPage(
                                      produk: rel,
                                      cart: widget.cart,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                margin: EdgeInsets.only(
                                  right: rel == _rekomendasiLain.last ? 0 : 8,
                                ),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  children: [
                                    LaksanaProductImage(
                                      gambar: rel.gambar,
                                      size: 58,
                                      radius: 8,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      rel.namaProduk ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        formatRupiah(
                                          rel.hargaProduk ?? 0,
                                          withSpace: true,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textInverse,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar: Stepper - 1 + & Tambah ke Keranjang
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      Text(
                        '$_qty',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _qty++),
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LaksanaPrimaryButton(
                      height: 44,
                      label: p.isTersedia
                          ? 'Tambah ke Keranjang'
                          : 'Menu Sedang Habis',
                      onPressed: p.isTersedia
                          ? () {
                              widget.cart.tambahItem(
                                p,
                                sugarLevel: _sugarLevel,
                                iceLevel: _iceLevel,
                                size: _size,
                                jumlah: _qty,
                              );
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '$_qty× ${p.namaProduk} masuk ke keranjang',
                                  ),
                                  backgroundColor: AppColors.primary,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          : null,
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

  Widget _circleBtn(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.overlayBackdrop.withValues(alpha: 0.08),
              blurRadius: 6,
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: color ?? AppColors.textPrimary),
      ),
    );
  }

  Widget _optionSection(
    String title,
    List<String> options,
    String current,
    ValueChanged<String> onSelect, {
    String Function(String)? displayLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final selected = opt == current;
            return GestureDetector(
              onTap: () => onSelect(opt),
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      displayLabel != null ? displayLabel(opt) : opt,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.textInverse
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _promoMiniCard(String title, int price, String gambar) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Promo spesial: $title (${formatRupiah(price)})'),
              backgroundColor: AppColors.primary,
              duration: const Duration(seconds: 1),
            ),
          );
        },
        child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            LaksanaProductImage(gambar: gambar, size: 54, radius: 8),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                formatRupiah(price, withSpace: true),
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textInverse,
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
