import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.centered = false});

  final String title;
  final bool centered;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: headingStyle,
      textAlign: centered ? TextAlign.center : null,
    ),
  );
}
