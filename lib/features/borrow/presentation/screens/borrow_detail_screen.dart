import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class BorrowDetailScreen extends StatelessWidget {
  const BorrowDetailScreen({super.key, required this.borrowId});

  final String borrowId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'Borrow', subtitle: 'id: $borrowId');
}
