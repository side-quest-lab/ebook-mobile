import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class PdfReaderScreen extends StatelessWidget {
  const PdfReaderScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'PDF reader', subtitle: 'book: $bookId');
}
