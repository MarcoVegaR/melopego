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
    final colors = theme.colorScheme;
    final shown = display ?? value;
    final actionStyle = IconButton.styleFrom(
      backgroundColor: colors.surfaceContainerHighest,
      foregroundColor: colors.onSurfaceVariant,
      fixedSize: const Size(44, 44),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          shown,
          style: theme.textTheme.titleMedium?.copyWith(
            height: 1.35,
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
          style: actionStyle,
          icon: const Icon(Icons.content_copy_outlined, size: 20),
          onPressed: () =>
              copyRecordText(context, value, confirmation: 'Campo copiado'),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Compartir ${label.toLowerCase()}',
          style: actionStyle,
          icon: const Icon(Icons.share_outlined, size: 20),
          onPressed: () => shareRecordText(context, value),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxWidth - 100;
          final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
          if (available < 184 * textScale ||
              (shown.length > 22 && available < 224 * textScale)) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                const SizedBox(height: 8),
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
