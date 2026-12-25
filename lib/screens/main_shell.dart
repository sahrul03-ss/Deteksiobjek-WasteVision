import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';
import 'analytics_screen.dart';
import 'camera_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  // urutan: Dashboard, Riwayat, KAMERA (tengah), Analitik, Pengaturan
  static const _pages = [
    DashboardScreen(),
    HistoryScreen(),
    CameraScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  void _go(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.02), end: Offset.zero)
                .animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
      ),
      bottomNavigationBar: _NavBar(index: _index, onTap: _go),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _NavBar({required this.index, required this.onTap});

  static const _icons = [
    Icons.grid_view_outlined,
    Icons.history,
    Icons.camera_alt,
    Icons.bar_chart,
    Icons.settings_outlined,
  ];
  static const _labels = [
    'DASHBOARD',
    'RIWAYAT',
    'KAMERA',
    'ANALITIK',
    'PENGATURAN',
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    const barH = 64.0;
    const btn = 70.0;
    return SizedBox(
      height: 104 + bottom,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barH + bottom,
            child: Container(
              color: AppColors.ink,
              padding: EdgeInsets.only(bottom: bottom),
              child: Row(
                children: [
                  for (var i = 0; i < 5; i++)
                    Expanded(
                      child: i == 2
                          ? GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(2),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    _labels[2],
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                      color: index == 2
                                          ? AppColors.yellow
                                          : AppColors.cream
                                              .withValues(alpha: 0.55),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : _NavItem(
                              icon: _icons[i],
                              label: _labels[i],
                              selected: index == i,
                              onTap: () => onTap(i),
                            ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: barH + bottom + 4 - btn / 2,
            child: Center(
              child: PressScale(
                onTap: () => onTap(2),
                child: AnimatedScale(
                  scale: index == 2 ? 1.08 : 1,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: btn,
                    height: btn,
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: index == 2
                            ? AppColors.cream
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: const Icon(Icons.camera_alt,
                        size: 34, color: AppColors.cream),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? AppColors.yellow : AppColors.cream.withValues(alpha: 0.55);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: selected ? 1.15 : 1,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                  color: color)),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            height: 3,
            width: selected ? 18 : 0,
            color: AppColors.yellow,
          ),
        ],
      ),
    );
  }
}