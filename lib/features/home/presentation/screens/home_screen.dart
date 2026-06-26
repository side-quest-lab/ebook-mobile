import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/domain/entities/banner.dart' as banner_entity;
import 'package:e_book_library/features/books/domain/entities/book_list_item.dart';
import 'package:e_book_library/features/books/domain/entities/category.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/banner_carousel.dart';
import 'package:e_book_library/shared/presentation/widgets/book_carousel.dart';
import 'package:e_book_library/shared/presentation/widgets/category_chip.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync = ref.watch(bannersProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final featuredAsync = ref.watch(featuredPagedBooksProvider);
    final trendingAsync = ref.watch(trendingPagedBooksProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification.metrics.pixels >
              notification.metrics.maxScrollExtent - 400) {
            _maybeLoadMore(ref, featuredAsync, trendingAsync);
          }
          return false;
        },
        child: CustomScrollView(
          slivers: <Widget>[
            SliverAppBar(
              pinned: true,
              floating: true,
              elevation: 0,
              backgroundColor: AppColors.canvas,
              title: const Text('Explore', style: AppTypography.displaySm),
              actions: <Widget>[
                const _NotificationsBell(),
                IconButton(
                  icon: const Icon(Icons.search, color: AppColors.ink),
                  onPressed: () => context.push(AppRoutes.search),
                ),
              ],
            ),
            ..._buildBannerSlivers(bannersAsync, context),
            ..._buildCategorySlivers(categoriesAsync, context)
                .animate(delay: 100.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
            ..._buildFeaturedSlivers(featuredAsync, context)
                .animate(delay: 200.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
            ..._buildTrendingSlivers(trendingAsync, context)
                .animate(delay: 300.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.xl),
            ),
          ],
        ),
      ),
    );
  }

  void _maybeLoadMore(
    WidgetRef ref,
    AsyncValue<Paged<BookListItem>> featured,
    AsyncValue<Paged<BookListItem>> trending,
  ) {
    final FeaturedBooksNotifier featuredN = ref.read(
      featuredPagedBooksProvider.notifier,
    );
    final TrendingBooksNotifier trendingN = ref.read(
      trendingPagedBooksProvider.notifier,
    );
    if (featured.value?.hasMore ?? false) {
      unawaited(featuredN.loadMore());
    }
    if (trending.value?.hasMore ?? false) {
      unawaited(trendingN.loadMore());
    }
  }

  List<Widget> _buildBannerSlivers(
    AsyncValue<List<banner_entity.Banner>> bannersAsync,
    BuildContext context,
  ) {
    return bannersAsync.when(
      data: (banners) {
        if (banners.isEmpty) {
          return <Widget>[const SliverToBoxAdapter(child: SizedBox.shrink())];
        }
        return <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: BannerCarousel(
                banners: banners,
                onBannerTap: (banner) {
                  if (banner.bookId != null) {
                    context.push(AppRoutes.bookDetail(banner.bookId!));
                  }
                },
              ),
            ),
          ),
        ];
      },
      loading: () => <Widget>[
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: SizedBox(
              height: 180,
              child: ShimmerLoading(
                width: double.infinity,
                height: 180,
              ),
            ),
          ),
        ),
      ],
      error: (_, _) => <Widget>[const SliverToBoxAdapter(child: SizedBox.shrink())],
    );
  }

  List<Widget> _buildCategorySlivers(
    AsyncValue<List<Category>> categoriesAsync,
    BuildContext context,
  ) {
    return <Widget>[
      const SliverToBoxAdapter(child: SectionHeader(title: 'Categories')),
      categoriesAsync.when(
        data: (categories) => SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: categories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: CategoryChip(
                      label: category.name,
                      onTap: () => context.push(AppRoutes.category(category.id)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        loading: () => SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: List<Widget>.generate(
                  6,
                  (_) => const Padding(
                    padding: EdgeInsets.only(right: AppSpacing.sm),
                    child: ShimmerLoading(width: 80, height: 36),
                  ),
                ),
              ),
            ),
          ),
        ),
        error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
      ),
    ];
  }

  List<Widget> _buildFeaturedSlivers(
    AsyncValue<Paged<BookListItem>> featuredAsync,
    BuildContext context,
  ) {
    return featuredAsync.when(
      data: (Paged<BookListItem> paged) => <Widget>[
        SliverToBoxAdapter(
          child: BookCarousel(
            title: 'Featured Books',
            books: paged.items,
            onBookTap: (BookListItem book) =>
                context.push(AppRoutes.bookDetail(book.id)),
            onSeeAll: () => context.push(AppRoutes.seeAll('featured')),
          ),
        ),
      ],
      loading: () => <Widget>[
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionHeader(title: 'Featured Books'),
              SizedBox(
                height: 280,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  children: List<Widget>.generate(
                    4,
                    (_) => const Padding(
                      padding: EdgeInsets.only(right: AppSpacing.md),
                      child: ShimmerLoading(width: 140, height: 200),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      error: (_, _) => <Widget>[const SliverToBoxAdapter(child: SizedBox.shrink())],
    );
  }

  List<Widget> _buildTrendingSlivers(
    AsyncValue<Paged<BookListItem>> trendingAsync,
    BuildContext context,
  ) {
    return trendingAsync.when(
      data: (Paged<BookListItem> paged) => <Widget>[
        SliverToBoxAdapter(
          child: BookCarousel(
            title: 'Trending',
            books: paged.items,
            onBookTap: (BookListItem book) =>
                context.push(AppRoutes.bookDetail(book.id)),
            onSeeAll: () => context.push(AppRoutes.seeAll('trending')),
          ),
        ),
      ],
      loading: () => <Widget>[
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionHeader(title: 'Trending'),
              SizedBox(
                height: 280,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  children: List<Widget>.generate(
                    4,
                    (_) => const Padding(
                      padding: EdgeInsets.only(right: AppSpacing.md),
                      child: ShimmerLoading(width: 140, height: 200),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      error: (_, _) => <Widget>[const SliverToBoxAdapter(child: SizedBox.shrink())],
    );
  }
}

class _NotificationsBell extends ConsumerWidget {
  const _NotificationsBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<int> countAsync = ref.watch(unreadCountProvider);
    final int count = countAsync.value ?? 0;
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: AppColors.ink),
          onPressed: () => context.push(AppRoutes.notifications),
        ),
        if (count > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
