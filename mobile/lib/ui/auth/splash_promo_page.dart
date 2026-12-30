import 'dart:async';

import 'package:flutter/material.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/user_info.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/auth/welcome_page.dart';
import 'package:laksana_coffee/ui/barista/barista_main_shell.dart';
import 'package:laksana_coffee/ui/customer/customer_main_shell.dart';
import 'package:laksana_coffee/ui/owner/owner_main_shell.dart';

/// Halaman pembuka promo Laksana Coffee (UI/01 Layar 1) + cek sesi login otomatis (Pertemuan 14).
class SplashPromoPage extends StatefulWidget {
  final CartNotifier cart;

  const SplashPromoPage({super.key, required this.cart});

  @override
  State<SplashPromoPage> createState() => _SplashPromoPageState();
}

class _SplashPromoPageState extends State<SplashPromoPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _navigateNext);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;
    final token = await UserInfo().getToken();
    final role = await UserInfo().getRole();
    if (!mounted) return;

    Widget target;
    if (token != null && token.isNotEmpty) {
      if (role == 'barista') {
        target = BaristaMainShell(cart: widget.cart);
      } else if (role == 'owner') {
        target = OwnerMainShell(cart: widget.cart);
      } else {
        target = CustomerMainShell(cart: widget.cart);
      }
    } else {
      target = WelcomePage(cart: widget.cart);
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      body: GestureDetector(
        onTap: () {
          _timer?.cancel();
          _navigateNext();
        },
        child: Stack(
          children: [
            // Aksen sudut atas-kiri (Terracotta) & atas-kanan (Taupe lembut)
            Positioned(
              top: -36,
              left: -36,
              child: Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: -36,
              right: -36,
              child: Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: AppColors.waveAccentLight,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -36,
              left: -36,
              child: Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: AppColors.waveAccentLight,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -36,
              right: -36,
              child: Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 28),
                  ClipOval(
                    child: Image.asset(
                      'assets/images/mascot.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'LAKSANA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text(
                    'COFFEE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'LAKSANAKAN\nHARIMU',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kopi pilihan, teman setiap momen',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Image.asset(
                        'assets/images/splash_cups.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
