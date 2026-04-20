import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../providers/app_providers.dart';

class MainScaffold extends ConsumerWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  static const _tabs = [
    _TabItem(icon: Icons.home_rounded,          activeIcon: Icons.home_rounded,          label: 'Home',          path: '/home'),
    _TabItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded, label: 'Notifications', path: '/notifications'),
    _TabItem(icon: Icons.settings_outlined,      activeIcon: Icons.settings_rounded,      label: 'Settings',      path: '/settings'),
  ];

  int _indexForLocation(String location) {
    for (var i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final current  = _indexForLocation(location);
    final unread   = ref.watch(unreadCountProvider);
    final isDark   = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          // Ashoka light color (light star) for bottom nav border
          border: Border(
            top: BorderSide(
              color: isDark
                  ? AppColors.ashokaMaroon.withOpacity(0.4)
                  : AppColors.ashokaRed.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.ashokaMaroon.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: current,
          onTap: (i) => context.go(_tabs[i].path),
          backgroundColor: isDark
              ? AppColors.bottomNavColorDark
              : AppColors.bottomNavColor,
          selectedItemColor: AppColors.ashokaMaroon,
          unselectedItemColor: AppColors.bottomNavUnselected,
          items: _tabs.map((tab) {
            final isNotif  = tab.path == '/notifications';
            final isActive = _tabs.indexOf(tab) == current;
            return BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(isActive ? tab.activeIcon : tab.icon),
                  if (isNotif && unread > 0)
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.ashokaRed,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                            minWidth: 16, minHeight: 16),
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              label: tab.label,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;
  const _TabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.path,
  });

  int indexOf(_TabItem t) => 0;
}

extension _TabItemList on List<_TabItem> {
  int indexOf(_TabItem item) {
    for (var i = 0; i < length; i++) {
      if (this[i].path == item.path) return i;
    }
    return 0;
  }
}
