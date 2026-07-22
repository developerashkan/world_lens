import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/mesh_background.dart';
import '../../../../core/theme/colors.dart';

class MainShellPage extends StatelessWidget {
  final Widget child;

  const MainShellPage({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: MeshBackground(
        child: Stack(
          children: [
            child,
            Positioned(
              bottom: 64,
              left: 20,
              right: 20,
              child: _buildFloatingNavbar(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingNavbar(BuildContext context) {
    final int selectedIndex = _calculateSelectedIndex(context);

    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      borderRadius: 50,
      blur: 20, // High blur for that deep liquid glass look
      color: AppColors.background.withValues(alpha: 0.25), // Darker background for consistent dark theme
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.15),
        width: 0.5,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavBarItem(
            icon: Icons.public,
            label: 'Home',
            isSelected: selectedIndex == 0,
            onTap: () => context.go('/'),
          ),
          _NavBarItem(
            icon: Icons.feed_outlined,
            label: 'News',
            isSelected: selectedIndex == 1,
            onTap: () => context.go('/news'),
          ),
          _NavBarItem(
            icon: Icons.analytics_outlined,
            label: 'Finance',
            isSelected: selectedIndex == 2,
            onTap: () => context.go('/finance'),
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/news')) return 1;
    if (location.startsWith('/finance')) return 2;
    return 0;
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Colors optimized for consistent dark theme
    final Color selectedBgColor = AppColors.surface; // Darker background for selected tab
    final Color selectedContentColor = AppColors.primary; // White text for selected tab
    final Color unselectedContentColor = AppColors.textSecondary; // Lighter text for unselected

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? selectedBgColor : Colors.transparent,
          borderRadius: BorderRadius.circular(40),
          border: isSelected ? Border.all(color: AppColors.accent.withValues(alpha: 0.5), width: 1) : Border.all(color: Colors.transparent),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? selectedContentColor : unselectedContentColor.withValues(alpha: 0.7),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? selectedContentColor : unselectedContentColor.withValues(alpha: 0.7),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 11,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
