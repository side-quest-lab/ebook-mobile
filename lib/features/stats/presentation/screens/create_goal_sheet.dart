import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/presentation/providers/stats_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/app_text_field.dart';
import 'package:e_book_library/shared/presentation/widgets/category_chip.dart';

void showCreateGoalSheet(BuildContext context, {ReadingGoal? existing}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.canvas,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext context) => _CreateGoalSheet(existing: existing),
  );
}

class _CreateGoalSheet extends ConsumerStatefulWidget {
  const _CreateGoalSheet({this.existing});

  final ReadingGoal? existing;

  @override
  ConsumerState<_CreateGoalSheet> createState() => _CreateGoalSheetState();
}

class _CreateGoalSheetState extends ConsumerState<_CreateGoalSheet> {
  static const List<_GoalType> _types = <_GoalType>[
    _GoalType('PAGES', 'Pages'),
    _GoalType('MINUTES', 'Minutes'),
    _GoalType('BOOKS', 'Books'),
  ];

  late String _selectedType;
  late final TextEditingController _targetController;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _submitting = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ReadingGoal? existing = widget.existing;
    _selectedType = existing?.type ?? 'PAGES';
    _targetController = TextEditingController(
      text: existing == null ? '' : existing.targetValue.toString(),
    );
    _startDate = _parseDate(existing?.periodStart);
    _endDate = _parseDate(existing?.periodEnd);
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  static DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  String _formatDate(DateTime date) {
    final String y = date.year.toString();
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickStart() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickEnd() async {
    final DateTime now = DateTime.now();
    final DateTime initial = _endDate ??
        (_startDate ?? now).add(const Duration(days: 30));
    final DateTime first = _startDate ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  bool get _canSubmit {
    if (_submitting) return false;
    final int? target = int.tryParse(_targetController.text.trim());
    if (target == null || target <= 0) return false;
    if (_startDate == null || _endDate == null) return false;
    return true;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _submitting = true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      final int target = int.parse(_targetController.text.trim());
      final String periodStart = _formatDate(_startDate!);
      final String periodEnd = _formatDate(_endDate!);
      if (_isEdit) {
        await ref.read(patchGoalProvider)(
          widget.existing!.id,
          type: _selectedType,
          targetValue: target,
          periodStart: periodStart,
          periodEnd: periodEnd,
        );
      } else {
        await ref.read(createOrUpdateGoalProvider)(
          type: _selectedType,
          targetValue: target,
          periodStart: periodStart,
          periodEnd: periodEnd,
        );
      }
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Goal updated' : 'Goal created'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on Object catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEdit ? 'Failed to update goal: $e' : 'Failed to create goal: $e',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets viewInsets = MediaQuery.of(context).viewInsets;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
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
              Text(
                _isEdit ? 'Edit Reading Goal' : 'Create Reading Goal',
                style: AppTypography.titleMd,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                children: <Widget>[
                  for (final _GoalType type in _types)
                    CategoryChip(
                      label: type.label,
                      selected: _selectedType == type.value,
                      onTap: () => setState(() => _selectedType = type.value),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _targetController,
                hint: 'Target value',
                keyboardType: TextInputType.number,
                onSubmitted: (_) {},
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _DateField(
                      label: 'Start',
                      value: _startDate,
                      onTap: _pickStart,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _DateField(
                      label: 'End',
                      value: _endDate,
                      onTap: _pickEnd,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.ghost,
                      expand: true,
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: _isEdit ? 'Save' : 'Create',
                      variant: AppButtonVariant.primary,
                      expand: true,
                      onPressed: _canSubmit ? _submit : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  String _format(DateTime date) {
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.hairline),
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    value == null ? 'Select date' : _format(value!),
                    style: AppTypography.bodyMd,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.muted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalType {
  const _GoalType(this.value, this.label);
  final String value;
  final String label;
}
