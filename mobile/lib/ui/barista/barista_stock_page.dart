import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/produk_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/produk.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// [DI LUAR MATERI] Halaman Kontrol Ketersediaan Menu (Tersedia / Habis) untuk Kasir/Barista.
class BaristaStockPage extends StatefulWidget {
  const BaristaStockPage({super.key});

  @override
  State<BaristaStockPage> createState() => _BaristaStockPageState();
}

class _BaristaStockPageState extends State<BaristaStockPage> {
  final _searchCtrl = TextEditingController();
  String _activeCat = 'Semua';
  List<Produk> _items = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final list = await ProdukBloc.getProduks();
      if (mounted) {
        setState(() {
          _items = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = e.toString();
        });
      }
    }
  }

  Future<void> _toggleStok(Produk p, bool value) async {
    try {
      final updated = await ProdukBloc.ubahStokBarista(
        id: p.id!,
        isTersedia: value,
      );
      if (mounted) {
        setState(() {
          final i = _items.indexWhere((e) => e.id == p.id);
          if (i >= 0) _items[i] = updated;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah stok: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = _items.where((p) {
      final matchCat = _activeCat == 'Semua' || p.kategori == _activeCat;
      final matchQ =
          q.isEmpty || (p.namaProduk ?? '').toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Text(
                'Ketersediaan Menu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: AppColors.iconSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 12.5),
                        decoration: const InputDecoration(
                          hintText: 'Cari menu',
                          hintStyle: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  const cats = ['Semua', 'Coffee', 'Non Coffee', 'Snack'];
                  final c = cats[idx];
                  final active = c == _activeCat;
                  return GestureDetector(
                    onTap: () => setState(() => _activeCat = c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: active ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: active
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
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : _loadError != null
                      ? LaksanaErrorState(
                          message: 'Gagal memuat stok menu.',
                          onRetry: _load,
                        )
                      : filtered.isEmpty
                          ? const LaksanaEmptyState(
                              message: 'Menu tidak ditemukan pada kategori ini.',
                            )
                          : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 16),
                        itemBuilder: (context, idx) {
                          final p = filtered[idx];
                          return Row(
                            children: [
                              LaksanaProductImage(
                                gambar: p.gambar,
                                size: 52,
                                radius: 8,
                              ),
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
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        LaksanaStatusBadge(
                                          status: p.isTersedia
                                              ? 'Tersedia'
                                              : 'Habis',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${p.kategori} • ${formatRupiah(p.hargaProduk ?? 0)}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: p.isTersedia,
                                activeThumbColor: AppColors.primary,
                                onChanged: (val) => _toggleStok(p, val),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
