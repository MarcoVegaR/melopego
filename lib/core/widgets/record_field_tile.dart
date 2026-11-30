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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = display ?? value;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          shown,
          style: theme.textTheme.titleMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Copiar ${label.toLowerCase()}',
          icon: const Icon(Icons.content_copy_outlined),
          color: theme.colorScheme.onSurfaceVariant,
          onPressed: () =>
              copyRecordText(context, value, confirmation: 'Campo copiado'),
        ),
        IconButton(
          tooltip: 'Compartir ${label.toLowerCase()}',
          icon: const Icon(Icons.share_outlined),
          color: theme.colorScheme.onSurfaceVariant,
          onPressed: () => shareRecordText(context, value),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxWidth - 104;
          final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
          if (available < 184 * textScale ||
              (shown.length > 22 && available < 224 * textScale)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: actions,
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: details),
              const SizedBox(width: 8),
              actions,
            ],
          );
        },
      ),
    );
  }
}
