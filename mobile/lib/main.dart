import 'package:flutter/material.dart';
import 'package:laksana_coffee/config/app_theme.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/auth/splash_promo_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LaksanaCoffeeApp());
}

class LaksanaCoffeeApp extends StatefulWidget {
  const LaksanaCoffeeApp({super.key});

  @override
  State<LaksanaCoffeeApp> createState() => _LaksanaCoffeeAppState();
}

class _LaksanaCoffeeAppState extends State<LaksanaCoffeeApp> {
  final CartNotifier _cart = CartNotifier();

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laksana Coffee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: SplashPromoPage(cart: _cart),
    );
  }
}
