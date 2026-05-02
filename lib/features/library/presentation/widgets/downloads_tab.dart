import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class DownloadsTab extends StatelessWidget {
  const DownloadsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: PhosphorIcons.downloadSimple(PhosphorIconsStyle.light),
      title: 'No downloads yet',
      description: 'Download books for offline reading',
      actionLabel: 'Browse Books',
      onAction: () {},
    );
  }
}
