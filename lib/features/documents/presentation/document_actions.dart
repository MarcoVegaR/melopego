import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/documents_store.dart';
import '../domain/document_record.dart';

Future<void> shareDocumentFiles(
  BuildContext context,
  DocumentsStore store,
  List<DocumentFile> attachments,
) async {
  try {
    final files = <XFile>[];
    for (final attachment in attachments) {
      final file = await store.resolveFile(attachment);
      if (!await file.exists()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('El archivo no está disponible.')),
          );
        }
        return;
      }
      files.add(XFile(file.path, mimeType: attachment.mimeType));
    }
    if (context.mounted && files.isNotEmpty) {
      await SharePlus.instance.share(
        ShareParams(
          files: files,
          fileNameOverrides: [
            for (var index = 0; index < files.length; index++)
              attachments[index].name.isEmpty
                  ? files[index].name
                  : attachments[index].name,
          ],
        ),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron compartir los archivos.')),
      );
    }
  }
}
