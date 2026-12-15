import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

class LibraryShell extends StatelessWidget {
  const LibraryShell({
    super.key,
    required this.back,
    required this.busy,
    required this.screenKey,
    required this.topPadding,
    required this.child,
  });

  final VoidCallback? back;
  final bool busy;
  final Key screenKey;
  final double topPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = SingleChildScrollView(
      key: screenKey,
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(20, topPadding, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: child,
        ),
      ),
    );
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
