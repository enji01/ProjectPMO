import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:laksana_coffee/model/produk.dart';
import 'package:laksana_coffee/model/promo.dart';

/// [DI LUAR MATERI] Item di keranjang belanja dengan detail kustomisasi & harga per item.
class CartItem {
  final Produk produk;
  final String sugarLevel;
  final String iceLevel;
  final String size;
  int jumlah;

  CartItem({
    required this.produk,
    this.sugarLevel = 'Normal',
    this.iceLevel = 'Normal Ice',
    this.size = 'Regular',
    this.jumlah = 1,
  });

  int get tambahanSize => (!produk.isSnack && size == 'Large') ? 5000 : 0;
  int get hargaSatuanEfektif => (produk.hargaProduk ?? 0) + tambahanSize;
  int get subtotalItem => hargaSatuanEfektif * jumlah;

  String get customLabel {
    if (produk.isSnack) return 'Camilan';
    final sugarText =
        sugarLevel == 'No Sugar' ? 'No sugar' : '$sugarLevel sugar';
    final iceText = iceLevel == 'No Ice'
        ? 'No ice'
        : iceLevel == 'Less Ice'
            ? 'Less ice'
            : 'Normal ice';
    return '$sugarText • $iceText • $size';
  }

  Map<String, dynamic> toOrderItemJson() {
    return {
      'produk_id': produk.id,
      'sugar_level': produk.isSnack ? 'None' : sugarLevel,
      'ice_level': produk.isSnack ? 'None' : iceLevel,
      'size': produk.isSnack ? 'None' : size,
      'jumlah': jumlah,
    };
  }
}

/// [DI LUAR MATERI] ChangeNotifier ringan pengelola Keranjang, Mode Pickup/Dine-in,
/// serta kalkulasi Promo non-stackable (Kode Promo Diskon 20% vs Voucher Cashback 30%).
class CartNotifier extends ChangeNotifier {
  final List<CartItem> _items = [];
  String _caraMenikmati = 'Pickup'; // 'Pickup' | 'Dine-in'
  String? _nomorMeja;
  Promo? _promoAktif;
  String _metodePembayaran = 'OVO';

  List<CartItem> get items => List.unmodifiable(_items);
  String get caraMenikmati => _caraMenikmati;
  String? get nomorMeja => _nomorMeja;
  Promo? get promoAktif => _promoAktif;
  String get metodePembayaran => _metodePembayaran;

  bool get isEmpty => _items.isEmpty;
  int get totalJumlahItem => _items.fold<int>(0, (sum, item) => sum + item.jumlah);
  int get subtotal => _items.fold<int>(0, (sum, item) => sum + item.subtotalItem);

  void tambahItem(
    Produk produk, {
    String sugarLevel = 'Normal',
    String iceLevel = 'Normal Ice',
    String size = 'Regular',
    int jumlah = 1,
  }) {
    if (!produk.isTersedia) return;
    final idx = _items.indexWhere(
      (e) =>
          e.produk.id == produk.id &&
          e.sugarLevel == sugarLevel &&
          e.iceLevel == iceLevel &&
          e.size == size,
    );
    if (idx >= 0) {
      _items[idx].jumlah += jumlah;
    } else {
      _items.add(
        CartItem(
          produk: produk,
          sugarLevel: produk.isSnack ? 'None' : sugarLevel,
          iceLevel: produk.isSnack ? 'None' : iceLevel,
          size: produk.isSnack ? 'None' : size,
          jumlah: jumlah,
        ),
      );
    }
    notifyListeners();
  }

  void ubahJumlah(int index, int delta) {
    if (index < 0 || index >= _items.length) return;
    final baru = _items[index].jumlah + delta;
    if (baru <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].jumlah = baru;
    }
    notifyListeners();
  }

  void kosongkanKeranjang() {
    _items.clear();
    _caraMenikmati = 'Pickup';
    _nomorMeja = null;
    _promoAktif = null;
    _metodePembayaran = 'OVO';
    notifyListeners();
  }

  void setCaraMenikmati(String mode) {
    _caraMenikmati = mode == 'Dine-in' ? 'Dine-in' : 'Pickup';
    if (_caraMenikmati == 'Pickup') {
      _nomorMeja = null;
    }
    notifyListeners();
  }

  void setNomorMeja(String? nomor) {
    _nomorMeja = (nomor != null && nomor.trim().isNotEmpty) ? nomor.trim() : null;
    notifyListeners();
  }

  void setMetodePembayaran(String kodeWallet) {
    _metodePembayaran = kodeWallet;
    notifyListeners();
  }

  /// Hanya 1 promo boleh aktif per transaksi (RULE-05 non-stackable).
  void pilihPromo(Promo? promo) {
    _promoAktif = promo;
    notifyListeners();
  }

  bool get promoMemenuhiSyarat {
    if (_promoAktif == null) return false;
    return subtotal >= _promoAktif!.minBelanja;
  }

  int get kekuranganMinimumVoucher {
    if (_promoAktif == null) return 0;
    return max(0, _promoAktif!.minBelanja - subtotal);
  }

  /// Diskon 20% memotong subtotal; Cashback 30% tidak mengurangi total pembayaran.
  int get potonganDiskon {
    if (_promoAktif == null || !_promoAktif!.isDiskon || !promoMemenuhiSyarat) {
      return 0;
    }
    final raw = (subtotal * _promoAktif!.nilaiPersen / 100).round();
    if (_promoAktif!.maksPotongan > 0 && raw > _promoAktif!.maksPotongan) {
      return _promoAktif!.maksPotongan;
    }
    return raw;
  }

  int get estimasiCashback {
    if (_promoAktif == null || !_promoAktif!.isCashback || !promoMemenuhiSyarat) {
      return 0;
    }
    final raw = (subtotal * _promoAktif!.nilaiPersen / 100).round();
    if (_promoAktif!.maksPotongan > 0 && raw > _promoAktif!.maksPotongan) {
      return _promoAktif!.maksPotongan;
    }
    return raw;
  }

  int get totalBayar => max(0, subtotal - potonganDiskon);

  bool bisaBuatPesanan(int saldoWalletDipilih) {
    if (_items.isEmpty) return false;
    if (_caraMenikmati == 'Dine-in' &&
        (_nomorMeja == null || _nomorMeja!.isEmpty)) {
      return false;
    }
    return saldoWalletDipilih >= totalBayar;
  }
}
