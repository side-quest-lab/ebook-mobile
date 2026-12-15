import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/page_heading.dart';

class MyLibraryPlaceholder extends StatelessWidget {
  const MyLibraryPlaceholder({super.key, required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeading('My Library'),
      const SizedBox(height: 12),
      const Text(
        'No active loans',
        style: TextStyle(color: muted, fontSize: 16),
      ),
      const SizedBox(height: 16),
      OutlinedButton(onPressed: onBrowse, child: const Text('Browse books')),
    ],
  );
}

class SignedOutProfile extends StatelessWidget {
  const SignedOutProfile({
    super.key,
    required this.onSignIn,
    required this.onCreateAccount,
  });

  final VoidCallback onSignIn;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeading('Profile'),
      const SizedBox(height: 12),
      const Text(
        'Sign in to manage your loans, shelves, and account.',
        style: TextStyle(color: muted, fontSize: 16),
      ),
      const SizedBox(height: 16),
      FilledButton(onPressed: onSignIn, child: const Text('Sign in')),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: onCreateAccount,
        child: const Text('Create an account'),
      ),
    ],
  );
}
