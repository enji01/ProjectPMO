import 'package:flutter/material.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/owner/owner_dashboard_page.dart';
import 'package:laksana_coffee/ui/owner/owner_menu_page.dart';
import 'package:laksana_coffee/ui/owner/owner_promo_page.dart';
import 'package:laksana_coffee/ui/widgets/staff_profile_page.dart';

/// [DI LUAR MATERI] Wadah navigasi bawah 4 tab untuk peran Owner.
class OwnerMainShell extends StatefulWidget {
  final CartNotifier cart;

  const OwnerMainShell({super.key, required this.cart});

  @override
  State<OwnerMainShell> createState() => _OwnerMainShellState();
}

class _OwnerMainShellState extends State<OwnerMainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const OwnerDashboardPage(),
      const OwnerMenuListPage(),
      const OwnerPromoListPage(),
      StaffProfilePage(
        cart: widget.cart,
        roleTitle: 'Owner',
        roleDescription:
            'Pantau ringkasan omzet kafe, kelola katalog menu & harga, serta aktifkan kode promo.',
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
            _item(0, Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Ringkasan'),
            _item(1, Icons.coffee_outlined, Icons.coffee_rounded, 'Menu'),
            _item(2, Icons.confirmation_number_outlined, Icons.confirmation_number_rounded, 'Promo'),
            _item(3, Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
