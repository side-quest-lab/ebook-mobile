import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/profile/presentation/providers/profile_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';

class NotificationPreferencesScreen extends ConsumerWidget {
  const NotificationPreferencesScreen({super.key});

  static const List<String> _knownTypes = <String>[
    'borrow',
    'due_date',
    'new_book',
    'goal',
    'announcement',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<dynamic> prefsAsync = ref.watch(
      notificationPreferencesProvider,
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
        title: const Text(
          'Notifications',
          style: AppTypography.titleMd,
        ),
      ),
      body: prefsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (Object error, StackTrace _) => ErrorStateView(
          title: 'Could not load preferences',
          message: error.toString(),
          onRetry: () => ref.invalidate(notificationPreferencesProvider),
        ),
        data: (dynamic data) {
          final Map<String, bool> prefs =
              (data.preferences as Map<String, bool>);
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: _knownTypes.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) {
              final String type = _knownTypes[index];
              return _PreferenceTile(
                type: type,
                enabled: prefs[type] ?? false,
                onChanged: (bool value) async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await ref
                        .read(notificationPreferencesProvider.notifier)
                        .setEnabled(type, value);
                  } on Object catch (e) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Failed to update preference: $e'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({
    required this.type,
    required this.enabled,
    required this.onChanged,
  });

  final String type;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  String get _label => switch (type) {
        'borrow' => 'Borrow updates',
        'due_date' => 'Due date reminders',
        'new_book' => 'New book releases',
        'goal' => 'Reading goal updates',
        'announcement' => 'App announcements',
        _ => type,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(_label, style: AppTypography.bodyMd)),
          Switch(
            key: ValueKey<String>('pref-switch-$type'),
            value: enabled,
            activeThumbColor: AppColors.onPrimary,
            activeTrackColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}