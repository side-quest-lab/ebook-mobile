import 'package:e_book_library/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class InterestSelectionScreen extends StatefulWidget {
  const InterestSelectionScreen({super.key});

  @override
  State<InterestSelectionScreen> createState() =>
      _InterestSelectionScreenState();
}

class _InterestSelectionScreenState extends State<InterestSelectionScreen>
    with SingleTickerProviderStateMixin {
  final Set<String> _selectedInterests = {};
  bool _isLoading = false;

  late final AnimationController _confettiController;

  final List<_InterestItem> _interests = [
    const _InterestItem('fiction', 'Fiction', '📚', AppColors.primary),
    const _InterestItem('mystery', 'Mystery', '🔍', Colors.purple),
    const _InterestItem('romance', 'Romance', '💕', Colors.pink),
    const _InterestItem('scifi', 'Sci-Fi', '🚀', Colors.indigo),
    const _InterestItem('fantasy', 'Fantasy', '🐉', Colors.deepPurple),
    const _InterestItem('thriller', 'Thriller', '😱', Colors.red),
    const _InterestItem('history', 'History', '🏛️', Colors.brown),
    const _InterestItem('biography', 'Biography', '👤', Colors.teal),
    const _InterestItem('selfhelp', 'Self-Help', '💪', Colors.orange),
    const _InterestItem('business', 'Business', '💼', Colors.blueGrey),
    const _InterestItem('science', 'Science', '🔬', Colors.blue),
    const _InterestItem('philosophy', 'Philosophy', '🤔', Colors.cyan),
    const _InterestItem('poetry', 'Poetry', '📝', Colors.amber),
    const _InterestItem('art', 'Art & Design', '🎨', Colors.deepOrange),
    const _InterestItem('cooking', 'Cooking', '🍳', Colors.green),
    const _InterestItem('travel', 'Travel', '✈️', Colors.lightBlue),
    const _InterestItem('health', 'Health', '🏃', Colors.lime),
    const _InterestItem('technology', 'Technology', '💻', Colors.grey),
    _InterestItem('kids', 'Kids', '🧒', Colors.yellow.shade700),
    const _InterestItem('comics', 'Comics', '💬', Colors.redAccent),
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _toggleInterest(String id) {
    setState(() {
      if (_selectedInterests.contains(id)) {
        _selectedInterests.remove(id);
      } else {
        _selectedInterests.add(id);
      }
    });
  }

  void _handleContinue() async {
    if (_selectedInterests.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least 3 interests'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    _confettiController.forward();

    // Simulate saving preferences
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() => _isLoading = false);
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TransparentStatusBarScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  // Skip button row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => context.go(AppRoutes.home),
                        child: Text(
                          'Skip',
                          style: AppTypography.labelLarge.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn().slideX(begin: 0.1, end: 0),

                  const SizedBox(height: AppSpacing.md),

                  // Animated icon
                  Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          PhosphorIcons.heartStraight(PhosphorIconsStyle.fill),
                          color: Colors.white,
                          size: 40,
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(
                        duration: 2.seconds,
                        begin: const Offset(1, 1),
                        end: const Offset(1.1, 1.1),
                      ),

                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    'What do you love to read?',
                    style: AppTypography.headlineMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    'Select at least 3 genres to personalize\nyour reading experience',
                    style: AppTypography.bodyMedium.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: AppSpacing.md),

                  // Selection counter
                  AnimatedContainer(
                    duration: AppAnimations.durationNormal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedInterests.length >= 3
                          ? AppColors.success.withValues(alpha: 0.1)
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(
                        color: _selectedInterests.length >= 3
                            ? AppColors.success
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _selectedInterests.length >= 3
                              ? PhosphorIcons.checkCircle(
                                  PhosphorIconsStyle.fill,
                                )
                              : PhosphorIcons.circle(
                                  PhosphorIconsStyle.regular,
                                ),
                          size: 18,
                          color: _selectedInterests.length >= 3
                              ? AppColors.success
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${_selectedInterests.length} selected',
                          style: AppTypography.labelMedium.copyWith(
                            color: _selectedInterests.length >= 3
                                ? AppColors.success
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                ],
              ),
            ),

            // Interest grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                ),
                itemCount: _interests.length,
                itemBuilder: (context, index) {
                  final interest = _interests[index];
                  final isSelected = _selectedInterests.contains(interest.id);

                  return _InterestChip(
                        interest: interest,
                        isSelected: isSelected,
                        onTap: () => _toggleInterest(interest.id),
                      )
                      .animate(delay: (50 * index).ms)
                      .fadeIn()
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1, 1),
                      );
                },
              ),
            ),

            // Bottom section
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Hint text
                    if (_selectedInterests.length < 3)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              PhosphorIcons.info(PhosphorIconsStyle.regular),
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                'Select ${3 - _selectedInterests.length} more to continue',
                                style: AppTypography.caption.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(),

                    AppButton(
                      text: 'Continue',
                      onPressed: _handleContinue,
                      isLoading: _isLoading,
                      isFullWidth: true,
                      size: AppButtonSize.large,
                      icon: PhosphorIcons.arrowRight(PhosphorIconsStyle.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Interest item model
class _InterestItem {
  final String id;
  final String name;
  final String emoji;
  final Color color;

  const _InterestItem(this.id, this.name, this.emoji, this.color);
}

// Interest chip widget
class _InterestChip extends StatelessWidget {
  final _InterestItem interest;
  final bool isSelected;
  final VoidCallback onTap;

  const _InterestChip({
    required this.interest,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.durationNormal,
        curve: AppAnimations.spring,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? interest.color.withValues(alpha: 0.15)
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? interest.color : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: interest.color.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Emoji
            AnimatedContainer(
              duration: AppAnimations.durationFast,
              child: Text(
                interest.emoji,
                style: TextStyle(fontSize: isSelected ? 24 : 20),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Name
            Flexible(
              child: Text(
                interest.name,
                style: AppTypography.labelMedium.copyWith(
                  color: isSelected
                      ? interest.color
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Check icon
            if (isSelected) ...[
              const SizedBox(width: AppSpacing.xs),
              SizedBox(
                    width: 18,
                    height: 18,
                    child: Icon(
                      PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      color: interest.color,
                      size: 18,
                    ),
                  )
                  .animate()
                  .scale(begin: const Offset(0, 0), end: const Offset(1, 1))
                  .fadeIn(),
            ],
          ],
        ),
      ),
    );
  }
}
