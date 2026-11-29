import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/widgets/records_read.dart';
import '../../records/domain/saved_record.dart';
import '../../records/presentation/record_organization.dart';
import '../../records/presentation/record_list_tile.dart';
import '../data/documents_store.dart';
import '../domain/document_record.dart';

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
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Comprobantes e identificaciones guardados en este dispositivo.',
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Agregar documento',
                    onPressed: () => context.push('/documents/new'),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            Expanded(
              child: docs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.description_outlined, size: 48),
                          const SizedBox(height: 12),
                          const Text('Aún no hay documentos'),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            onPressed: () => context.push('/documents/new'),
                            icon: const Icon(Icons.add),
                            label: const Text('Agregar documento'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                      itemCount: docs.length,
                      itemBuilder: (context, index) => _DocumentTile(
                        document: docs[index],
                        onTap: () =>
                            context.push('/documents/${docs[index].id}'),
                      ),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.document, required this.onTap});
  final DocumentRecord document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RecordListTile(
    record: SavedDocument(document),
    icon: document.type == DocumentType.receipt
        ? Icons.receipt_long_outlined
        : Icons.badge_outlined,
    title: document.title,
    subtitle: Text(
      '${document.type == DocumentType.receipt ? 'Comprobante de pago' : 'Documento personal'} · ${document.files.length} ${document.files.length == 1 ? 'archivo' : 'archivos'}',
    ),
    fullText: () => '',
    onTap: onTap,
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
        if (image != null) _pending.add(File(image.path));
      } else {
        final result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'pdf'],
        );
        for (final file in result) {
          if (file.path != null) _pending.add(File(file.path!));
        }
      }
      setState(() => _error = null);
    } on PlatformException {
      setState(() => _error = 'No se pudo seleccionar el archivo.');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final files = [
      ...?_original?.files.where((f) => !_removed.contains(f.path)),
    ];
    if (files.length + _pending.length > 10) {
      setState(() => _error = 'Puedes agregar hasta 10 archivos.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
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
          padding: const EdgeInsets.all(20),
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
            const SizedBox(height: 16),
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
                      : '${_date!.day}/${_date!.month}/${_date!.year}',
                ),
              ),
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
              if (_amount.text.trim().isNotEmpty)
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
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => _pick(),
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Elegir archivos'),
                ),
                if (_type == DocumentType.receipt)
                  OutlinedButton.icon(
                    onPressed: _saving ? null : () => _pick(camera: true),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Tomar foto'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (final file in [
              ...?_original?.files.where((f) => !_removed.contains(f.path)),
              ..._pending.map(
                (f) => DocumentFile(
                  path: f.path,
                  name: path.basename(f.path),
                  mimeType: '',
                  size: f.lengthSync(),
                ),
              ),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  file.mimeType == 'application/pdf' ||
                          path.extension(file.path).toLowerCase() == '.pdf'
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined,
                ),
                title: Text(
                  file.name.isEmpty ? path.basename(file.path) : file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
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
              ),
            Text(
              '${(_original?.files.where((f) => !_removed.contains(f.path)).length ?? 0) + _pending.length} de 10 archivos · máximo 25 MB por archivo',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
      return Scaffold(
        appBar: AppBar(
          title: Text(document.title),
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
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              document.type == DocumentType.receipt
                  ? 'Comprobante de pago'
                  : 'Documento personal',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (document.documentDate != null)
              Text(
                'Fecha: ${document.documentDate!.day}/${document.documentDate!.month}/${document.documentDate!.year}',
              ),
            if (document.amount != null)
              Text(
                'Monto: ${document.amount} ${document.currency?.code ?? ''}',
              ),
            if (document.recipient != null)
              Text('Destinatario: ${document.recipient}'),
            if (document.reference != null)
              Text('Referencia: ${document.reference}'),
            if (document.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(document.note!),
              ),
            RecordOrganizationSection(categoryId: document.categoryId),
            for (final file in document.files) ...[
              const SizedBox(height: 12),
              _DocumentFileView(file: file),
              TextButton.icon(
                onPressed: () async {
                  final resolved = await store.resolveFile(file);
                  await SharePlus.instance.share(
                    ShareParams(
                      files: [
                        XFile(
                          resolved.path,
                          mimeType: file.mimeType,
                          name: file.name.isEmpty
                              ? path.basename(file.path)
                              : file.name,
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.share_outlined),
                label: const Text('Compartir archivo'),
              ),
            ],
            if (document.files.length > 1)
              FilledButton.icon(
                onPressed: () async {
                  try {
                    final files = <XFile>[];
                    for (final file in document.files) {
                      final resolved = await store.resolveFile(file);
                      files.add(
                        XFile(
                          resolved.path,
                          mimeType: file.mimeType,
                          name: file.name.isEmpty
                              ? path.basename(file.path)
                              : file.name,
                        ),
                      );
                    }
                    await SharePlus.instance.share(ShareParams(files: files));
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No se pudieron preparar los archivos para compartir.',
                          ),
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.share),
                label: const Text('Compartir todos los archivos'),
              ),
          ],
        ),
      );
    },
  );
}

class _DocumentFileView extends StatelessWidget {
  const _DocumentFileView({required this.file});
  final DocumentFile file;
  @override
  Widget build(BuildContext context) {
    final future = DocumentsStore().resolveFile(file);
    if (file.mimeType == 'application/pdf') {
      return FutureBuilder<File>(
        future: future,
        builder: (context, snapshot) => snapshot.data == null
            ? const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              )
            : SizedBox(height: 460, child: PdfViewer.file(snapshot.data!.path)),
      );
    }
    return FutureBuilder<File>(
      future: future,
      builder: (context, snapshot) => snapshot.data == null
          ? const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(snapshot.data!, fit: BoxFit.contain),
            ),
    );
  }
}
