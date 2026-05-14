import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const List<_ShellTab> _tabs = <_ShellTab>[
    _ShellTab(path: '/home', icon: Icons.home_rounded, label: 'Home'),
    _ShellTab(path: '/schedule', icon: Icons.calendar_today_rounded, label: 'Schedule'),
    _ShellTab(path: '/highlights', icon: Icons.play_circle_rounded, label: 'Highlights'),
    _ShellTab(path: '/table', icon: Icons.leaderboard_rounded, label: 'Table'),
  ];

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    final int currentIndex = _tabs.indexWhere((_ShellTab tab) => location.startsWith(tab.path));

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex < 0 ? 0 : currentIndex,
          onTap: (int index) => context.go(_tabs[index].path),
          items: _tabs
              .map(
                (_ShellTab tab) => BottomNavigationBarItem(
                  icon: Icon(tab.icon),
                  label: tab.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _ShellTab {
  const _ShellTab({
    required this.path,
    required this.icon,
    required this.label,
  });

  final String path;
  final IconData icon;
  final String label;
}
