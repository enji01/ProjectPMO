import 'dart:async';

import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/bantuan_page.dart';
import 'package:laksana_coffee/ui/customer/detail_pesanan_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman pelacakan Status Pesanan 5 Tahap + Timer Demo 5 detik/tahap (UI/05, UI/06, OQ-03).
class StatusPesananPage extends StatefulWidget {
  final PesananModel pesanan;
  final CartNotifier cart;

  const StatusPesananPage({
    super.key,
    required this.pesanan,
    required this.cart,
  });

  @override
  State<StatusPesananPage> createState() => _StatusPesananPageState();
}

class _StatusPesananPageState extends State<StatusPesananPage> {
  static const List<Map<String, String>> _stages = [
    {
      'key': 'Pesanan diterima',
      'sub': 'Kami sudah menerima pesananmu',
    },
    {
      'key': 'Pesanan dikonfirmasi',
      'sub': 'Barista mulai menyiapkan pesanan',
    },
    {
      'key': 'Sedang dibuat',
      'sub': 'Pesananmu sedang diracik oleh barista',
    },
    {
      'key': 'Siap diambil',
      'sub': 'Tunggu notifikasi berikutnya',
    },
    {
      'key': 'Selesai',
      'sub': 'Pesanan sudah diambil',
    },
  ];

  late PesananModel _pesanan;
  bool _demoTimerAktif = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pesanan = widget.pesanan;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleDemoTimer(bool value) {
    setState(() => _demoTimerAktif = value);
    _timer?.cancel();
    if (value) {
      // OQ-03: interval 5 detik per tahap
      _timer = Timer.periodic(const Duration(seconds: 5), (_) async {
        if (!mounted || _pesanan.statusPesanan == 'Selesai') {
          _timer?.cancel();
          if (mounted) setState(() => _demoTimerAktif = false);
          return;
        }
        try {
          final updated = await TransaksiBloc.simulasiMajuStatus(_pesanan.id);
          if (mounted) setState(() => _pesanan = updated);
        } catch (_) {}
      });
    }
  }

  Future<void> _refreshStatus() async {
    try {
      final fresh = await TransaksiBloc.getDetailPesanan(_pesanan.id);
      if (mounted) setState(() => _pesanan = fresh);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = _stages
        .indexWhere((s) => s['key'] == _pesanan.statusPesanan)
        .clamp(0, _stages.length - 1);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            LaksanaAppHeader(
              title: 'Status Pesanan',
              trailing: InkWell(
                onTap: _refreshStatus,
                child: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _refreshStatus,
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  children: [
                    // Kartu Header Order
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Pesanan ${_pesanan.kodeOrder}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              LaksanaStatusBadge(status: _pesanan.statusPesanan),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _pesanan.createdAt,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _pesanan.caraMenikmatiLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Stepper 5 Tahap
                    ...List.generate(_stages.length, (i) {
                      final doneOrCurrent = i <= activeIndex;
                      final isLast = i == _stages.length - 1;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: doneOrCurrent
                                      ? AppColors.primary
                                      : AppColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: doneOrCurrent
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: 2,
                                  ),
                                ),
                              ),
                              if (!isLast)
                                Container(
                                  width: 2,
                                  height: 46,
                                  color: i < activeIndex
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _stages[i]['key']!,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: doneOrCurrent
                                          ? AppColors.textPrimary
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _stages[i]['sub']!,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: doneOrCurrent
                                          ? AppColors.textSecondary
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (i < activeIndex || _pesanan.statusPesanan == 'Selesai')
                            const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.voucherActiveText,
                            ),
                        ],
                      );
                    }),

                    const SizedBox(height: 8),
                    // Ringkasan Pesanan
                    Container(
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Ringkasan Pesanan',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => DetailPesananPage(
                                        pesanan: _pesanan,
                                        cart: widget.cart,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Lihat detail',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_pesanan.totalItemCount} item',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                formatRupiah(_pesanan.totalBayar),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Bantuan
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BantuanPage(
                              pesanan: _pesanan,
                              cart: widget.cart,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.help_outline_rounded,
                              size: 18,
                              color: AppColors.iconSecondary,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Ada kendala dengan pesanan?',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Text(
                              'Bantuan',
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
                    const SizedBox(height: 12),

                    // [DI LUAR MATERI] Tombol Toggle Timer Simulasi Demo 5 detik/tahap (OQ-03)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSecondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Mode Timer Demo (5 dtk/tahap)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Aktifkan untuk simulasi progres otomatis saat presentasi',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _demoTimerAktif,
                            activeThumbColor: AppColors.primary,
                            onChanged: _pesanan.statusPesanan == 'Selesai'
                                ? null
                                : _toggleDemoTimer,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
