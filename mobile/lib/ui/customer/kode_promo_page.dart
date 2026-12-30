import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/model/promo.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';
import 'package:laksana_coffee/widget/warning_dialog.dart';

/// Halaman input Kode Promo Diskon 20% (persis UI/Kode Promo · Diskon 20%.png).
class KodePromoPage extends StatefulWidget {
  final CartNotifier cart;

  const KodePromoPage({super.key, required this.cart});

  @override
  State<KodePromoPage> createState() => _KodePromoPageState();
}

class _KodePromoPageState extends State<KodePromoPage> {
  final _kodeController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.cart.promoAktif?.isDiskon == true) {
      _kodeController.text = widget.cart.promoAktif!.kodePromo;
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }

  Future<void> _terapkanKode() async {
    final kode = _kodeController.text.trim().toUpperCase();
    if (kode.isEmpty) {
      _showWarning('Ketik kode promo terlebih dahulu (contoh: LAKSANA20).');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final result = await TransaksiBloc.cekKodePromo(
        kodePromo: kode,
        subtotal: widget.cart.subtotal,
      );
      final promo = Promo.fromJson(result['promo'] as Map<String, dynamic>);
      widget.cart.pilihPromo(promo);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo ${promo.kodePromo} diterapkan!'),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _showWarning(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showWarning(String msg) {
    showDialog(
      context: context,
      builder: (_) => WarningDialog(description: msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header persis Kode Promo · Diskon 20%.png
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfacePromoSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.chevron_left_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'Kembali',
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
                  const SizedBox(width: 14),
                  const Text(
                    'Kode Promo',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Banner Promo Laksana Diskon 20%
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfacePromoSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROMO LAKSANA',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Diskon 20%',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Potongan langsung untuk subtotal pesanan.',
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const LaksanaProductImage(
                      gambar: 'lotus.png',
                      size: 86,
                      radius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Masukkan kode promo',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kodeController,
                        textCapitalization: TextCapitalization.characters,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Masukkan kode',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _kodeController.clear();
                        if (widget.cart.promoAktif?.isDiskon == true) {
                          widget.cart.pilihPromo(null);
                        }
                      },
                      child: const Text(
                        'Hapus',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ketik kode promo yang kamu punya, lalu tekan Lanjut. (Kode: LAKSANA20)',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              LaksanaPrimaryButton(
                label: 'Lanjut',
                isLoading: _isLoading,
                onPressed: _terapkanKode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
