import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderScreen(
    title: 'Profile',
    subtitle: 'Stats, library entry points, settings.',
  );
}
