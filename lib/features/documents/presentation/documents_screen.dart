import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:pdfrx/pdfrx.dart';

import '../../../core/widgets/records_read.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/record_detail_header.dart';
import '../../records/domain/saved_record.dart';
import '../../records/presentation/record_organization.dart';
import '../../records/presentation/record_create_bar.dart';
import '../../records/presentation/saved_records_content.dart';
import '../data/documents_store.dart';
import '../domain/document_record.dart';
import 'document_actions.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key, required this.store});
  final DocumentsStore store;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: RecordsRead<DocumentRecord>(
      listenable: store,
      read: () => store.documents,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: store.refresh,
              child: const Text(
                'No se pudieron cargar los documentos. Reintentar',
              ),
            ),
          );
        }
        final docs = snapshot.data;
        if (docs == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final create = FilledButton.icon(
          onPressed: () => context.push('/documents/new'),
          icon: const Icon(Icons.add),
          label: const Text('Nuevo documento'),
        );
        return Column(
          children: [
            Expanded(
              child: docs.isEmpty
                  ? EmptyState(
                      icon: Icons.description_outlined,
                      title: 'Aún no hay documentos',
                      description: 'Guarda comprobantes e identificaciones en este dispositivo.',
                      action: create,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: docs.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) => DocumentListTile(
                        store: store,
                        document: docs[index],
                        onTap: () =>
                            context.push('/documents/${docs[index].id}'),
                      ),
                    ),
            ),
            if (docs.isNotEmpty) RecordCreateBar(action: create),
          ],
        );
      },
    ),
  );
}

class DocumentForm extends StatefulWidget {
  const DocumentForm({
    super.key,
    required this.store,
    this.id,
    this.returnToSelector = false,
  });
  final DocumentsStore store;
  final int? id;
  final bool returnToSelector;
  @override
  State<DocumentForm> createState() => _DocumentFormState();
}

class _DocumentFormState extends State<DocumentForm> {
  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  final _alias = TextEditingController();
  final _amount = TextEditingController();
  final _recipient = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();
  final _pending = <File>[];
  final _removed = <String>{};
  DocumentRecord? _original;
  DocumentType _type = DocumentType.receipt;
  DocumentCurrency? _currency;
  DateTime? _date;
  bool _loading = false;
  bool _saving = false;
  String? _error;
  String? _fileError;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) {
      _load();
    } else {
      _date = DateTime.now();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final document = (await widget.store.documents).firstWhere(
        (item) => item.id == widget.id,
      );
      _original = document;
      _type = document.type;
      _alias.text = document.alias ?? '';
      _amount.text = document.amount ?? '';
      _recipient.text = document.recipient ?? '';
      _reference.text = document.reference ?? '';
      _currency = document.currency;
      _date = document.documentDate;
      _note.text = document.note ?? '';
    } catch (_) {
      _error = 'No se pudo abrir el documento.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pick({bool camera = false}) async {
    try {
      if (camera) {
        final image = await ImagePicker().pickImage(source: ImageSource.camera);
        if (!mounted) return;
        if (image != null) _pending.add(File(image.path));
      } else {
        final result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'pdf'],
        );
        if (!mounted) return;
        for (final file in result) {
          if (file.path != null) _pending.add(File(file.path!));
        }
      }
      setState(() => _fileError = null);
    } on PlatformException {
      if (mounted) {
        setState(() => _fileError = 'No se pudo seleccionar el archivo.');
      }
    }
  }

  void _showFileError(String message) {
    FocusScope.of(context).unfocus();
    setState(() => _fileError = message);
    _scroll.jumpTo(0);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final files = [
      ...?_original?.files.where((f) => !_removed.contains(f.path)),
    ];
    final fileCount = files.length + _pending.length;
    if (fileCount == 0) {
      _showFileError('Agrega al menos un archivo.');
      return;
    }
    if (fileCount > 10) {
      _showFileError('Puedes agregar hasta 10 archivos.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _fileError = null;
    });
    try {
      final record = DocumentRecord(
        id: _original?.id,
        type: _type,
        alias: _alias.text,
        documentDate: _type == DocumentType.receipt ? _date : null,
        amount: _type == DocumentType.receipt && _amount.text.trim().isNotEmpty
            ? _amount.text.trim()
            : null,
        currency:
            _type == DocumentType.receipt && _amount.text.trim().isNotEmpty
            ? _currency
            : null,
        recipient: _type == DocumentType.receipt ? _recipient.text : null,
        reference: _type == DocumentType.receipt ? _reference.text : null,
        note: _note.text,
        categoryId: _original?.categoryId,
        isFavorite: _original?.isFavorite ?? false,
        createdAt: _original?.createdAt,
        files: _original?.files ?? const [],
      );
      final id = await widget.store.save(
        record,
        newFiles: _pending,
        removedPaths: _removed,
      );
      if (mounted) {
        context.pop(
          widget.returnToSelector && _original == null
              ? '/documents/$id'
              : null,
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst(
            'Invalid argument(s): ',
            '',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _alias.dispose();
    _amount.dispose();
    _recipient.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? 'Nuevo documento' : 'Editar documento'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            SegmentedButton<DocumentType>(
              segments: const [
                ButtonSegment(
                  value: DocumentType.receipt,
                  label: Text('Comprobante'),
                ),
                ButtonSegment(
                  value: DocumentType.personal,
                  label: Text('Personal'),
                ),
              ],
              selected: {_type},
              onSelectionChanged: _saving
                  ? null
                  : (value) => setState(() => _type = value.first),
            ),
            const SizedBox(height: 20),
            _buildFiles(context),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                _type == DocumentType.receipt
                    ? 'Datos del comprobante'
                    : 'Datos del documento',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _alias,
              decoration: const InputDecoration(
                labelText: 'Nombre o concepto (opcional)',
              ),
            ),
            if (_type == DocumentType.receipt) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final now = DateTime.now();
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _date ?? now,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(now.year + 1),
                  );
                  if (date != null) setState(() => _date = date);
                },
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(
                  _date == null
                      ? 'Agregar fecha'
                      : 'Fecha: ${MaterialLocalizations.of(context).formatCompactDate(_date!)}',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monto (opcional)',
                ),
                onChanged: (value) {
                  setState(() {
                    if (value.isEmpty) _currency = null;
                  });
                },
              ),
              if (_amount.text.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<DocumentCurrency>(
                  initialValue: _currency,
                  decoration: const InputDecoration(labelText: 'Moneda'),
                  items: const [
                    DropdownMenuItem(
                      value: DocumentCurrency.usd,
                      child: Text('USD'),
                    ),
                    DropdownMenuItem(
                      value: DocumentCurrency.ves,
                      child: Text('VES'),
                    ),
                  ],
                  onChanged: (value) => setState(() => _currency = value),
                  validator: (value) =>
                      _amount.text.trim().isNotEmpty && value == null
                      ? 'Selecciona una moneda.'
                      : null,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipient,
                decoration: const InputDecoration(
                  labelText: 'Destinatario (opcional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reference,
                decoration: const InputDecoration(
                  labelText: 'Referencia (opcional)',
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observaciones (opcional)',
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Guardando…' : 'Guardar documento'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiles(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final existing = _original?.files.where(
      (file) => !_removed.contains(file.path),
    );
    final total = (existing?.length ?? 0) + _pending.length;
    final entries = [
      ...?existing,
      ..._pending.map(
        (file) => DocumentFile(
          path: file.path,
          name: path.basename(file.path),
          mimeType: '',
          size: file.lengthSync(),
        ),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Archivos', style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 4),
          Text(
            'Añade al menos un archivo.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _saving ? null : () => _pick(),
                icon: const Icon(Icons.attach_file_rounded, size: 19),
                label: const Text('Elegir archivos'),
              ),
              if (_type == DocumentType.receipt)
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => _pick(camera: true),
                  icon: const Icon(Icons.photo_camera_outlined, size: 19),
                  label: const Text('Tomar foto'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$total de 10 archivos · máximo 25 MB por archivo',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (_fileError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(_fileError!, style: TextStyle(color: colors.error)),
              ),
            ),
          for (final file in entries) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsetsDirectional.only(
                start: 12,
                top: 2,
                bottom: 2,
                end: 2,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    file.mimeType == 'application/pdf' ||
                            path.extension(file.path).toLowerCase() == '.pdf'
                        ? Icons.picture_as_pdf_outlined
                        : Icons.image_outlined,
                    size: 20,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      file.name.isEmpty ? path.basename(file.path) : file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    tooltip: 'Quitar archivo',
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                            if (_pending.any((f) => f.path == file.path)) {
                              _pending.removeWhere((f) => f.path == file.path);
                            } else {
                              _removed.add(file.path);
                            }
                          }),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DocumentScreen extends StatelessWidget {
  const DocumentScreen({super.key, required this.store, required this.id});
  final DocumentsStore store;
  final int id;

  @override
  Widget build(BuildContext context) => RecordsRead<DocumentRecord>(
    listenable: store,
    read: () => store.documents,
    builder: (context, snapshot) {
      final docs = snapshot.data;
      if (snapshot.hasError) {
        return Scaffold(
          appBar: AppBar(title: const Text('Documento')),
          body: RecordReadFailure(retry: store.refresh),
        );
      }
      if (docs == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final matches = docs.where((item) => item.id == id);
      if (matches.isEmpty) {
        return const Scaffold(
          body: Center(child: Text('Documento no disponible')),
        );
      }
      final document = matches.first;
      final rows = <(String, String)>[
        if (document.documentDate case final date?)
          ('Fecha', '${date.day}/${date.month}/${date.year}'),
        if (document.amount case final amount?)
          ('Monto', '$amount ${document.currency?.code ?? ''}'.trimRight()),
        if (document.recipient case final recipient?)
          ('Destinatario', recipient),
        if (document.reference case final reference?) ('Referencia', reference),
        if (document.note case final note?) ('Observaciones', note),
      ];
      return Scaffold(
        appBar: AppBar(
          title: const Text('Documento'),
          actions: [
            FavoriteButton(record: SavedDocument(document)),
            PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'edit') {
                  context.push('/documents/$id/edit');
                }
                if (action == 'category') {
                  await changeRecordCategory(context, SavedDocument(document));
                }
                if (!context.mounted) return;
                if (action == 'delete') {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar documento'),
                      content: const Text(
                        'Se eliminará el documento y sus archivos guardados en MeloPego.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                  );
                  if (yes == true) {
                    await store.delete(id);
                    if (context.mounted) context.pop();
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Editar')),
                PopupMenuItem(
                  value: 'category',
                  child: Text('Cambiar categoría'),
                ),
                PopupMenuItem(value: 'delete', child: Text('Eliminar')),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            RecordDetailHeader(
              title: document.title,
              icon: document.type == DocumentType.receipt
                  ? Icons.receipt_long_outlined
                  : Icons.badge_outlined,
              subtitle: document.alias == null
                  ? null
                  : document.type == DocumentType.receipt
                  ? 'Comprobante de pago'
                  : 'Documento personal',
            ),
            if (rows.isNotEmpty)
              Card(
                child: Column(
                  children: [
                    for (final (index, row) in rows.indexed) ...[
                      if (index > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      _DocumentInfoRow(label: row.$1, value: row.$2),
                    ],
                  ],
                ),
              ),
            if (rows.isNotEmpty && document.files.isNotEmpty)
              const SizedBox(height: 16),
            for (final file in document.files) ...[
              _DocumentFileView(
                key: ValueKey(file.path),
                file: file,
                store: store,
              ),
              const SizedBox(height: 12),
            ],
            if (document.files.length > 1)
              FilledButton.icon(
                onPressed: () =>
                    shareDocumentFiles(context, store, document.files),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('Compartir todos los archivos'),
              ),
            RecordOrganizationSection(categoryId: document.categoryId),
          ],
        ),
      );
    },
  );
}

class _DocumentInfoRow extends StatelessWidget {
  const _DocumentInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _DocumentFileView extends StatefulWidget {
  const _DocumentFileView({super.key, required this.file, required this.store});
  final DocumentFile file;
  final DocumentsStore store;
  @override
  State<_DocumentFileView> createState() => _DocumentFileViewState();
}

class _DocumentFileViewState extends State<_DocumentFileView> {
  late final _file = _findFile();

  Future<File?> _findFile() async {
    final file = await widget.store.resolveFile(widget.file);
    return await file.exists() ? file : null;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<File?>(
    future: _file,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final file = snapshot.data;
      final colors = Theme.of(context).colorScheme;
      if (file == null) {
        return Card(
          child: ListTile(
            leading: Icon(Icons.broken_image_outlined, color: colors.error),
            title: const Text('Archivo no disponible'),
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: widget.file.mimeType == 'application/pdf'
                ? SizedBox(
                    height: 420,
                    child: PdfViewer.file(
                      file.path,
                      params: PdfViewerParams(
                        errorBannerBuilder: (context, error, stack, document) =>
                            const Center(
                              child: Text('No se pudo mostrar el PDF.'),
                            ),
                      ),
                    ),
                  )
                : Image.file(
                    file,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No se pudo mostrar la imagen.'),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              onPressed: () =>
                  shareDocumentFiles(context, widget.store, [widget.file]),
              icon: const Icon(Icons.share_outlined, size: 18),
              label: const Text('Compartir archivo'),
            ),
          ),
        ],
      );
    },
  );
}
