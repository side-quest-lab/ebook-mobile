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
import 'package:e_book_library/shared/presentation/widgets/app_text_field.dart';
import 'package:e_book_library/shared/presentation/widgets/category_chip.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final Set<String> _selectedGenres = <String>{};
  bool _populated = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _populate(UserProfile profile) {
    if (_populated) return;
    _firstNameController.text = profile.firstName;
    _lastNameController.text = profile.lastName;
    _bioController.text = profile.bio ?? '';
    _phoneController.text = profile.phone ?? '';
    _selectedGenres
      ..clear()
      ..addAll(profile.favoriteGenres);
    _populated = true;
  }

  Future<void> _onSave() async {
    final UpdateProfileController controller =
        ref.read(updateProfileProvider.notifier);
    try {
      await controller.save(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        bio: _bioController.text.trim(),
        phone: _phoneController.text.trim(),
        favoriteGenres: _selectedGenres.toList(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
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
        title: const Text('Edit Profile', style: AppTypography.titleMd),
      ),
      body: profileAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(error.toString(), style: AppTypography.bodySm),
          ),
        ),
        data: (UserProfile profile) {
          if (!_populated) _populate(profile);
          final bool saving = saveAsync.isLoading;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextField(
                  controller: _firstNameController,
                  hint: 'First name',
                  label: 'First name',
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _lastNameController,
                  hint: 'Last name',
                  label: 'Last name',
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _bioController,
                  hint: 'Tell us about yourself',
                  label: 'Bio',
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _phoneController,
                  hint: '+1 555 123 4567',
                  label: 'Phone',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text('Favorite Genres', style: AppTypography.titleMd),
                const SizedBox(height: AppSpacing.sm),
                categoriesAsync.when(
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
                  loading: () => const SizedBox(
                    height: 40,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  error: (Object error, StackTrace stackTrace) => const Text(
                    'Could not load categories',
                    style: AppTypography.bodySm,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: saving ? 'Saving…' : 'Save',
                  variant: AppButtonVariant.primary,
                  expand: true,
                  onPressed: saving ? null : _onSave,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          );
        },
      ),
    );
  }
}
