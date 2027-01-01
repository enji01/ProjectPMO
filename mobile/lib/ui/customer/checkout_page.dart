import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/ewallet.dart';
import 'package:laksana_coffee/model/promo.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/detail_pembayaran_page.dart';
import 'package:laksana_coffee/ui/customer/kode_promo_page.dart';
import 'package:laksana_coffee/ui/customer/tambah_produk_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';
import 'package:laksana_coffee/widget/warning_dialog.dart';

/// Halaman Checkout: Pickup / Dine-in (Modal Keypad Nomor Meja), Voucher/Promo, & E-Wallet
/// (UI/04, UI/05, UI/06, & Nomor Meja · Dine-in.png).
class CheckoutPage extends StatefulWidget {
  final CartNotifier cart;

  const CheckoutPage({super.key, required this.cart});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  List<Ewallet> _wallets = [];
  List<Promo> _promos = [];
  bool _loadingMeta = true;
  String? _metaError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _loadingMeta = true;
      _metaError = null;
    });
    try {
      final results = await Future.wait([
        TransaksiBloc.getEwallets(),
        TransaksiBloc.getPromos(hanyaAktif: true),
      ]);
      if (!mounted) return;
      final loadedWallets = results[0] as List<Ewallet>;
      final loadedPromos = results[1] as List<Promo>;

      setState(() {
        _wallets = loadedWallets;
        _promos = loadedPromos;
        _loadingMeta = false;
      });

      // Default voucher cashback ditampilkan pada kartu Checkout jika belum ada promo aktif
      if (widget.cart.promoAktif == null && loadedPromos.isNotEmpty) {
        final cashback = loadedPromos.where((p) => p.isCashback).firstOrNull;
        if (cashback != null) {
          widget.cart.pilihPromo(cashback);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingMeta = false;
          _metaError = e.toString();
        });
      }
    }
  }

  Future<void> _buatPesanan() async {
    final cart = widget.cart;
    if (cart.caraMenikmati == 'Dine-in' &&
        (cart.nomorMeja == null || cart.nomorMeja!.isEmpty)) {
      _showWarning('Silakan isi Nomor Meja terlebih dahulu untuk mode Dine-in.');
      return;
    }

    final selectedWallet = _wallets
        .where((w) => w.kodeWallet == cart.metodePembayaran)
        .firstOrNull;
    if (selectedWallet != null && selectedWallet.saldo < cart.totalBayar) {
      _showWarning(
        'Saldo ${selectedWallet.namaWallet} (${formatRupiah(selectedWallet.saldo)}) tidak cukup untuk total ${formatRupiah(cart.totalBayar)}.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final pesanan = await TransaksiBloc.buatPesanan(cart);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DetailPembayaranPage(
            pesanan: pesanan,
            cart: cart,
            walletBalance: selectedWallet?.saldo ?? 0,
          ),
        ),
      );
    } catch (e) {
      if (mounted) _showWarning(e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showWarning(String message) {
    showDialog(
      context: context,
      builder: (_) => WarningDialog(description: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.cart,
      builder: (context, _) {
        final cart = widget.cart;
        final promo = cart.promoAktif;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                const LaksanaAppHeader(title: 'Checkout'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Cara menikmati: Pickup / Dine-in
                        const Text(
                          'Cara menikmati',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _deliveryTile(
                                icon: Icons.shopping_bag_outlined,
                                title: 'Pickup',
                                subtitle: 'Ambil di counter',
                                selected: cart.caraMenikmati == 'Pickup',
                                onTap: () => cart.setCaraMenikmati('Pickup'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _deliveryTile(
                                icon: Icons.table_restaurant_outlined,
                                title: 'Dine-in',
                                subtitle: 'Makan di tempat',
                                selected: cart.caraMenikmati == 'Dine-in',
                                onTap: () => cart.setCaraMenikmati('Dine-in'),
                              ),
                            ),
                          ],
                        ),

                        // Baris Nomor Meja saat Dine-in dipilih (UI/04 & 05)
                        if (cart.caraMenikmati == 'Dine-in') ...[
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: _openNomorMejaSheet,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Nomor meja',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          cart.nomorMeja == null
                                              ? 'Belum diisi'
                                              : 'Meja ${cart.nomorMeja}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Text(
                                    'Isi / ubah',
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
                        ],
                        const SizedBox(height: 16),

                        // Ringkasan Pesanan
                        const Text(
                          'Ringkasan Pesanan',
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
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: cart.items.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    LaksanaProductImage(
                                      gambar: item.produk.gambar,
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
                                            item.produk.namaProduk ?? '',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            '${item.jumlah}× • ${item.customLabel}',
                                            style: const TextStyle(
                                              fontSize: 9.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      formatRupiah(
                                        item.subtotalItem,
                                        withSpace: true,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Pakai Voucher / Promo (Non-Stackable)
                        GestureDetector(
                          onTap: _openPromoPicker,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.confirmation_number_outlined,
                                      size: 17,
                                      color: AppColors.textPrimary,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Pakai Voucher / Kode Promo',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 18,
                                      color: AppColors.iconSecondary,
                                    ),
                                  ],
                                ),
                                if (promo != null) ...[
                                  const Divider(height: 16),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          promo.isDiskon ? 'Promo' : 'App',
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textInverse,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          promo.judul,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (cart.promoMemenuhiSyarat)
                                        const LaksanaStatusBadge(status: 'Aktif'),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    promo.deskripsi,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (promo.isCashback &&
                                      !cart.promoMemenuhiSyarat) ...[
                                    const SizedBox(height: 8),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => TambahProdukPage(
                                              cart: cart,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.voucherAlertBg,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.info_outline_rounded,
                                              size: 14,
                                              color: AppColors.voucherHighlight,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                'Belum memenuhi minimum pembelian. Tambah pesanan ${formatRupiah(cart.kekuranganMinimumVoucher)} lagi untuk menggunakan voucher ini.',
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: AppColors.voucherHighlight,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    'Berlaku hingga ${promo.berlakuSampai}',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Pilih Opsi Pembayaran
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Pilih Opsi Pembayaran',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        OpsiPembayaranInfoPage(wallets: _wallets),
                                  ),
                                );
                              },
                              child: const Text(
                                'Info Saldo',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textLink,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_loadingMeta)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        else if (_metaError != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.voucherAlertBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Gagal memuat saldo E-Wallet & promo. Pastikan server API aktif.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _loadMeta,
                                  child: const Text('Muat Ulang'),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: _wallets.map((w) {
                                final isSelected =
                                    cart.metodePembayaran == w.kodeWallet;
                                final cukup = w.saldo >= cart.totalBayar;
                                return InkWell(
                                  onTap: () =>
                                      cart.setMetodePembayaran(w.kodeWallet),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 34,
                                          height: 24,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: w.brandColor,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            w.kodeWallet.length >= 3
                                                ? w.kodeWallet.substring(0, 3)
                                                : w.kodeWallet,
                                            style: const TextStyle(
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textInverse,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                w.namaWallet,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              Text(
                                                'Saldo ${formatRupiah(w.saldo)}${cukup ? '' : ' (Kurang)'}',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: cukup
                                                      ? AppColors.textSecondary
                                                      : AppColors.error,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          isSelected
                                              ? Icons.radio_button_checked_rounded
                                              : Icons.radio_button_off_rounded,
                                          size: 20,
                                          color: isSelected
                                              ? AppColors.success
                                              : AppColors.border,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // Footer Total & Buat Pesanan
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Column(
                    children: [
                      if (cart.potonganDiskon > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Diskon Promo (20%)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.voucherActiveText,
                                ),
                              ),
                              Text(
                                '-${formatRupiah(cart.potonganDiskon)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.voucherActiveText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (cart.estimasiCashback > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Estimasi Cashback',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.voucherHighlight,
                                ),
                              ),
                              Text(
                                formatRupiah(cart.estimasiCashback),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.voucherHighlight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pembayaran',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            formatRupiah(cart.totalBayar, withSpace: true),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LaksanaPrimaryButton(
                        label: 'Buat Pesanan',
                        isLoading: _submitting,
                        onPressed: _buatPesanan,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _deliveryTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceSecondary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.borderSelectedDark : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textPrimary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: AppColors.textSecondary,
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

  void _openNomorMejaSheet() {
    showModalBottomSheet<void>(
      context: context,
      barrierColor: AppColors.overlayBackdrop,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NomorMejaBottomSheet(
        initialNomor: widget.cart.nomorMeja ?? '',
        onConfirm: (val) => widget.cart.setNomorMeja(val),
      ),
    );
  }

  void _openPromoPicker() {
    showModalBottomSheet<void>(
      context: context,
      barrierColor: AppColors.overlayBackdrop,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Promo (Maks. 1 per Transaksi)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ..._promos.map((p) {
                final selected =
                    widget.cart.promoAktif?.kodePromo == p.kodePromo;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${p.judul} (${p.kodePromo})',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    p.deskripsi,
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  onTap: () {
                    widget.cart.pilihPromo(p);
                    Navigator.pop(ctx);
                  },
                );
              }),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => KodePromoPage(cart: widget.cart),
                          ),
                        );
                      },
                      child: const Text('Masukkan Kode Promo'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      widget.cart.pilihPromo(null);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Lepas Promo'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bottom Sheet Keypad Nomor Meja persis UI/Nomor Meja · Dine-in.png.
class _NomorMejaBottomSheet extends StatefulWidget {
  final String initialNomor;
  final ValueChanged<String> onConfirm;

  const _NomorMejaBottomSheet({
    required this.initialNomor,
    required this.onConfirm,
  });

  @override
  State<_NomorMejaBottomSheet> createState() => _NomorMejaBottomSheetState();
}

class _NomorMejaBottomSheetState extends State<_NomorMejaBottomSheet> {
  late String _angka;

  @override
  void initState() {
    super.initState();
    _angka = widget.initialNomor;
  }

  void _press(String digit) {
    if (_angka.length >= 3) return;
    setState(() => _angka += digit);
  }

  void _backspace() {
    if (_angka.isEmpty) return;
    setState(() => _angka = _angka.substring(0, _angka.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nomor meja',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Masukkan nomor yang tertera di mejamu.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              _angka.isEmpty ? 'Masukkan nomor' : _angka,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _angka.isEmpty
                    ? AppColors.textPrimary
                    : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _keypadRow(['1', '2', '3']),
          const SizedBox(height: 8),
          _keypadRow(['4', '5', '6']),
          const SizedBox(height: 8),
          _keypadRow(['7', '8', '9']),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _keyTile('Hapus', _backspace),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _keyTile('0', () => _press('0')),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LaksanaPrimaryButton(
            label: 'Pakai nomor meja',
            onPressed: _angka.isEmpty
                ? null
                : () {
                    widget.onConfirm(_angka);
                    Navigator.of(context).pop();
                  },
          ),
        ],
      ),
    );
  }

  Widget _keypadRow(List<String> digits) {
    return Row(
      children: digits
          .map(
            (d) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: d == digits.last ? 0 : 8),
                child: _keyTile(d, () => _press(d)),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _keyTile(String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surfaceSecondary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Layar informasi opsi pembayaran (UI/05).
class OpsiPembayaranInfoPage extends StatelessWidget {
  final List<Ewallet> wallets;

  const OpsiPembayaranInfoPage({super.key, required this.wallets});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const LaksanaAppHeader(title: 'Opsi Pembayaran'),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Simulasi pembayaran E-Wallet',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Semua E-Wallet dengan saldo mencukupi (OVO, GoPay, DANA) dapat langsung menyelesaikan pembayaran.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...wallets.map((w) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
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
                              w.namaWallet,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Saldo ${formatRupiah(w.saldo)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Spacer(),
                    LaksanaPrimaryButton(
                      label: 'Kembali ke Checkout',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 12),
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
