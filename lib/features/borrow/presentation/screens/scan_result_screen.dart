import 'package:flutter/material.dart';

import '../../../../shared/presentation/widgets/placeholder_screen.dart';

class ScanResultScreen extends StatelessWidget {
  const ScanResultScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: 'Scan result', subtitle: 'code: $code');
}
