import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/core/network/api_error.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/borrow/presentation/providers/borrow_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';

void showBorrowConfirmSheet(
  BuildContext context, {
  required String bookId,
  required String formatType,
  String? copyId,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.canvas,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext context) => _BorrowConfirmSheet(
      bookId: bookId,
      formatType: formatType,
      copyId: copyId,
    ),
  );
}

class _BorrowConfirmSheet extends ConsumerStatefulWidget {
  const _BorrowConfirmSheet({
    required this.bookId,
    required this.formatType,
    this.copyId,
  });

  final String bookId;
  final String formatType;
  final String? copyId;

  @override
  ConsumerState<_BorrowConfirmSheet> createState() =>
      _BorrowConfirmSheetState();
}

class _BorrowConfirmSheetState extends ConsumerState<_BorrowConfirmSheet> {
  bool _submitting = false;

  Future<void> _confirm() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      await ref.read(createBorrowProvider)(
        bookId: widget.bookId,
        formatType: widget.formatType,
        copyId: widget.copyId,
      );
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Book borrowed successfully')),
      );
    } on ApiFailure catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      if (e.fieldErrors['formatType'] == 'no digital copies available') {
        navigator.pop();
        await showDialog<void>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('No digital copies available'),
              content: const Text(
                'This book can only be borrowed as a physical copy. '
                'Please scan a copy at the library to borrow it.',
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
        return;
      }
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to borrow: $e')),
      );
    } on Object catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to borrow: $e')),
      );
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.hairline,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Borrow Book', style: AppTypography.titleMd),
            const SizedBox(height: AppSpacing.md),
            Text(
              'You are about to borrow this book in ${widget.formatType} format.',
              style: AppTypography.bodyMd,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Confirm Borrow',
              variant: AppButtonVariant.primary,
              expand: true,
              onPressed: _submitting ? null : _confirm,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.ghost,
              expand: true,
              onPressed: _submitting
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
