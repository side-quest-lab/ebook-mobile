import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class SeeAllScreen extends StatelessWidget {
  const SeeAllScreen({super.key, required this.section});

  final String section;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'See all', subtitle: 'section: $section');
}
