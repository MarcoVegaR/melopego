import 'package:material_ui/material_ui.dart';

class RecordDetailHeader extends StatelessWidget {
  const RecordDetailHeader({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
  });

  final String title;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      margin: const EdgeInsetsDirectional.only(end: 4, bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: colors.outlineVariant, offset: const Offset(4, 4)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                if (subtitle case final value?)
                  Text(
                    value,
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
