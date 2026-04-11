import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/library/presentation/screens/library_screen.dart';
import 'package:e_book_library/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:e_book_library/features/scanner/presentation/screens/scanner_screen.dart';
import 'package:e_book_library/features/stats/presentation/screens/stats_screen.dart';
import 'package:e_book_library/features/profile/presentation/screens/profile_screen.dart';

/// Main shell with bottom navigation
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const LibraryScreen(),
    const ScannerScreen(),
    const StatsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransparentStatusBarScaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _buildBottomNav(theme),
    );
  }

  Widget _buildBottomNav(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _NavItem(
                  icon: PhosphorIcons.house(PhosphorIconsStyle.regular),
                  activeIcon: PhosphorIcons.house(PhosphorIconsStyle.fill),
                  label: 'Home',
                  isSelected: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: PhosphorIcons.books(PhosphorIconsStyle.regular),
                  activeIcon: PhosphorIcons.books(PhosphorIconsStyle.fill),
                  label: 'Library',
                  isSelected: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
              ),
              SizedBox(
                width: 60,
                height: 60,
                child: _ScanButton(
                  isSelected: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: PhosphorIcons.chartLine(PhosphorIconsStyle.regular),
                  activeIcon: PhosphorIcons.chartLine(PhosphorIconsStyle.fill),
                  label: 'Stats',
                  isSelected: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: PhosphorIcons.user(PhosphorIconsStyle.regular),
                  activeIcon: PhosphorIcons.user(PhosphorIconsStyle.fill),
                  label: 'Profile',
                  isSelected: _currentIndex == 4,
                  onTap: () => setState(() => _currentIndex = 4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: AppAnimations.durationFast,
              child: Icon(
                isSelected ? activeIcon : icon,
                key: ValueKey(isSelected),
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: AppAnimations.durationFast,
              style: AppTypography.caption.copyWith(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _ScanButton({required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child:
          Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    PhosphorIcons.qrCode(PhosphorIconsStyle.bold),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              )
              .animate(target: isSelected ? 1 : 0)
              .scale(
                end: const Offset(1.05, 1.05),
                alignment: Alignment.center,
              ),
    );
  }
}

/// Home tab content
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return CustomScrollView(
      slivers: [
        // App bar
        SliverAppBar(
          floating: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          toolbarHeight: 70,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hello, Alex',
                    style: AppTypography.bodyMedium.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '👋',
                    style: TextStyle(fontFamily: '.SF UI Text', fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Find your next read',
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          actions: [
            AppIconButton(
              icon: PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.regular),
              onPressed: () => context.push('/search'),
            ),
            AppIconButton(
              icon: PhosphorIcons.bell(PhosphorIconsStyle.regular),
              onPressed: () => context.push('/notifications'),
              hasBadge: unreadCount > 0,
              badgeCount: unreadCount,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),

        // Banner carousel
        SliverToBoxAdapter(
          child: _BannerCarousel().animate().fadeIn().slideY(
            begin: 0.1,
            end: 0,
          ),
        ),

        // Continue reading
        if (MockData.continueReading.isNotEmpty)
          SliverToBoxAdapter(
            child:
                _BookSection(
                      title: 'Continue Reading',
                      books: MockData.continueReading,
                      showProgress: true,
                      collectionId: 'continue-reading',
                    )
                    .animate(delay: const Duration(milliseconds: 100))
                    .fadeIn()
                    .slideY(begin: 0.05, end: 0),
          ),

        // Trending
        SliverToBoxAdapter(
          child:
              const _BookSection(
                    title: 'Trending Now',
                    emoji: '🔥',
                    books: MockData.trendingBooks,
                    collectionId: 'trending',
                  )
                  .animate(delay: const Duration(milliseconds: 150))
                  .fadeIn()
                  .slideY(begin: 0.05, end: 0),
        ),

        // Categories
        SliverToBoxAdapter(
          child: _CategoriesSection()
              .animate(delay: const Duration(milliseconds: 200))
              .fadeIn()
              .slideY(begin: 0.05, end: 0),
        ),

        // Featured
        SliverToBoxAdapter(
          child:
              const _BookSection(
                    title: 'Staff Picks',
                    emoji: '⭐',
                    books: MockData.featuredBooks,
                    collectionId: 'staff-picks',
                  )
                  .animate(delay: const Duration(milliseconds: 250))
                  .fadeIn()
                  .slideY(begin: 0.05, end: 0),
        ),

        // Bottom padding
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

class _BannerCarousel extends StatefulWidget {
  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.9);
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: MockData.banners.length,
            itemBuilder: (context, index) {
              final banner = MockData.banners[index];
              return _BannerCard(
                title: banner['title']!,
                subtitle: banner['subtitle']!,
                imageUrl: banner['image']!,
                color: Color(
                  int.parse(banner['color']!.replaceFirst('#', '0xFF')),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PageIndicator(
          count: MockData.banners.length,
          currentIndex: _currentPage,
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final Color color;

  const _BannerCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.8)],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.auto_stories_rounded,
              size: 150,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AppTypography.titleLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    'Explore',
                    style: AppTypography.labelMedium.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookSection extends StatelessWidget {
  final String title;
  final String? emoji;
  final List<Book> books;
  final bool showProgress;
  final String collectionId;

  const _BookSection({
    required this.title,
    this.emoji,
    required this.books,
    this.showProgress = false,
    required this.collectionId,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SectionHeader(
              title: title,
              emoji: emoji,
              actionLabel: 'See All',
              actionIcon: Icons.arrow_forward_ios_rounded,
              onAction: () {
                final displayTitle = emoji != null ? '$title $emoji' : title;
                context.push(
                  '/see-all/$collectionId?title=${Uri.encodeComponent(displayTitle)}',
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            // BookCard at 140px wide: cover AspectRatio(0.67) ≈ 209px
            // + title 2 lines ≈ 34px + author ≈ 17px + rating ≈ 16px
            // + spacing ≈ 294px total. 310 gives safe clearance.
            height: 310,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: books.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) => BookCard(
                book: books[index],
                showProgress: showProgress,
                index: index,
                onTap: () => context.push('/books/${books[index].id}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final categories = MockData.categories.take(8).toList();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SectionHeader(
              title: 'Categories',
              actionLabel: 'Browse All',
              onAction: () => context.push(
                '/see-all/categories?title=${Uri.encodeComponent('All Categories')}',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final cat = categories[index];
                return _CategoryChip(
                  icon: cat.icon,
                  name: cat.name,
                  onTap: () => context.push(
                    '/see-all/category-${cat.id}?title=${Uri.encodeComponent(cat.name)}',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String? icon;
  final String name;
  final VoidCallback onTap;

  const _CategoryChip({this.icon, required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Text(
                icon!,
                style: const TextStyle(fontFamily: '.SF UI Text', fontSize: 16),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              name,
              style: AppTypography.labelMedium.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
