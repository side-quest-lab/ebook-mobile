import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/router/app_router.dart';
import 'package:e_book_library/main.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_providers.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/profile/presentation/widgets/profile_header.dart';
import 'package:e_book_library/features/profile/presentation/widgets/membership_card.dart';
import 'package:e_book_library/features/profile/presentation/widgets/quick_stats.dart';
import 'package:e_book_library/features/profile/presentation/widgets/profile_menu.dart';
import 'package:e_book_library/features/profile/presentation/widgets/sign_out_bottom_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final user = authState.when(
      data: (state) => state.user ?? MockData.currentUser,
      loading: () => MockData.currentUser,
      error: (err, st) => MockData.currentUser,
    );
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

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
          title: Text(
            'Profile',
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            AppIconButton(
              icon: PhosphorIcons.gear(PhosphorIconsStyle.regular),
              onPressed: () {},
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),

        SliverToBoxAdapter(
          child: ProfileHeader(
            user: user,
          ).animate().fadeIn().slideY(begin: 0.1, end: 0),
        ),

        SliverToBoxAdapter(
          child: MembershipCard(tier: user.tier)
              .animate(delay: const Duration(milliseconds: 100))
              .fadeIn()
              .slideY(begin: 0.1, end: 0),
        ),

        SliverToBoxAdapter(
          child: QuickStats(user: user)
              .animate(delay: const Duration(milliseconds: 150))
              .fadeIn()
              .slideY(begin: 0.1, end: 0),
        ),

        SliverToBoxAdapter(
          child:
              MenuSection(
                    title: 'Library',
                    items: [
                      MenuItem(
                        icon: PhosphorIcons.books(PhosphorIconsStyle.regular),
                        title: 'My Books',
                        subtitle: '47 books',
                        onTap: () {},
                      ),
                      MenuItem(
                        icon: PhosphorIcons.arrowUUpLeft(
                          PhosphorIconsStyle.regular,
                        ),
                        title: 'My Borrows',
                        subtitle: 'Active borrows & history',
                        onTap: () => context.push(AppRoutes.borrowHistory),
                      ),
                      MenuItem(
                        icon: PhosphorIcons.heart(PhosphorIconsStyle.regular),
                        title: 'Favorites',
                        subtitle: '12 books',
                        onTap: () {},
                      ),
                      MenuItem(
                        icon: PhosphorIcons.clockCounterClockwise(
                          PhosphorIconsStyle.regular,
                        ),
                        title: 'Reading History',
                        onTap: () {},
                      ),
                      MenuItem(
                        icon: PhosphorIcons.bookmarkSimple(
                          PhosphorIconsStyle.regular,
                        ),
                        title: 'Bookmarks',
                        onTap: () {},
                      ),
                    ],
                  )
                  .animate(delay: const Duration(milliseconds: 200))
                  .fadeIn()
                  .slideY(begin: 0.1, end: 0),
        ),

        SliverToBoxAdapter(
          child:
              MenuSection(
                    title: 'Preferences',
                    items: [
                      MenuItem(
                        icon: PhosphorIcons.bell(PhosphorIconsStyle.regular),
                        title: 'Notifications',
                        trailing: Switch.adaptive(
                          value: true,
                          onChanged: (_) {},
                          activeThumbColor: AppColors.primary,
                        ),
                        onTap: () {},
                      ),
                      MenuItem(
                        icon: PhosphorIcons.moon(PhosphorIconsStyle.regular),
                        title: 'Dark Mode',
                        trailing: Switch.adaptive(
                          value: isDarkMode,
                          onChanged: (value) {
                            ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(
                                  value ? ThemeMode.dark : ThemeMode.light,
                                );
                          },
                          activeThumbColor: AppColors.primary,
                        ),
                        onTap: () {
                          ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(
                                isDarkMode ? ThemeMode.light : ThemeMode.dark,
                              );
                        },
                      ),
                      MenuItem(
                        icon: PhosphorIcons.translate(
                          PhosphorIconsStyle.regular,
                        ),
                        title: 'Language',
                        subtitle: 'English',
                        onTap: () {},
                      ),
                    ],
                  )
                  .animate(delay: const Duration(milliseconds: 250))
                  .fadeIn()
                  .slideY(begin: 0.1, end: 0),
        ),

        SliverToBoxAdapter(
          child:
              MenuSection(
                    title: 'Support',
                    items: [
                      MenuItem(
                        icon: PhosphorIcons.question(
                          PhosphorIconsStyle.regular,
                        ),
                        title: 'Help Center',
                        onTap: () {},
                      ),
                      MenuItem(
                        icon: PhosphorIcons.chatCircle(
                          PhosphorIconsStyle.regular,
                        ),
                        title: 'Contact Us',
                        onTap: () {},
                      ),
                      MenuItem(
                        icon: PhosphorIcons.star(PhosphorIconsStyle.regular),
                        title: 'Rate App',
                        onTap: () {},
                      ),
                      MenuItem(
                        icon: PhosphorIcons.info(PhosphorIconsStyle.regular),
                        title: 'About',
                        subtitle: 'Version 1.0.0',
                        onTap: () {},
                      ),
                    ],
                  )
                  .animate(delay: const Duration(milliseconds: 300))
                  .fadeIn()
                  .slideY(begin: 0.1, end: 0),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AppButton(
              text: 'Sign Out',
              variant: AppButtonVariant.outlined,
              onPressed: () => _showSignOutDialog(context),
              isFullWidth: true,
            ),
          ).animate(delay: const Duration(milliseconds: 350)).fadeIn(),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => const SignOutBottomSheet(),
    );
  }
}
