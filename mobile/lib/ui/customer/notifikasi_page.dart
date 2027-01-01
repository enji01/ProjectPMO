import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/detail_pesanan_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman Notifikasi Kabar Pesananmu (UI/02 Layar Notifikasi).
class NotifikasiPage extends StatefulWidget {
  final CartNotifier cart;

  const NotifikasiPage({super.key, required this.cart});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  late Future<List<PesananModel>> _futurePesanan;

  @override
  void initState() {
    super.initState();
    _futurePesanan = TransaksiBloc.getRiwayatPesanan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Notifikasi'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                          'Kabar pesananmu',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Pantau pembaruan pesanan dari satu tempat.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<PesananModel>>(
                    future: _futurePesanan,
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
                        return LaksanaErrorState(
                          message: 'Gagal memuat notifikasi pesanan.',
                          onRetry: () {
                            setState(() {
                              _futurePesanan = TransaksiBloc.getRiwayatPesanan();
                            });
                          },
                        );
                      }
                      final list = snapshot.data ?? [];
                      if (list.isEmpty) {
                        return const LaksanaEmptyState(
                          message: 'Belum ada pembaruan pesanan.',
                        );
                      }
                      return Column(
                        children: list.map((o) {
                          final subtitle = o.statusPesanan == 'Sedang dibuat'
                              ? 'Barista sedang meracik pesananmu.'
                              : 'Status terkini: ${o.statusPesanan}.';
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Pesanan ${o.kodeOrder} ${o.statusPesanan.toLowerCase()}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    LaksanaStatusBadge(
                                      status: o.statusPesanan == 'Sedang dibuat'
                                          ? 'Diproses'
                                          : o.statusPesanan,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  subtitle,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => DetailPesananPage(
                                          pesanan: o,
                                          cart: widget.cart,
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Lihat detail pesanan →',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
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
