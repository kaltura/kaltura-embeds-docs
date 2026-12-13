import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class MoreMenuItem {
  const MoreMenuItem({
    required this.label,
    this.disabled = false,
    required this.onPressed,
  });

  final String label;
  final bool disabled;
  final VoidCallback onPressed;
}

// A "more" button in the top right corner of the app, with a dropdown of actions.
class MoreMenu extends StatelessWidget {
  const MoreMenu({super.key, required this.items});

  final List<MoreMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<MoreMenuItem>(
      tooltip: 'More options',
      icon: const Icon(Icons.more_vert, color: textPrimary),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 180),
      onSelected: (item) => item.onPressed(),
      itemBuilder: (context) => [
        for (final item in items)
          PopupMenuItem(
            value: item,
            enabled: !item.disabled,
            child: Text(item.label, style: const TextStyle(fontSize: 16)),
          ),
      ],
    );
  }
}
