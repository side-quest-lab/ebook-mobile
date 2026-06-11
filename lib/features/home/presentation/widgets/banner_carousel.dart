import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/common/common_widgets.dart';

class BannerCarousel extends ConsumerStatefulWidget {
  const BannerCarousel({super.key});

  @override
  ConsumerState<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends ConsumerState<BannerCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.9);
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(bannersProvider);

    return bannersAsync.when(
      data: (banners) {
        if (banners.isEmpty) {
          return _buildFallbackBanners();
        }
        return _buildBannerList(
          banners
              .map(
                (b) => _BannerData(
                  title: b.title,
                  subtitle: b.subtitle ?? '',
                  imageUrl: b.imageUrl,
                  color: const Color(0xFF00522C),
                ),
              )
              .toList(),
        );
      },
      loading: () => _buildFallbackBanners(),
      error: (_, __) => _buildFallbackBanners(),
    );
  }

  Widget _buildFallbackBanners() {
    return _buildBannerList(
      MockData.banners
          .map(
            (b) => _BannerData(
              title: b['title']!,
              subtitle: b['subtitle']!,
              imageUrl: b['image']!,
              color: Color(
                int.parse(b['color']!.replaceFirst('#', '0xFF')),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildBannerList(List<_BannerData> banners) {
    return Column(
      spacing: AppSpacing.md,
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];
              return BannerCard(
                title: banner.title,
                subtitle: banner.subtitle,
                imageUrl: banner.imageUrl,
                color: banner.color,
              );
            },
          ),
        ),
        PageIndicator(
          count: banners.length,
          currentIndex: _currentPage,
        ),
      ],
    );
  }
}

class _BannerData {
  final String title;
  final String subtitle;
  final String imageUrl;
  final Color color;

  const _BannerData({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.color,
  });
}

class BannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final Color color;

  const BannerCard({
    super.key,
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
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.auto_stories_rounded,
              size: 150,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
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
