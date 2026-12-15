import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/page_frame.dart';

class LibraryShell extends StatelessWidget {
  const LibraryShell({
    super.key,
    required this.back,
    required this.busy,
    required this.screenKey,
    required this.topPadding,
    required this.child,
    this.scrollable = true,
    this.tabIndex,
    this.onTabSelected,
  });

  final VoidCallback? back;
  final bool busy;
  final Key screenKey;
  final double topPadding;
  final Widget child;
  final bool scrollable;
  final int? tabIndex;
  final ValueChanged<int>? onTabSelected;

  @override
  Widget build(BuildContext context) {
    final screen = scrollable
        ? PageScrollFrame(key: screenKey, topPadding: topPadding, child: child)
        : KeyedSubtree(key: screenKey, child: child);
    return PopScope(
      canPop: !busy && back == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) back?.call();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: back == null ? null : BackButton(onPressed: back),
          centerTitle: true,
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_outlined, color: forest, size: 30),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'E-Library',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    fontVariations: [FontVariation.weight(750)],
                    letterSpacing: -0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: MediaQuery.disableAnimationsOf(context)
              ? screen
              : PageTransitionSwitcher(
                  duration: screenDuration,
                  transitionBuilder: (child, animation, secondaryAnimation) =>
                      FadeThroughTransition(
                        animation: animation,
                        secondaryAnimation: secondaryAnimation,
                        fillColor: Colors.transparent,
                        child: child,
                      ),
                  layoutBuilder: (entries) => Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final (index, entry) in entries.indexed)
                        _ScreenLayer(
                          key: entry.key,
                          outgoing: index != entries.length - 1,
                          child: entry,
                        ),
                    ],
                  ),
                  child: screen,
                ),
        ),
        bottomNavigationBar: tabIndex != null && onTabSelected != null
            ? Container(
                decoration: BoxDecoration(
                  color: surface,
                  border: Border(
                    top: BorderSide(color: line.withValues(alpha: 0.7)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: ink.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: surface,
                    indicatorColor: sage,
                    surfaceTintColor: Colors.transparent,
                    labelTextStyle: WidgetStateProperty.resolveWith((states) {
                      final selected = states.contains(WidgetState.selected);
                      return TextStyle(
                        color: selected ? forest : muted,
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      );
                    }),
                    iconTheme: WidgetStateProperty.resolveWith((states) {
                      final selected = states.contains(WidgetState.selected);
                      return IconThemeData(color: selected ? forest : muted);
                    }),
                  ),
                  child: NavigationBar(
                    height: 64,
                    selectedIndex: tabIndex!,
                    onDestinationSelected: busy ? null : onTabSelected,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.grid_view_outlined),
                        selectedIcon: Icon(Icons.grid_view_rounded),
                        label: 'Browse',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.library_books_outlined),
                        selectedIcon: Icon(Icons.library_books_rounded),
                        label: 'My Library',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _ScreenLayer extends StatelessWidget {
  const _ScreenLayer({super.key, required this.outgoing, required this.child});

  final bool outgoing;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: outgoing,
    child: ExcludeFocus(
      excluding: outgoing,
      child: ExcludeSemantics(excluding: outgoing, child: child),
    ),
  );
}
