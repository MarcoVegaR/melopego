import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../../../features/categories/presentation/organization_scope.dart';
import '../data/secure_backup_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Organización', style: Theme.of(context).textTheme.titleMedium),
        ListTile(
          leading: const Icon(Icons.folder_outlined),
          title: const Text('Categorías'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/categories'),
        ),
        const SizedBox(height: 16),
        Text(
          'Datos y almacenamiento',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Privacidad'),
          subtitle: const Text(
            'Consulta cómo se guardan y comparten tus datos.',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/settings/privacy'),
        ),
        const _BackupControls(),
        const Divider(),
        const _StorageUsage(),
        const SizedBox(height: 16),
        Text('Información', style: Theme.of(context).textTheme.titleMedium),
        ListTile(
          leading: const Icon(Icons.info_outline),
          trailing: const Icon(Icons.chevron_right),
          title: const Text('Acerca de MeloPego'),
          subtitle: const Text('Tus datos, siempre a mano'),
          onTap: () async {
            final package = await PackageInfo.fromPlatform();
            if (!context.mounted) return;
            showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('MeloPego'),
                scrollable: true,
                content: Text(
                  'Versión ${package.version}+${package.buildNumber}\n\n'
                  'Tus datos, siempre a mano. Organiza y comparte información frecuente desde este dispositivo.\n\n'
                  'Si desinstalas MeloPego o borras sus datos, puedes perder la información guardada.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => showLicensePage(
                      context: dialogContext,
                      applicationName: 'MeloPego',
                      applicationVersion: package.version,
                    ),
                    child: const Text('Ver licencias'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            );
          },
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.article_outlined),
          title: const Text('Licencias de código abierto'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'MeloPego',
            applicationVersion: '1.0.0',
          ),
        ),
      ],
    ),
  );
}

class _BackupControls extends StatefulWidget {
  const _BackupControls();
  @override
  State<_BackupControls> createState() => _BackupControlsState();
}

class _BackupControlsState extends State<_BackupControls> {
  final _backup = SecureBackupStore();
  bool _busy = false;

  Future<void> _createBackup() async {
    final password = await _passwordDialog(confirm: true);
    if (password == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final file = await _backup.create(password);
      final timestamp = DateTime.now().toIso8601String().split('.').first;
      final fileName = 'MeloPego-${timestamp.replaceAll(':', '-')}.melopego';
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/octet-stream')],
          fileNameOverrides: [fileName],
          text: 'Respaldo cifrado de MeloPego',
        ),
      );
    } catch (error) {
      if (mounted) _message(_safeError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurar respaldo'),
        content: const Text(
          'La restauración reemplazará los registros, categorías y documentos actuales. Continúa solo si tienes un respaldo reciente de los datos actuales.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['melopego'],
      );
      if (files.isEmpty || files.first.path == null || !mounted) return;
      final password = await _passwordDialog(confirm: false);
      if (password == null || !mounted) return;
      setState(() => _busy = true);
      await _backup.restore(File(files.first.path!), password);
      if (!mounted) return;
      OrganizationScope.of(context).refreshRecords(null);
      _message('Respaldo restaurado correctamente.');
    } catch (error) {
      if (mounted) _message(_safeError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _passwordDialog({required bool confirm}) =>
      showDialog<String>(
        context: context,
        builder: (context) => _BackupPasswordDialog(confirm: confirm),
      );

  String _safeError(Object error) => error is FormatException
      ? error.message.toString()
      : 'No se completó la operación. Verifica el archivo, la contraseña y el espacio disponible.';

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.enhanced_encryption_outlined),
            title: Text('Respaldo y restauración'),
            subtitle: Text(
              'El archivo se cifra con una contraseña que solo tú conoces. MeloPego no la guarda.',
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _createBackup,
                icon: const Icon(Icons.lock_outline),
                label: const Text('Crear respaldo cifrado'),
              ),
              TextButton.icon(
                onPressed: _busy ? null : _restoreBackup,
                icon: const Icon(Icons.restore),
                label: const Text('Restaurar respaldo'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _BackupPasswordDialog extends StatefulWidget {
  const _BackupPasswordDialog({required this.confirm});
  final bool confirm;
  @override
  State<_BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<_BackupPasswordDialog> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.length < 12) {
      setState(() => _error = 'Usa al menos 12 caracteres.');
      return;
    }
    if (widget.confirm && _password.text != _confirmation.text) {
      setState(() => _error = 'Las contraseñas no coinciden.');
      return;
    }
    Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.confirm ? 'Proteger el respaldo' : 'Contraseña del respaldo',
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _password,
          obscureText: _obscure,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Contraseña (mínimo 12 caracteres)',
            suffixIcon: IconButton(
              tooltip: _obscure ? 'Mostrar contraseña' : 'Ocultar contraseña',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
            ),
          ),
        ),
        if (widget.confirm)
          TextField(
            controller: _confirmation,
            obscureText: _obscure,
            decoration: const InputDecoration(labelText: 'Repetir contraseña'),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _submit,
        child: Text(widget.confirm ? 'Crear' : 'Restaurar'),
      ),
    ],
  );
}

class _StorageUsage extends StatefulWidget {
  const _StorageUsage();
  @override
  State<_StorageUsage> createState() => _StorageUsageState();
}

class _StorageUsageState extends State<_StorageUsage> {
  late Future<int> _size;

  @override
  void initState() {
    super.initState();
    _size = _readSize();
  }

  Future<int> _readSize() async {
    final support = await getApplicationSupportDirectory();
    final databases = await getDatabasesPath();
    var total = 0;
    for (final root in [Directory(support.path), Directory(databases)]) {
      if (!await root.exists()) continue;
      await for (final entity in root.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) {
          try {
            total += await entity.length();
          } on FileSystemException {
            // A file may disappear while calculating the total.
          }
        }
      }
    }
    return total;
  }

  String _formatSize(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<int>(
    future: _size,
    builder: (context, snapshot) => ListTile(
      leading: const Icon(Icons.storage_outlined),
      title: const Text('Espacio utilizado'),
      subtitle: Text(
        snapshot.hasError
            ? 'No disponible'
            : snapshot.hasData
            ? _formatSize(snapshot.data!)
            : 'Calculando…',
      ),
      trailing: IconButton(
        tooltip: 'Actualizar medición',
        onPressed: () => setState(() => _size = _readSize()),
        icon: const Icon(Icons.refresh),
      ),
    ),
  );
}
