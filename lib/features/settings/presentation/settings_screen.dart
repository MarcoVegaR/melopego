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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        const _SettingsHeader('Organización'),
        _SettingsGroup(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
              horizontalTitleGap: 12,
              minLeadingWidth: 42,
              leading: const _SettingsIcon(Icons.folder_outlined),
              title: const Text('Categorías'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onTap: () => context.push('/settings/categories'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const _SettingsHeader('Datos y almacenamiento'),
        _SettingsGroup(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
              horizontalTitleGap: 12,
              minLeadingWidth: 42,
              leading: const _SettingsIcon(Icons.lock_outline),
              title: const Text('Privacidad'),
              subtitle: const Text(
                'Consulta cómo se guardan y comparten tus datos.',
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onTap: () => context.push('/settings/privacy'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _BackupControls(),
        const SizedBox(height: 12),
        const _SettingsGroup(children: [_StorageUsage()]),
        const SizedBox(height: 20),
        const _SettingsHeader('Información'),
        _SettingsGroup(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
              horizontalTitleGap: 12,
              minLeadingWidth: 42,
              leading: const _SettingsIcon(Icons.info_outline),
              title: const Text('Acerca de MeloPego'),
              subtitle: const Text('Tus datos, siempre a mano'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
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
            const Divider(height: 1, indent: 62, endIndent: 12),
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
              horizontalTitleGap: 12,
              minLeadingWidth: 42,
              leading: const _SettingsIcon(Icons.article_outlined),
              title: const Text('Licencias de código abierto'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'MeloPego',
                applicationVersion: '1.0.0',
              ),
            ),
          ],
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SettingsGroup(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SettingsIcon(Icons.enhanced_encryption_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Respaldo y restauración',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'El archivo se cifra con una contraseña que solo tú conoces. MeloPego no la guarda.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_busy) ...[
                const SizedBox(height: 14),
                const LinearProgressIndicator(),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _busy ? null : _createBackup,
                    icon: const Icon(Icons.lock_outline, size: 18),
                    label: const Text('Crear respaldo cifrado'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _restoreBackup,
                    icon: const Icon(Icons.restore, size: 18),
                    label: const Text('Restaurar respaldo'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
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
        if (widget.confirm) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _confirmation,
            obscureText: _obscure,
            decoration: const InputDecoration(labelText: 'Repetir contraseña'),
          ),
        ],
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
      contentPadding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      horizontalTitleGap: 12,
      minLeadingWidth: 42,
      leading: const _SettingsIcon(Icons.storage_outlined),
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
        icon: const Icon(Icons.refresh_rounded),
      ),
    ),
  );
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: colors.onPrimaryContainer),
    );
  }
}
