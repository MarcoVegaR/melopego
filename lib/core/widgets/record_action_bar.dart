import 'package:material_ui/material_ui.dart';

class RecordActionBar extends StatelessWidget {
  const RecordActionBar({
    super.key,
    required this.onCopy,
    required this.onShare,
    this.copyLabel = 'Copiar todo',
    this.shareLabel = 'Compartir todo',
  });

  final VoidCallback onCopy;
  final VoidCallback onShare;
  final String copyLabel;
  final String shareLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: OverflowBar(
          spacing: 10,
          overflowSpacing: 8,
          alignment: MainAxisAlignment.center,
          overflowAlignment: OverflowBarAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.content_copy_outlined, size: 18),
              label: Text(copyLabel),
            ),
            OutlinedButton.icon(
              onPressed: onShare,
              icon: const Icon(Icons.share_outlined, size: 18),
              label: Text(shareLabel),
            ),
          ],
        ),
      ),
    );
  }
}
