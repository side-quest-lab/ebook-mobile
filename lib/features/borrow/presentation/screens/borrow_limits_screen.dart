import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_limits.dart';
import 'package:e_book_library/features/borrow/presentation/providers/borrow_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/progress_bar.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';

class BorrowLimitsScreen extends ConsumerWidget {
  const BorrowLimitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<BorrowLimits> limitsAsync =
        ref.watch(borrowLimitsProvider);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: const Text('Borrow Limits', style: AppTypography.titleMd),
      ),
      body: limitsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object error, StackTrace _) => ErrorStateView(
          title: 'Could not load limits',
          message: error.toString(),
          onRetry: () => ref.invalidate(borrowLimitsProvider),
        ),
        data: (BorrowLimits limits) => _Body(limits: limits),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.limits});
  final BorrowLimits limits;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'MEMBERSHIP TIER',
                  style: AppTypography.captionUppercase.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  limits.tier,
                  style: AppTypography.displayMd.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Borrow Duration: ${limits.borrowDurationDays} days',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Max Renewals: ${limits.maxRenewals}',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Current Usage'),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.hairline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                _UsageRow(
                  icon: Icons.menu_book_outlined,
                  label: 'Physical',
                  current: limits.currentPhysicalBorrows,
                  max: limits.maxPhysicalBooks,
                ),
                const SizedBox(height: AppSpacing.md),
                _UsageRow(
                  icon: Icons.tablet_mac_outlined,
                  label: 'Digital',
                  current: limits.currentDigitalBorrows,
                  max: limits.maxDigitalBooks,
                ),
                const SizedBox(height: AppSpacing.md),
                _UsageRow(
                  icon: Icons.layers_outlined,
                  label: 'Total',
                  current: limits.currentTotalBorrows,
                  max: limits.maxTotalBorrows,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Late Fee Policy'),
          const SizedBox(height: AppSpacing.xs),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.hairline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: <Widget>[
                _InfoRow(
                  label: 'Daily Late Fee',
                  value: '\$${limits.dailyLateFee.toStringAsFixed(2)}',
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.hairlineSoft,
                ),
                _InfoRow(
                  label: 'Max Fee Per Book',
                  value: '\$${limits.maxFeePerBook.toStringAsFixed(2)}',
                ),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.hairlineSoft,
                ),
                _InfoRow(
                  label: 'Replacement Fee',
                  value: '\$${limits.replacementFee.toStringAsFixed(2)}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageRow extends StatelessWidget {
  const _UsageRow({
    required this.icon,
    required this.label,
    required this.current,
    required this.max,
  });

  final IconData icon;
  final String label;
  final int current;
  final int max;

  @override
  Widget build(BuildContext context) {
    final double progress = max == 0 ? 0 : current / max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 18, color: AppColors.muted),
            const SizedBox(width: AppSpacing.xs),
            Text(label, style: AppTypography.bodySm),
            const Spacer(),
            Text(
              '$current/$max',
              style: AppTypography.caption.copyWith(color: AppColors.muted),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ProgressBar(progress: progress, color: AppColors.primary),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySm.copyWith(color: AppColors.muted),
            ),
          ),
          Text(value, style: AppTypography.bodySm),
        ],
      ),
    );
  }
}
