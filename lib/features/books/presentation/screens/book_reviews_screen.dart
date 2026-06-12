import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class BookReviewsScreen extends StatelessWidget {
  const BookReviewsScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'Reviews', subtitle: 'id: $bookId');
}
