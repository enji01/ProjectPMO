import 'dart:async';

import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/konfirmasi_pembayaran_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';
import 'package:laksana_coffee/widget/warning_dialog.dart';

/// Layar Detail Pembayaran dengan countdown & tombol eksekusi E-Wallet (UI/05 & UI/06).
class DetailPembayaranPage extends StatefulWidget {
  final PesananModel pesanan;
  final CartNotifier cart;
  final int walletBalance;

  const DetailPembayaranPage({
    super.key,
    required this.pesanan,
    required this.cart,
    required this.walletBalance,
  });

  @override
  State<DetailPembayaranPage> createState() => _DetailPembayaranPageState();
}

class _DetailPembayaranPageState extends State<DetailPembayaranPage> {
  int _secondsLeft = 206; // 03:26 persis UI/05 & 06
  Timer? _timer;
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft > 0 && mounted) {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedCountdown {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _bayarSekarang() async {
    if (_secondsLeft <= 0) {
      showDialog(
        context: context,
        builder: (_) => const WarningDialog(
          description:
              'Batas waktu pembayaran berakhir. Silakan buat pesanan ulang.',
        ),
      );
      return;
    }
    setState(() => _isPaying = true);
    try {
      final paid = await TransaksiBloc.bayarPesanan(
        pesananId: widget.pesanan.id,
        metodePembayaran: widget.pesanan.metodePembayaran,
      );
      widget.cart.kosongkanKeranjang();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => KonfirmasiPembayaranPage(
            pesanan: paid,
            cart: widget.cart,
          ),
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
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.pesanan;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Detail Pembayaran'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Menunggu pembayaran',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Selesaikan pembayaran dengan ${o.metodePembayaran} agar pesananmu dapat segera diproses.',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Countdown Panel
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.voucherAlertBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 18,
                            color: AppColors.voucherHighlight,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Selesaikan pembayaran',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Sebelum batas waktu berakhir',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _formattedCountdown,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.voucherHighlight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (o.kodePromoDipakai != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.voucherAlertBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    o.estimasiCashback > 0
                                        ? 'Voucher cashback diterapkan'
                                        : 'Kode promo diterapkan',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.voucherHighlight,
                                    ),
                                  ),
                                  Text(
                                    'Promo ${o.kodePromoDipakai} terpenuhi',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const LaksanaStatusBadge(status: 'Aktif'),
                          ],
                        ),
                      ),

                    // Detail Pesanan Card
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
                          const Text(
                            'Detail Pesanan',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Nama pelanggan',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                o.namaPelanggan,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSecondary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.storefront_outlined,
                                  size: 16,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Laksana Coffee',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      o.caraMenikmatiLabel,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...o.items.map((it) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  LaksanaProductImage(
                                    gambar: it.gambar,
                                    size: 40,
                                    radius: 8,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          it.namaProduk,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          it.customRingkasan,
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          formatRupiah(it.subtotalItem),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${it.jumlah}x',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Detail Pembayaran Card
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
                          const Text(
                            'Detail Pembayaran',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${o.metodePembayaran} • Saldo ${formatRupiah(widget.walletBalance)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Divider(height: 18),
                          _rowSummary(
                            'Subtotal (${o.totalItemCount} item)',
                            formatRupiah(o.subtotal),
                          ),
                          if (o.potonganDiskon > 0)
                            _rowSummary(
                              'Diskon promo',
                              '-${formatRupiah(o.potonganDiskon)}',
                              valueColor: AppColors.voucherActiveText,
                            ),
                          if (o.estimasiCashback > 0)
                            _rowSummary(
                              'Estimasi cashback',
                              formatRupiah(o.estimasiCashback),
                              valueColor: AppColors.voucherHighlight,
                            ),
                          _rowSummary(
                            'ID transaksi',
                            o.idTransaksiWallet ?? '-',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembayaran',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatRupiah(o.totalBayar),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LaksanaPrimaryButton(
                    label: 'Bayar dengan ${o.metodePembayaran}',
                    isLoading: _isPaying,
                    onPressed: _bayarSekarang,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rowSummary(String left, String right, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            left,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            right,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
