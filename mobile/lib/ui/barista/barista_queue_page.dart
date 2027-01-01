import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/ui/barista/barista_order_detail_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// [DI LUAR MATERI] Halaman Antrean Pesanan Kasir/Barista (mengikuti DESIGN.md).
class BaristaQueuePage extends StatefulWidget {
  const BaristaQueuePage({super.key});

  @override
  State<BaristaQueuePage> createState() => _BaristaQueuePageState();
}

class _BaristaQueuePageState extends State<BaristaQueuePage> {
  static const List<String> _filters = [
    'Semua',
    'Pesanan diterima',
    'Pesanan dikonfirmasi',
    'Sedang dibuat',
    'Siap diambil',
    'Selesai',
  ];

  static const List<String> _stages = [
    'Pesanan diterima',
    'Pesanan dikonfirmasi',
    'Sedang dibuat',
    'Siap diambil',
    'Selesai',
  ];

  String _activeFilter = 'Semua';
  late Future<List<PesananModel>> _futureAntrean;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _futureAntrean = TransaksiBloc.getAntreanBarista(status: _activeFilter);
  }

  String? _nextStage(String current) {
    final idx = _stages.indexOf(current);
    if (idx < 0 || idx >= _stages.length - 1) return null;
    return _stages[idx + 1];
  }

  String _nextButtonLabel(String next) {
    switch (next) {
      case 'Pesanan dikonfirmasi':
        return 'Konfirmasi';
      case 'Sedang dibuat':
        return 'Mulai Racik';
      case 'Siap diambil':
        return 'Siap Diambil';
      case 'Selesai':
        return 'Selesaikan';
      default:
        return next;
    }
  }

  Future<void> _advanceOrder(PesananModel order, String nextStatus) async {
    try {
      await TransaksiBloc.ubahStatusBarista(
        pesananId: order.id,
        statusBaru: nextStatus,
      );
      if (!mounted) return;
      setState(_load);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${order.kodeOrder} diperbarui ke "$nextStatus"'),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 16,
              20,
              18,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meja Barista',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textInverse,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Pantau dan proses pesanan masuk secara real-time.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(_load),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.textInverse,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final f = _filters[idx];
                final active = f == _activeFilter;
                return GestureDetector(
                  onTap: () => setState(() {
                    _activeFilter = f;
                    _load();
                  }),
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
                      f,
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
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async => setState(_load),
              child: FutureBuilder<List<PesananModel>>(
                future: _futureAntrean,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }
                  if (snapshot.hasError) {
                    return ListView(
                      children: [
                        LaksanaErrorState(
                          message: 'Gagal memuat antrean pesanan.',
                          onRetry: () => setState(_load),
                        ),
                      ],
                    );
                  }
                  final list = snapshot.data ?? [];
                  if (list.isEmpty) {
                    return ListView(
                      children: const [
                        LaksanaEmptyState(
                          message: 'Belum ada pesanan pada kategori status ini.',
                        ),
                      ],
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final order = list[idx];
                      final next = _nextStage(order.statusPesanan);
                      return GestureDetector(
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  BaristaOrderDetailPage(pesanan: order),
                            ),
                          );
                          if (mounted) setState(_load);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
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
                                  Expanded(
                                    child: Text(
                                      'Pesanan ${order.kodeOrder} • ${order.namaPelanggan}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  LaksanaStatusBadge(status: order.statusPesanan),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${order.caraMenikmatiLabel}  |  ${order.createdAt}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              const Divider(height: 16),
                              ...order.items.map(
                                (it) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '• ${it.jumlah}× ${it.namaProduk} (${it.customRingkasan})',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Total: ${formatRupiah(order.totalBayar)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (next != null)
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: AppColors.textInverse,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        minimumSize: const Size(0, 32),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      ),
                                      onPressed: () =>
                                          _advanceOrder(order, next),
                                      child: Text(
                                        '${_nextButtonLabel(next)} ›',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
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
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
