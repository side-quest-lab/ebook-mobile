import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow.dart';
import 'package:e_book_library/features/borrow/presentation/providers/borrow_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';

class BorrowDetailScreen extends ConsumerWidget {
  const BorrowDetailScreen({super.key, required this.borrowId});

  final String borrowId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Borrow>> active = ref.watch(activeBorrowsProvider);
    final AsyncValue<List<Borrow>> history =
        ref.watch(borrowHistoryProvider(null));

    final AsyncValue<Borrow> combined = active.when(
      data: (List<Borrow> items) {
        final Borrow? match = _findById(items, borrowId);
        if (match != null) return AsyncData<Borrow>(match);
        return history.whenData((List<Borrow> items) {
          final Borrow? m = _findById(items, borrowId);
          if (m == null) {
            throw StateError('Borrow not found');
          }
          return m;
        });
      },
      loading: () => const AsyncLoading<Borrow>(),
      error: (Object e, StackTrace s) => AsyncError<Borrow>(e, s),
    );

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
        title: const Text('Borrow Details', style: AppTypography.titleMd),
      ),
      body: combined.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object error, StackTrace _) => ErrorStateView(
          title: 'Borrow not found',
          message: error.toString(),
          onRetry: () {
            ref.invalidate(activeBorrowsProvider);
            ref.invalidate(borrowHistoryProvider(null));
          },
        ),
        data: (Borrow borrow) => _BorrowDetailBody(borrow: borrow),
      ),
    );
  }

  static Borrow? _findById(List<Borrow> items, String id) {
    for (final Borrow b in items) {
      if (b.id == id) return b;
    }
    return null;
  }
}

class _BorrowDetailBody extends ConsumerStatefulWidget {
  const _BorrowDetailBody({required this.borrow});

  final Borrow borrow;

  @override
  ConsumerState<_BorrowDetailBody> createState() => _BorrowDetailBodyState();
}

class _BorrowDetailBodyState extends ConsumerState<_BorrowDetailBody> {
  bool _returning = false;
  bool _renewing = false;

  Future<void> _return() async {
    if (_returning) return;
    setState(() => _returning = true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(returnBorrowProvider)(widget.borrow.id);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Book returned')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Return failed: $e')),
      );
      setState(() => _returning = false);
    }
  }

  Future<void> _renew() async {
    if (_renewing) return;
    setState(() => _renewing = true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(renewBorrowProvider)(widget.borrow.id);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Renewal successful')),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Renewal failed: $e')),
      );
      setState(() => _renewing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Borrow b = widget.borrow;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: Container(
              width: 160,
              height: 220,
              color: AppColors.surfaceSoft,
              child: b.coverUrl != null
                  ? Image.network(
                      b.coverUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return const Icon(
                          Icons.menu_book_outlined,
                          color: AppColors.muted,
                          size: 48,
                        );
                      },
                    )
                  : const Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.muted,
                      size: 48,
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            b.bookTitle,
            style: AppTypography.displaySm,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            b.bookAuthor,
            style: AppTypography.bodyMd.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          BadgePill(label: b.status.toUpperCase()),
          const SizedBox(height: AppSpacing.md),
          _InfoCard(rows: <_InfoRow>[
            _InfoRow(label: 'Format', value: b.formatType),
            _InfoRow(label: 'Borrowed', value: _formatDate(b.borrowedAt)),
            _InfoRow(label: 'Due Date', value: _formatDate(b.dueDate)),
            if (!b.isReturned && b.returnedAt != null)
              _InfoRow(
                label: 'Returned',
                value: _formatDate(b.returnedAt!),
              ),
            _InfoRow(
              label: 'Renewals',
              value: '${b.renewalCount}/${b.maxRenewals}',
            ),
            if (b.copyId != null) _InfoRow(label: 'Copy Code', value: b.copyId!),
          ]),
          const SizedBox(height: AppSpacing.md),
          if (!b.isReturned && b.canRenew) ...<Widget>[
            AppButton(
              label: 'Renew',
              variant: AppButtonVariant.secondary,
              expand: true,
              icon: Icons.refresh,
              onPressed: (_renewing || _returning) ? null : _renew,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (!b.isReturned)
            AppButton(
              label: 'Return',
              variant: AppButtonVariant.primary,
              expand: true,
              icon: Icons.assignment_return,
              onPressed: (_returning || _renewing) ? null : _return,
            ),
        ],
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});
  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      rows[i].label,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  Text(
                    rows[i].value,
                    style: AppTypography.bodySm,
                  ),
                ],
              ),
            ),
            if (i < rows.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.hairlineSoft,
              ),
          ],
        ],
      ),
    );
  }
}

String _formatDate(String value) {
  final DateTime? parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  final String mm = parsed.month.toString().padLeft(2, '0');
  final String dd = parsed.day.toString().padLeft(2, '0');
  return '${parsed.year}-$mm-$dd';
}
