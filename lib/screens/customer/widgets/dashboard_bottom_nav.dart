// lib/screens/customer/widgets/dashboard_bottom_nav.dart

import 'package:flutter/material.dart';

class DashboardBottomNav extends StatelessWidget {
  final int currentTab;
  final Function(int) onTabSelected;

  const DashboardBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF007DF1);

    return Container(
      height: 75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A202C).withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            0,
            'Dashboard',
            Icons.grid_view_rounded,
            Icons.grid_view_outlined,
            themeColor,
          ),
          _buildNavItem(
            1,
            'Tagihan',
            Icons.receipt_long_rounded,
            Icons.receipt_long_outlined,
            themeColor,
          ),
          _buildNavItem(
            2,
            'Pembayaran',
            Icons.account_balance_wallet_rounded,
            Icons.account_balance_wallet_outlined,
            themeColor,
          ),
          _buildNavItem(
            3,
            'Profil',
            Icons.person_rounded,
            Icons.person_outline_rounded,
            themeColor,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    String label,
    IconData selectedIcon,
    IconData unselectedIcon,
    Color themeColor,
  ) {
    final isSelected = currentTab == index;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTabSelected(index),
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 75,
            child: OverflowBox(
              minHeight: 0,
              maxHeight: 75,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Spring/bounce indicator dot or bar
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0.0,
                      end: isSelected ? 12.0 : 0.0,
                    ),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Container(
                        width: value.clamp(0.0, 12.0),
                        height: 3,
                        decoration: BoxDecoration(
                          color: themeColor,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),

                  // Animated icon container
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    transform: Matrix4.translationValues(
                      0,
                      isSelected ? -2 : 0,
                      0,
                    ),
                    child: Icon(
                      isSelected ? selectedIcon : unselectedIcon,
                      color: isSelected ? themeColor : const Color(0xFF94A3B8),
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Text label
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? themeColor : const Color(0xFF94A3B8),
                      fontSize: 10,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
