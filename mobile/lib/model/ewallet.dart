import 'package:flutter/material.dart';

/// [DI LUAR MATERI] Model saldo E-Wallet simulasi (OVO, GoPay, ShopeePay, DANA, Jenius Pay).
class Ewallet {
  final int id;
  final String kodeWallet;
  final String namaWallet;
  final int saldo;
  final String warnaHex;

  const Ewallet({
    required this.id,
    required this.kodeWallet,
    required this.namaWallet,
    required this.saldo,
    required this.warnaHex,
  });

  Color get brandColor {
    final clean = warnaHex.replaceAll('#', '');
    final parsed = int.tryParse('FF$clean', radix: 16);
    return Color(parsed ?? 0xFF4B2D83);
  }

  factory Ewallet.fromJson(Map<String, dynamic> obj) {
    return Ewallet(
      id: obj['id'] is int ? obj['id'] as int : int.tryParse('${obj['id']}') ?? 0,
      kodeWallet: obj['kode_wallet']?.toString() ?? 'OVO',
      namaWallet: obj['nama_wallet']?.toString() ?? 'OVO',
      saldo: obj['saldo'] is int
          ? obj['saldo'] as int
          : int.tryParse('${obj['saldo']}') ?? 0,
      warnaHex: obj['warna_hex']?.toString() ?? '#4B2D83',
    );
  }
}
