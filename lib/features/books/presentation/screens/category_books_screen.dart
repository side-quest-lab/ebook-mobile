import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class CategoryBooksScreen extends StatelessWidget {
  const CategoryBooksScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'Category', subtitle: 'id: $categoryId');
}
