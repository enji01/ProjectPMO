import 'package:flutter/material.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/barista/barista_queue_page.dart';
import 'package:laksana_coffee/ui/barista/barista_stock_page.dart';
import 'package:laksana_coffee/ui/widgets/staff_profile_page.dart';

/// [DI LUAR MATERI] Wadah navigasi bawah 3 tab untuk peran Kasir/Barista.
class BaristaMainShell extends StatefulWidget {
  final CartNotifier cart;

  const BaristaMainShell({super.key, required this.cart});

  @override
  State<BaristaMainShell> createState() => _BaristaMainShellState();
}

class _BaristaMainShellState extends State<BaristaMainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const BaristaQueuePage(),
      const BaristaStockPage(),
      StaffProfilePage(
        cart: widget.cart,
        roleTitle: 'Barista',
        roleDescription:
            'Pantau antrean pesanan masuk (Pickup & Dine-in), majukan status 5 tahap, dan atur ketersediaan menu.',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: Container(
        height: 68,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _item(0, Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Antrean'),
            _item(1, Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Stok'),
            _item(2, Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _item(int idx, IconData icon, IconData activeIcon, String label) {
    final active = _tab == idx;
    return InkWell(
      onTap: () => setState(() => _tab = idx),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? activeIcon : icon,
              size: 20,
              color: active ? AppColors.iconPrimary : AppColors.iconSecondary,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
