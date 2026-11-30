import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/text_actions.dart';
import '../../categories/presentation/category_picker.dart';
import '../domain/saved_record.dart';
import 'record_organization.dart';

class RecordListTile extends StatelessWidget {
  const RecordListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.fullText,
    this.fileActions,
    required this.onTap,
    this.isFreeText = false,
    this.record,
  });

  final IconData icon;
  final String title;
  final Widget subtitle;
  final String Function()? fullText;
  final Widget? fileActions;
  final VoidCallback onTap;
  final bool isFreeText;
  final SavedRecord? record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = fullText;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              horizontalTitleGap: 10,
              textColor: colors.onSurface,
              subtitleTextStyle: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              leading: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Icon(icon, size: 19, color: colors.onPrimaryContainer),
                ),
              ),
              title: Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurface,
                ),
              ),
              subtitle: record?.categoryId == null
                  ? subtitle
                  : CategoryName(
                      id: record!.categoryId,
                      builder: (name) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          subtitle,
                          if (name != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              name,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
              trailing: record == null ? null : FavoriteButton(record: record!),
              onTap: onTap,
            ),
            ?fileActions,
            if (text != null)
              Wrap(
                alignment: WrapAlignment.end,
                children: [
                  Tooltip(
                    message: isFreeText ? 'Copiar' : 'Copiar todo',
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: isFreeText
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      icon: const Icon(Icons.content_copy_outlined, size: 18),
                      label: Text(isFreeText ? 'Copiar' : 'Copiar todo'),
                      onPressed: () => copyRecordText(context, text()),
                    ),
                  ),
                  Tooltip(
                    message: isFreeText ? 'Compartir' : 'Compartir todo',
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: isFreeText
                            ? colors.onSurfaceVariant
                            : colors.primary,
                      ),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: Text(isFreeText ? 'Compartir' : 'Compartir todo'),
                      onPressed: () => shareRecordText(context, text()),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
