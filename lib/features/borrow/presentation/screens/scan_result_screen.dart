import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/borrow/domain/entities/scan_result.dart';
import 'package:e_book_library/features/borrow/presentation/screens/borrow_confirm_sheet.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';

class ScanResultScreen extends ConsumerWidget {
  const ScanResultScreen({super.key, required this.result});

  final ScanResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        title: const Text('Scan Result', style: AppTypography.titleMd),
      ),
      body: SingleChildScrollView(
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
                child: result.coverUrl != null
                    ? Image.network(
                        result.coverUrl!,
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
              result.bookTitle,
              style: AppTypography.displaySm,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              result.bookAuthor,
              style: AppTypography.bodyMd.copyWith(color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            _InfoCard(rows: <_InfoRow>[
              _InfoRow(label: 'Copy Code', value: result.copyCode),
              _InfoRow(label: 'Format', value: result.format),
              _InfoRow(label: 'Status', value: result.status),
              if (result.location != null)
                _InfoRow(label: 'Location', value: result.location!),
            ]),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Borrow this copy',
              variant: AppButtonVariant.primary,
              expand: true,
              icon: Icons.add_circle_outline,
              onPressed: () => showBorrowConfirmSheet(
                context,
                bookId: result.bookId,
                formatType: result.format,
                copyId: result.copyId,
              ),
            ),
          ],
        ),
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
                  Text(rows[i].value, style: AppTypography.bodySm),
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
