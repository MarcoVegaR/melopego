import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/brand_logo.dart';
import '../../../core/widgets/text_actions.dart';
import '../../categories/presentation/category_picker.dart';
import '../domain/saved_record.dart';
import 'record_organization.dart';

class RecordListTile extends StatelessWidget {
  const RecordListTile({
    super.key,
    required this.icon,
    this.logoAsset,
    required this.title,
    required this.subtitle,
    this.fullText,
    this.fileActions,
    required this.onTap,
    this.isFreeText = false,
    this.record,
  });

  final IconData icon;
  final String? logoAsset;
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
    final actionStyle = TextButton.styleFrom(
      foregroundColor: colors.onSurfaceVariant,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
    );
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.fromLTRB(12, 8, 4, 2),
            horizontalTitleGap: 12,
            minLeadingWidth: 42,
            textColor: colors.onSurface,
            subtitleTextStyle: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            leading: BrandLogo(
              assetPath: logoAsset,
              fallbackIcon: icon,
              size: 42,
              borderRadius: 13,
            ),
            title: Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: record?.categoryId == null
                  ? subtitle
                  : CategoryName(
                      id: record!.categoryId,
                      builder: (name) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          subtitle,
                          if (name != null) ...[
                            const SizedBox(height: 6),
                            CategoryTag(name: name),
                          ],
                        ],
                      ),
                    ),
            ),
            trailing: record == null ? null : FavoriteButton(record: record!),
            onTap: onTap,
          ),
          if (fileActions != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              child: fileActions!,
            ),
          if (text != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              child: Wrap(
                alignment: WrapAlignment.start,
                children: [
                  Tooltip(
                    message: isFreeText ? 'Copiar' : 'Copiar todo',
                    child: TextButton.icon(
                      style: actionStyle,
                      icon: const Icon(Icons.content_copy_outlined, size: 18),
                      label: Text(isFreeText ? 'Copiar' : 'Copiar todo'),
                      onPressed: () => copyRecordText(context, text()),
                    ),
                  ),
                  Tooltip(
                    message: isFreeText ? 'Compartir' : 'Compartir todo',
                    child: TextButton.icon(
                      style: actionStyle,
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: Text(isFreeText ? 'Compartir' : 'Compartir todo'),
                      onPressed: () => shareRecordText(context, text()),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
