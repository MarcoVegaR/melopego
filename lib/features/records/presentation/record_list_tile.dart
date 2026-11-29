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
    required this.fullText,
    required this.onTap,
    this.isFreeText = false,
    this.record,
  });

  final IconData icon;
  final String title;
  final Widget subtitle;
  final String Function() fullText;
  final VoidCallback onTap;
  final bool isFreeText;
  final SavedRecord? record;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
            title: Text(title, maxLines: 3, overflow: TextOverflow.ellipsis),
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
                          CategoryTag(name: name),
                        ],
                      ],
                    ),
                  ),
            trailing: record == null ? null : FavoriteButton(record: record!),
            onTap: onTap,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: isFreeText ? 'Copiar' : 'Copiar todo',
                  icon: const Icon(Icons.content_copy_outlined),
                  onPressed: () => copyRecordText(context, fullText()),
                ),
                IconButton(
                  tooltip: isFreeText ? 'Compartir' : 'Compartir todo',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => shareRecordText(context, fullText()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
