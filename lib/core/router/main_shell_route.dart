import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/reader/presentation/screens/mini_player.dart';
import 'app_routes.dart';

ShellRoute mainShellRoute({
  required Widget Function(BuildContext, GoRouterState, Widget) builder,
  required List<RouteBase> routes,
}) {
  return ShellRoute(
    builder: (BuildContext context, GoRouterState state, Widget child) {
      return builder(context, state, _MainShellWrapper(child: child));
    },
    routes: routes,
  );
}

class _MainShellWrapper extends StatelessWidget {
  const _MainShellWrapper({required this.child});

  final Widget child;

  static const List<_TabSpec> _tabs = <_TabSpec>[
    _TabSpec(
      path: AppRoutes.home,
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    _TabSpec(
      path: AppRoutes.library,
      label: 'Library',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
    ),
    _TabSpec(
      path: AppRoutes.scanner,
      label: 'Scan',
      icon: Icons.qr_code_scanner_outlined,
      selectedIcon: Icons.qr_code_scanner,
    ),
    _TabSpec(
      path: AppRoutes.stats,
      label: 'Stats',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
    ),
    _TabSpec(
      path: AppRoutes.profile,
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  int _indexFor(String location) {
    for (int i = 0; i < _tabs.length; i++) {
      if (location == _tabs[i].path) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).matchedLocation;
    final int index = _indexFor(location);

    return Scaffold(
      body: Column(
        children: <Widget>[
          Expanded(child: child),
          const MiniPlayer(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (int i) {
          context.go(_tabs[i].path);
        },
        destinations: _tabs
            .map(
              (_TabSpec t) => NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selectedIcon),
                label: t.label,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
