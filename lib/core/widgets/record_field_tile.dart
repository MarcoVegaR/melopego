import 'package:material_ui/material_ui.dart';

import 'text_actions.dart';

class RecordFieldTile extends StatelessWidget {
  const RecordFieldTile({
    super.key,
    required this.label,
    required this.value,
    this.display,
  });

  final String label;
  final String value;
  final String? display;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    subtitle: Text(display ?? value),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Copiar ${label.toLowerCase()}',
          icon: const Icon(Icons.content_copy_outlined),
          onPressed: () => copyRecordText(context, value),
        ),
        IconButton(
          tooltip: 'Compartir ${label.toLowerCase()}',
          icon: const Icon(Icons.share_outlined),
          color: Theme.of(context).colorScheme.primary,
          onPressed: () => shareRecordText(context, value),
        ),
      ],
    ),
  );
}
