import 'package:material_ui/material_ui.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = [
    (
      title: 'Quién es responsable',
      body:
          'Responsable legal: [completar nombre legal antes de publicar].\n'
          'Contacto de privacidad: [completar correo de soporte].',
    ),
    (
      title: 'Datos que guardas',
      body:
          'MeloPego guarda en este dispositivo la información que introduces: '
          'nombres, teléfonos, direcciones, identificaciones, datos bancarios '
          'y de otros medios de pago, además de imágenes, PDF y sus metadatos. '
          'No creamos una cuenta ni enviamos estos datos a servidores de MeloPego.',
    ),
    (
      title: 'Dónde se guardan y por cuánto tiempo',
      body:
          'Los registros se guardan en el almacenamiento privado de la app. '
          'Permanecen hasta que los eliminas, borras los datos de MeloPego o '
          'desinstalas la app. Eliminar una copia guardada no elimina el archivo '
          'original de la galería.',
    ),
    (
      title: 'Copiar, compartir y respaldar',
      body:
          'Copiar coloca el valor que eliges en el portapapeles del sistema. '
          'Compartir entrega solo el contenido que seleccionas a la aplicación '
          'que eliges en Android. Esa aplicación aplica sus propias prácticas '
          'de privacidad. Los respaldos que creas se cifran con una contraseña '
          'que MeloPego no guarda; tú decides dónde conservarlos y con quién '
          'compartirlos.',
    ),
    (
      title: 'Archivos e imágenes',
      body:
          'Al elegir una imagen o PDF, Android abre el selector del sistema. '
          'MeloPego guarda una copia privada del archivo seleccionado. Si tomas '
          'una foto, la acción se inicia cuando tú la solicitas.',
    ),
    (
      title: 'Seguridad y límites',
      body:
          'El almacenamiento de la app está aislado por Android. MeloPego no '
          'añade cifrado a la base de datos ni a los archivos locales. Los '
          'respaldos exportados sí se cifran. Ninguna medida elimina todos los '
          'riesgos de pérdida o acceso al dispositivo.',
    ),
    (
      title: 'Tus opciones',
      body:
          'Puedes editar o eliminar registros y documentos desde la app. '
          'Para solicitar información sobre privacidad, escribe a '
          '[completar correo de soporte antes de publicar]. Los archivos que '
          'ya compartiste con otra app o persona quedan fuera del control de '
          'MeloPego.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Política de privacidad')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Borrador de publicación',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Completa la identidad legal y el correo de contacto antes de '
                  'distribuir MeloPego.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final section in _sections) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    section.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
