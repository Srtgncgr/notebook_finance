import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/sound_manager.dart';

class NotebookBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final List<NotebookBottomNavItem> items;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final bool playSound;

  const NotebookBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.playSound = true,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.surface,
          border: const Border(
            top: BorderSide(color: Color(0xFF4B4439), width: 1.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            if (playSound) {
              SoundManager.playButtonClick();
            }
            onTap?.call(index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: selectedItemColor ?? AppColors.primary,
          unselectedItemColor: unselectedItemColor ?? AppColors.foreground.withOpacity(0.7),
          selectedLabelStyle: AppTypography.caption.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: AppTypography.caption.copyWith(fontSize: 10),
          selectedIconTheme: const IconThemeData(size: 22),
          unselectedIconTheme: const IconThemeData(size: 20),
          items: items.map((item) => item.toBottomNavigationBarItem()).toList(),
        ),
      ),
    );
  }
}

class NotebookBottomNavItem {
  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final String? badge;
  const NotebookBottomNavItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    this.badge,
  });

  BottomNavigationBarItem toBottomNavigationBarItem() {
    return BottomNavigationBarItem(
      icon: _buildIcon(false),
      activeIcon: _buildIcon(true),
      label: label,
    );
  }

  Widget _buildIcon(bool isActive) {
    final iconData = isActive ? (activeIcon ?? icon) : icon;
    
    if (badge != null && badge!.isNotEmpty) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(iconData),
          Positioned(
            right: -8,
            top: -8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppColors.destructive,
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }
    
    return Icon(iconData);
  }
}

// Predefined bottom navigation items
class NotebookBottomNavItems {
  static const home = NotebookBottomNavItem(
    label: 'Ana Sayfa',
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
  );

  static const analytics = NotebookBottomNavItem(
    label: 'Analitik',
    icon: Icons.analytics_outlined,
    activeIcon: Icons.analytics,
  );

  static const budget = NotebookBottomNavItem(
    label: 'Bütçe',
    icon: Icons.account_balance_wallet_outlined,
    activeIcon: Icons.account_balance_wallet,
  );

  static const profile = NotebookBottomNavItem(
    label: 'Profil',
    icon: Icons.person_outline,
    activeIcon: Icons.person,
  );

  static const expenses = NotebookBottomNavItem(
    label: 'Harcamalar',
    icon: Icons.receipt_outlined,
    activeIcon: Icons.receipt,
  );

  static const categories = NotebookBottomNavItem(
    label: 'Kategoriler',
    icon: Icons.category_outlined,
    activeIcon: Icons.category,
  );

  static const settings = NotebookBottomNavItem(
    label: 'Ayarlar',
    icon: Icons.settings_outlined,
    activeIcon: Icons.settings,
  );
}
