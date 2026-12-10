import 'package:material_ui/material_ui.dart';

import '../theme.dart';

// A scrolling tab screen with a large title.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    required this.title,
    this.header,
    required this.children,
  });

  final String title;
  final Widget? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: screenBackground,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?header,
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
