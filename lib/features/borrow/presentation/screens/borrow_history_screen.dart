import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow.dart';
import 'package:e_book_library/features/borrow/presentation/providers/borrow_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class BorrowHistoryScreen extends ConsumerStatefulWidget {
  const BorrowHistoryScreen({super.key});

  @override
  ConsumerState<BorrowHistoryScreen> createState() =>
      _BorrowHistoryScreenState();
}

class _BorrowHistoryScreenState extends ConsumerState<BorrowHistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Borrow History', style: AppTypography.titleMd),
      ),
      body: Column(
        children: <Widget>[
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.hairline, width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.ink,
              unselectedLabelColor: AppColors.muted,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2,
              labelStyle: AppTypography.navLink,
              unselectedLabelStyle: AppTypography.navLink,
              tabs: const <Widget>[
                Tab(text: 'Active'),
                Tab(text: 'History'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const <Widget>[
                _ActiveBorrowsView(),
                _HistoryBorrowsView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveBorrowsView extends ConsumerWidget {
  const _ActiveBorrowsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Paged<Borrow>> active = ref.watch(activeBorrowsProvider);
    return active.when(
      loading: () => _BorrowsLoading(),
      error: (Object error, StackTrace _) => ErrorStateView(
        title: 'Could not load borrows',
        message: error.toString(),
        onRetry: () => ref.invalidate(activeBorrowsProvider),
      ),
      data: (Paged<Borrow> paged) {
        if (paged.items.isEmpty) {
          return const EmptyState(
            icon: Icons.book_outlined,
            title: 'No active borrows',
            message: 'Books you borrow will appear here',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(activeBorrowsProvider),
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: paged.items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              return _ActiveBorrowCard(borrow: paged.items[index]);
            },
          ),
        );
      },
    );
  }
}

class _HistoryBorrowsView extends ConsumerWidget {
  const _HistoryBorrowsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Paged<Borrow>> history =
        ref.watch(borrowHistoryProvider(null));
    return history.when(
      loading: () => _BorrowsLoading(),
      error: (Object error, StackTrace _) => ErrorStateView(
        title: 'Could not load history',
        message: error.toString(),
        onRetry: () => ref.invalidate(borrowHistoryProvider(null)),
      ),
      data: (Paged<Borrow> paged) {
        if (paged.items.isEmpty) {
          return const EmptyState(
            icon: Icons.history,
            title: 'No history yet',
            message: 'Your past borrows will appear here',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(borrowHistoryProvider(null)),
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: paged.items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              return _HistoryBorrowCard(borrow: paged.items[index]);
            },
          ),
        );
      },
    );
  }
}

class _BorrowsLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 4,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: AppSpacing.md),
      itemBuilder: (BuildContext context, int index) {
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: <Widget>[
              ShimmerLoading(width: 60, height: 80),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ShimmerLoading(width: 180, height: 14),
                    SizedBox(height: AppSpacing.xs),
                    ShimmerLoading(width: 120, height: 12),
                    SizedBox(height: AppSpacing.xs),
                    ShimmerLoading(width: 100, height: 12),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActiveBorrowCard extends ConsumerStatefulWidget {
  const _ActiveBorrowCard({required this.borrow});

  final Borrow borrow;

  @override
  ConsumerState<_ActiveBorrowCard> createState() => _ActiveBorrowCardState();
}

class _ActiveBorrowCardState extends ConsumerState<_ActiveBorrowCard> {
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
    final bool nearDue = _isNearDue(b.dueDate);
    return InkWell(
      onTap: () => context.push(AppRoutes.borrowDetail(b.id)),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _CoverThumb(coverUrl: b.coverUrl),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        b.bookTitle,
                        style: AppTypography.titleSm,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        b.bookAuthor,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Due ${_formatDate(b.dueDate)}',
                        style: AppTypography.caption.copyWith(
                          color: nearDue ? AppColors.warning : AppColors.muted,
                        ),
                      ),
                      if (b.maxRenewals > 0) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          'Renews: ${b.renewalCount}/${b.maxRenewals}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: 'Return',
                    variant: AppButtonVariant.primary,
                    expand: true,
                    icon: Icons.assignment_return,
                    onPressed: (_returning || _renewing) ? null : _return,
                  ),
                ),
                if (b.canRenew) ...<Widget>[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: 'Renew',
                      variant: AppButtonVariant.secondary,
                      expand: true,
                      icon: Icons.refresh,
                      onPressed: (_renewing || _returning) ? null : _renew,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryBorrowCard extends StatelessWidget {
  const _HistoryBorrowCard({required this.borrow});

  final Borrow borrow;

  @override
  Widget build(BuildContext context) {
    final Borrow b = borrow;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CoverThumb(coverUrl: b.coverUrl),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  b.bookTitle,
                  style: AppTypography.titleSm,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  b.bookAuthor,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  b.status,
                  style: AppTypography.caption.copyWith(
                    color: b.isReturned ? AppColors.muted : AppColors.warning,
                  ),
                ),
                Text(
                  'Borrowed ${_formatDate(b.borrowedAt)}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.muted,
                  ),
                ),
                if (b.returnedAt != null)
                  Text(
                    'Returned ${_formatDate(b.returnedAt!)}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.muted,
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

class _CoverThumb extends StatelessWidget {
  const _CoverThumb({required this.coverUrl});

  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: Container(
        width: 60,
        height: 80,
        color: AppColors.surfaceSoft,
        child: coverUrl != null
            ? Image.network(
                coverUrl!,
                fit: BoxFit.cover,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) {
                  return const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.muted,
                    size: 24,
                  );
                },
              )
            : const Icon(
                Icons.menu_book_outlined,
                color: AppColors.muted,
                size: 24,
              ),
      ),
    );
  }
}

bool _isNearDue(String dueDate) {
  final DateTime? parsed = DateTime.tryParse(dueDate);
  if (parsed == null) return false;
  final Duration diff = parsed.difference(DateTime.now());
  return diff.inDays <= 3;
}

String _formatDate(String value) {
  final DateTime? parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  final String mm = parsed.month.toString().padLeft(2, '0');
  final String dd = parsed.day.toString().padLeft(2, '0');
  return '${parsed.year}-$mm-$dd';
}
