import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class RequestError extends StatelessWidget {
  const RequestError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: errorSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(message, style: const TextStyle(color: errorInk)),
      ),
    );
  }
}
