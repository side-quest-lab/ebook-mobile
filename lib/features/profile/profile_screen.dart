import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/request_error.dart';
import '../auth/auth_api.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.account,
    required this.busy,
    required this.error,
    required this.onVerify,
    required this.onChangePassword,
    required this.onBrowse,
    required this.onSignOut,
  });

  final Account account;
  final bool busy;
  final String? error;
  final VoidCallback onVerify;
  final VoidCallback onChangePassword;
  final VoidCallback onBrowse;
  final VoidCallback onSignOut;

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => AlertDialog(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        scrollable: true,
        title: const Text('Sign out of E-Library?'),
        content: const Text(
          'You’ll need to sign in again to open your loans on this device.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) onSignOut();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeading('Profile'),
      const SizedBox(height: 16),
      Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: sage,
            foregroundColor: forest,
            child: Icon(Icons.person_outline_rounded),
          ),
          title: Text(account.name),
          subtitle: Text(account.email),
        ),
      ),
      const SizedBox(height: 16),
      if (error case final message?) RequestError(message),
      if (!account.verified) ...[
        OutlinedButton(
          onPressed: busy ? null : onVerify,
          child: const Text('Verify email'),
        ),
        const SizedBox(height: 8),
      ],
      OutlinedButton(
        onPressed: busy ? null : onChangePassword,
        child: const Text('Change password'),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: busy ? null : onBrowse,
        child: const Text('Browse books'),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: busy ? null : () => _confirmSignOut(context),
        child: const Text('Sign out'),
      ),
    ],
  );
}
