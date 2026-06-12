import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'Book', subtitle: 'id: $bookId');
}
