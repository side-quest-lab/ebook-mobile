import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class AudioPlayerScreen extends StatelessWidget {
  const AudioPlayerScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'Audio player', subtitle: 'book: $bookId');
}
