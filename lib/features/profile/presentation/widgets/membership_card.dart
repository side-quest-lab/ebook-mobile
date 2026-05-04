import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class MembershipCard extends StatelessWidget {
  final MembershipTier tier;

  const MembershipCard({super.key, required this.tier});

  @override
  Widget build(BuildContext context) {
    final isPremium =
        tier == MembershipTier.premium || tier == MembershipTier.vip;
    final isVip = tier == MembershipTier.vip;
    final now = DateTime.now();
    final renewalDate = now.add(const Duration(days: 30));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      height: 180,
      decoration: BoxDecoration(
        gradient: _getCardGradient(isPremium, isVip),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: _getCardShadow(isPremium, isVip),
      ),
      child: Stack(
        children: [
          if (isPremium) _buildCardPattern(context),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getTierIcon(isPremium, isVip),
                            size: 14,
                            color:
                                isPremium ? Colors.white : AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            _getTierName(isPremium, isVip),
                            style: AppTypography.labelSmall.copyWith(
                              color: isPremium
                                  ? Colors.white
                                  : AppColors.primary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      PhosphorIcons.dotsThree(PhosphorIconsStyle.bold),
                      size: 20,
                      color: isPremium
                          ? Colors.white.withValues(alpha: 0.7)
                          : AppColors.primary.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                const Spacer(),

                Text(
                  _getCardTitle(isPremium, isVip),
                  style: AppTypography.headlineSmall.copyWith(
                    color: isPremium ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),

                Text(
                  _getBenefitsText(isPremium, isVip),
                  style: AppTypography.bodySmall.copyWith(
                    color: isPremium
                        ? Colors.white.withValues(alpha: 0.85)
                        : AppColors.primary.withValues(alpha: 0.8),
                  ),
                ),

                const Spacer(),

                Row(
                  children: [
                    _buildStat(
                      context,
                      label: 'Active Since',
                      value: 'Jan 2024',
                      isPremium: isPremium,
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: isPremium
                          ? Colors.white.withValues(alpha: 0.2)
                          : AppColors.primary.withValues(alpha: 0.2),
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                    ),
                    _buildStat(
                      context,
                      label: 'Renews',
                      value: _formatDate(renewalDate),
                      isPremium: isPremium,
                    ),
                    if (!isPremium) ...[
                      Container(
                        width: 1,
                        height: 24,
                        color: AppColors.primary.withValues(alpha: 0.2),
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                      ),
                      Expanded(
                        child: AppButton(
                          text: 'Upgrade',
                          size: AppButtonSize.small,
                          variant: AppButtonVariant.primary,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPattern(BuildContext context) {
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        child: Opacity(
          opacity: 0.05,
          child: CustomPaint(
            size: Size.infinite,
            painter: _CardPatternPainter(),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(
    BuildContext context, {
    required String label,
    required String value,
    required bool isPremium,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppTypography.titleSmall.copyWith(
              color: isPremium ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isPremium
                  ? Colors.white.withValues(alpha: 0.7)
                  : AppColors.primary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  LinearGradient _getCardGradient(bool isPremium, bool isVip) {
    if (isVip) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.primaryDark],
      );
    } else if (isPremium) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF5A67D8), Color(0xFF4C51BF)],
      );
    } else {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primaryLight.withValues(alpha: 0.15),
          AppColors.primary.withValues(alpha: 0.08),
        ],
      );
    }
  }

  List<BoxShadow> _getCardShadow(bool isPremium, bool isVip) {
    if (isVip) {
      return [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.3),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
    } else if (isPremium) {
      return [
        BoxShadow(
          color: const Color(0xFF5A67D8).withValues(alpha: 0.25),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
    } else {
      return [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
    }
  }

  IconData _getTierIcon(bool isPremium, bool isVip) {
    if (isVip) return PhosphorIcons.diamond(PhosphorIconsStyle.fill);
    if (isPremium) return PhosphorIcons.crown(PhosphorIconsStyle.fill);
    return PhosphorIcons.bookOpen(PhosphorIconsStyle.fill);
  }

  String _getTierName(bool isPremium, bool isVip) {
    if (isVip) return 'VIP';
    if (isPremium) return 'PREMIUM';
    return 'FREE';
  }

  String _getCardTitle(bool isPremium, bool isVip) {
    if (isVip) return 'VIP Member';
    if (isPremium) return 'Premium Member';
    return 'Free Member';
  }

  String _getBenefitsText(bool isPremium, bool isVip) {
    if (isVip) return 'Unlimited access • Priority support • Early access';
    if (isPremium) return 'Unlimited access to all books & features';
    return 'Limited access • Upgrade to unlock premium features';
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

class _CardPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
