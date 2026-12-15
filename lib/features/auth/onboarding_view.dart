import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_heading.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.asset,
    required this.title,
    required this.subtitle,
  });

  final String asset;
  final String title;
  final String subtitle;
}

const _slides = [
  _OnboardingSlide(
    asset: 'assets/images/onboarding_discover.webp',
    title: 'Find your next read',
    subtitle: 'Browse curated ebooks and audiobooks from your library.',
  ),
  _OnboardingSlide(
    asset: 'assets/images/onboarding_listen.webp',
    title: 'Read or listen anywhere',
    subtitle: 'Switch seamlessly between ebooks and audiobooks on the go.',
  ),
  _OnboardingSlide(
    asset: 'assets/images/onboarding_shelf.webp',
    title: 'Your personal shelf',
    subtitle:
        'Save favorites, track loans, and pick up right where you left off.',
  ),
];

class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    required this.busy,
    required this.onCreateAccount,
    required this.onSignIn,
  });

  final bool busy;
  final VoidCallback onCreateAccount;
  final VoidCallback onSignIn;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _slides.length) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final slide = _slides[_page];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final artHeight = (constraints.maxWidth * 0.78).clamp(220.0, 310.0);
            return SizedBox(
              height: artHeight,
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) => Container(
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: controlLine.withValues(alpha: 0.16),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(23),
                    child: Image.asset(
                      _slides[index].asset,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _slides.length; i++)
              Semantics(
                button: true,
                selected: i == _page,
                label: 'Slide ${i + 1} of ${_slides.length}',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _goTo(i),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: AnimatedContainer(
                        duration: reducedMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        width: i == _page ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? forest
                              : controlLine.withValues(alpha: 0.32),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity < -200) {
              _goTo(_page + 1);
            } else if (velocity > 200) {
              _goTo(_page - 1);
            }
          },
          child: AnimatedSwitcher(
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: Column(
              key: ValueKey(_page),
              mainAxisSize: MainAxisSize.min,
              children: [
                PageHeading(slide.title, centered: true),
                const SizedBox(height: 8),
                Text(
                  slide.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: widget.busy ? null : widget.onCreateAccount,
          child: const Text('Create an account'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: widget.busy ? null : widget.onSignIn,
          child: const Text('Sign in'),
        ),
      ],
    );
  }
}
