import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/router/app_router.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/home/presentation/widgets/banner_carousel.dart';
import 'package:e_book_library/features/home/presentation/widgets/book_section.dart';
import 'package:e_book_library/features/home/presentation/widgets/categories_section.dart';
import 'package:e_book_library/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final featuredAsync = ref.watch(featuredBooksProvider);
    final trendingAsync = ref.watch(trendingBooksProvider);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          snap: true,
          pinned: false,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          toolbarHeight: 70,
          centerTitle: false,
          titleSpacing: AppSpacing.md,
          title: Column(
            mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(width: AppSpacing.xs),
                  const Text(
                    '\u{1F44B}',
                    style: TextStyle(fontFamily: '.SF UI Text', fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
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
              icon: LucideIcons.search,
              onPressed: () => context.push(AppRoutes.search),
            ),
            AppIconButton(
              icon: LucideIcons.bell,
              onPressed: () => context.push(AppRoutes.notifications),
              hasBadge: unreadCount > 0,
              badgeCount: unreadCount,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),

        SliverPadding(
          padding: AppSpacing.paddingHorizontalMD,
          sliver: SliverToBoxAdapter(
            child: const BannerCarousel().animate().fadeIn().slideY(
              begin: 0.1,
              end: 0,
            ),
          ),
        ),

        if (MockData.continueReading.isNotEmpty)
          SliverPadding(
            padding: AppSpacing.paddingHorizontalMD,
            sliver: SliverToBoxAdapter(
              child:
                  BookSection(
                        title: 'Continue Reading',
                        books: MockData.continueReading,
                        showProgress: true,
                        collectionId: 'continue-reading',
                      )
                      .animate(delay: const Duration(milliseconds: 100))
                      .fadeIn()
                      .slideY(begin: 0.05, end: 0),
            ),
          ),

        SliverPadding(
          padding: AppSpacing.paddingHorizontalMD,
          sliver: SliverToBoxAdapter(
            child: trendingAsync.when(
              data: (books) => BookSection(
                title: 'Trending Now',
                icon: Icons.local_fire_department_rounded,
                books: books,
                collectionId: 'trending',
              ).animate(delay: const Duration(milliseconds: 150))
                  .fadeIn()
                  .slideY(begin: 0.05, end: 0),
              loading: () => const SizedBox(
                height: 310,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
        ),

        const SliverPadding(
          padding: AppSpacing.paddingHorizontalMD,
          sliver: SliverToBoxAdapter(
            child: CategoriesSection(),
          ),
        ),

        SliverPadding(
          padding: AppSpacing.paddingHorizontalMD,
          sliver: SliverToBoxAdapter(
            child: featuredAsync.when(
              data: (books) => BookSection(
                title: 'Staff Picks',
                icon: Icons.star_rounded,
                books: books,
                collectionId: 'staff-picks',
              ).animate(delay: const Duration(milliseconds: 250))
                  .fadeIn()
                  .slideY(begin: 0.05, end: 0),
              loading: () => const SizedBox(
                height: 310,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}
