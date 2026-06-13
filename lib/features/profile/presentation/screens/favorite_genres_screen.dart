import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/books/domain/entities/category.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/features/profile/domain/entities/user_profile.dart';
import 'package:e_book_library/features/profile/presentation/providers/profile_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/category_chip.dart';

class FavoriteGenresScreen extends ConsumerStatefulWidget {
  const FavoriteGenresScreen({super.key});

  @override
  ConsumerState<FavoriteGenresScreen> createState() =>
      _FavoriteGenresScreenState();
}

class _FavoriteGenresScreenState
    extends ConsumerState<FavoriteGenresScreen> {
  final Set<String> _selectedGenres = <String>{};
  bool _populated = false;

  void _populate(UserProfile profile) {
    if (_populated) return;
    _selectedGenres
      ..clear()
      ..addAll(profile.favoriteGenres);
    _populated = true;
  }

  Future<void> _onSave() async {
    try {
      await ref
          .read(updateProfileProvider.notifier)
          .save(favoriteGenres: _selectedGenres.toList());
      if (!mounted) return;
      context.pop();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<UserProfile> profileAsync =
        ref.watch(userProfileProvider);
    final AsyncValue<List<Category>> categoriesAsync =
        ref.watch(categoriesProvider);
    final AsyncValue<UserProfile> saveAsync = ref.watch(updateProfileProvider);

    profileAsync.whenData(_populate);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: const Text('Favorite Genres', style: AppTypography.titleMd),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Select your favorite genres',
              style: AppTypography.bodyMd,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: SingleChildScrollView(
                child: categoriesAsync.when(
                  data: (List<Category> categories) {
                    if (categories.isEmpty) {
                      return const Text(
                        'No categories available',
                        style: AppTypography.bodySm,
                      );
                    }
                    return Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: categories.map((Category category) {
                        final bool selected =
                            _selectedGenres.contains(category.id);
                        return CategoryChip(
                          label: category.name,
                          selected: selected,
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedGenres.remove(category.id);
                              } else {
                                _selectedGenres.add(category.id);
                              }
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  error: (Object error, StackTrace stackTrace) => const Text(
                    'Could not load categories',
                    style: AppTypography.bodySm,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: saveAsync.isLoading ? 'Saving…' : 'Save',
              variant: AppButtonVariant.primary,
              expand: true,
              onPressed: saveAsync.isLoading ? null : _onSave,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
