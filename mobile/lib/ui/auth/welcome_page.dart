import 'package:flutter/material.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/auth/login_page.dart';
import 'package:laksana_coffee/ui/auth/registrasi_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Halaman transisi pilihan Sign Up / Log-in (UI/01 Layar 2).
class WelcomePage extends StatelessWidget {
  final CartNotifier cart;

  const WelcomePage({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 280,
            child: CustomPaint(
              painter: _WelcomeWavePainter(),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  ClipOval(
                    child: Image.asset(
                      'assets/images/mascot.png',
                      width: 128,
                      height: 128,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'LAKSANA COFFEE',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '"LAKSANAKAN HARIMU"',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(flex: 3),
                  LaksanaPrimaryButton(
                    label: 'Sign Up',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RegistrasiPage(cart: cart),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LoginPage(cart: cart),
                        ),
                      );
                    },
                    child: const Text(
                      'Log-in',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backPaint = Paint()..color = AppColors.waveAccentLight;
    final backPath = Path()
      ..moveTo(0, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.25,
        0,
        size.width * 0.55,
        size.height * 0.22,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.40,
        size.width,
        size.height * 0.15,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backPath, backPaint);

    final frontPaint = Paint()..color = AppColors.accent.withValues(alpha: 0.65);
    final frontPath = Path()
      ..moveTo(0, size.height * 0.48)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.20,
        size.width * 0.70,
        size.height * 0.44,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.56,
        size.width,
        size.height * 0.34,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
