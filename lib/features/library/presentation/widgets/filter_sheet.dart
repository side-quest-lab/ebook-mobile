import 'package:flutter/material.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String _sortBy = 'Recent';
  final Set<String> _formats = {};
  final Set<String> _categories = {};

  final _sortOptions = ['Recent', 'Title A-Z', 'Author A-Z', 'Progress'];
  final _formatOptions = ['Physical', 'PDF', 'Audiobook'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        bottomPadding + AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter & Sort',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _formats.clear();
                  _categories.clear();
                  _sortBy = 'Recent';
                }),
                child: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Sort by',
            style: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _sortOptions.map((option) {
              final isSelected = _sortBy == option;
              return AppChip(
                label: option,
                isSelected: isSelected,
                onTap: () => setState(() => _sortBy = option),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Format',
            style: AppTypography.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: _formatOptions.map((option) {
              final isSelected = _formats.contains(option);
              return AppChip(
                label: option,
                isSelected: isSelected,
                onTap: () => setState(() {
                  if (isSelected) {
                    _formats.remove(option);
                  } else {
                    _formats.add(option);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            text: 'Apply Filters',
            onPressed: () => Navigator.pop(context),
            isFullWidth: true,
          ),
        ],
      ),
    );
  }
}
