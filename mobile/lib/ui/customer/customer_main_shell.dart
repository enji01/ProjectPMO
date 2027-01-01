import 'package:flutter/material.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/customer/home_page.dart';
import 'package:laksana_coffee/ui/customer/keranjang_page.dart';
import 'package:laksana_coffee/ui/customer/menu_page.dart';
import 'package:laksana_coffee/ui/customer/profil_page.dart';
import 'package:laksana_coffee/ui/customer/riwayat_pesanan_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// Wadah navigasi utama Pelanggan dengan 4 tab bawah (UI/02 & UI/07).
class CustomerMainShell extends StatefulWidget {
  final CartNotifier cart;
  final int initialTab;

  const CustomerMainShell({
    super.key,
    required this.cart,
    this.initialTab = 0,
  });

  @override
  State<CustomerMainShell> createState() => _CustomerMainShellState();
}

class _CustomerMainShellState extends State<CustomerMainShell> {
  late int _currentTab;
  String _selectedMenuChip = 'Baru';
  int _menuSelectionRevision = 0;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  void _openMenuWithFilter(String chip) {
    setState(() {
      _selectedMenuChip = chip;
      _menuSelectionRevision++;
      _currentTab = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        cart: widget.cart,
        onSelectCategory: _openMenuWithFilter,
      ),
      MenuPage(
        cart: widget.cart,
        initialChip: _selectedMenuChip,
        selectionRevision: _menuSelectionRevision,
      ),
      RiwayatPesananPage(cart: widget.cart),
      ProfilPage(cart: widget.cart),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentTab,
            children: pages,
          ),
          // Jembatan menuju Keranjang saat item > 0 (Opsi P1)
          if (_currentTab == 0 || _currentTab == 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LaksanaFloatingCartBar(
                cart: widget.cart,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => KeranjangPage(cart: widget.cart),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 68,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
            _navItem(1, Icons.coffee_outlined, Icons.coffee_rounded, 'Menu'),
            _navItem(
              2,
              Icons.receipt_long_outlined,
              Icons.receipt_long_rounded,
              'Pesanan',
            ),
            _navItem(
              3,
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    final isActive = _currentTab == index;
    return InkWell(
      onTap: () => setState(() => _currentTab = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 20,
              color: isActive ? AppColors.iconPrimary : AppColors.iconSecondary,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
