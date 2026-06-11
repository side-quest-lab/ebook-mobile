import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/common/common_widgets.dart';

class CategoriesSection extends ConsumerWidget {
  const CategoriesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return _buildFallback(context);
        return _buildCategories(context, categories.take(8).toList());
      },
      loading: () => _buildFallback(context),
      error: (_, __) => _buildFallback(context),
    );
  }

  Widget _buildFallback(BuildContext context) {
    return _buildCategories(context, MockData.categories.take(8).toList());
  }

  Widget _buildCategories(BuildContext context, List<dynamic> categories) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          SectionHeader(
            title: 'Categories',
            actionLabel: 'Browse All',
            onAction: () => context.push(
              '/see-all/categories?title=${Uri.encodeComponent('All Categories')}',
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final cat = categories[index];
                return CategoryChip(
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

class CategoryChip extends StatelessWidget {
  final String? icon;
  final String name;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    this.icon,
    required this.name,
    required this.onTap,
  });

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
