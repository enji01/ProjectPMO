import 'package:flutter/material.dart';

/// [DI LUAR MATERI] Pemetaan terpusat 52 swatch warna resmi dari UI/Colors.png & DESIGN.md.
class AppColors {
  AppColors._();

  // A. Brand Core (3 Swatch)
  static const Color primary = Color(0xFF983E24);
  static const Color secondary = Color(0xFFF6F2E9);
  static const Color accent = Color(0xFFA4836F);

  // B. Surface, Background, & Overlay (9 Swatch)
  static const Color background = Color(0xFFFCFCFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF2EEEA);
  static const Color surfaceTertiary = Color(0xFFF6F2E9);
  static const Color surfaceMuted = Color(0xFFF8F4EF);
  static const Color overlayBackdrop = Color(0x66251914); // #251914 Alpha 40%
  static const Color surfaceSubtleWarm = Color(0xFFF7F5F3);
  static const Color surfaceWarmTint = Color(0xFFF4EFEB);
  static const Color surfacePromoSoft = Color(0xFFF5EDE6);

  // C. Text & Contrasts (9 Swatch)
  static const Color textPrimary = Color(0xFF2D2927);
  static const Color textSecondary = Color(0xFF70635D);
  static const Color textTertiary = Color(0xFF827A76);
  static const Color textMuted = Color(0xFF8D8885);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textLink = Color(0xFFA4836F);
  static const Color borderSelectedDark = Color(0xFF322725);
  static const Color textHighContrast = Color(0xFF060605);
  static const Color textBodyWarm = Color(0xFF6E625B);

  // D. Buttons, Borders, Inputs, & Neutral Decor (13 Swatch)
  static const Color buttonPrimary = Color(0xFF983E24);
  static const Color buttonSecondary = Color(0xFFF2EEEA);
  static const Color buttonDisabled = Color(0xFFD5D2C7);
  static const Color border = Color(0xFFE9E6E4);
  static const Color divider = Color(0xFFE9E6E4);
  static const Color iconPrimary = Color(0xFF983E24);
  static const Color iconSecondary = Color(0xFF8D8885);
  static const Color inputBackground = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFE9E6E4);
  static const Color neutralIndicator = Color(0xFFC8C8C8);
  static const Color neutralIconMuted = Color(0xFF827873);
  static const Color waveAccentSoft = Color(0xFFD5C4B5);
  static const Color waveAccentLight = Color(0xFFDACBC1);

  // E. Semantic, Status, & Voucher Highlights (13 Swatch)
  static const Color success = Color(0xFF2DBE59);
  static const Color warning = Color(0xFFE9A23B);
  static const Color error = Color(0xFFD94B4B);
  static const Color info = Color(0xFF3986D7);
  static const Color badgeGreenText = Color(0xFF28743B);
  static const Color badgeNew = Color(0xFF3BB54A);
  static const Color voucherActiveText = Color(0xFF20643C);
  static const Color successSurface = Color(0xFFEAF6ED);
  static const Color voucherHighlight = Color(0xFFC0572A);
  static const Color voucherAlertBg = Color(0xFFFFF3EE);
  static const Color voucherTrackBorder = Color(0xFFF0C9B8);
  static const Color statusProcessText = Color(0xFF83520F);
  static const Color statusProcessBg = Color(0xFFFFF2D9);

  // F. E-Wallet Brand Accents (5 Swatch)
  static const Color walletOvo = Color(0xFF4B2D83);
  static const Color walletGopay = Color(0xFF00AED6);
  static const Color walletShopeePay = Color(0xFFEE4D2D);
  static const Color walletDana = Color(0xFF118EEA);
  static const Color walletJenius = Color(0xFF2B6CB0);
}
