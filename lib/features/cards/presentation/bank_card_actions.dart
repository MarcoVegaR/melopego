import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const _channel = MethodChannel('melopego/sharing');

Future<void> copyBankText(BuildContext context, String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
  } on PlatformException {
    if (context.mounted) _feedback(context, 'No se pudo copiar.');
    return;
  }

  var showsPreview = false;
  try {
    showsPreview =
        await _channel.invokeMethod<bool>('showsClipboardPreview') ?? false;
  } on MissingPluginException {
    // The Android channel is not available in widget tests.
  } on PlatformException {
    // Copy already succeeded. Use the in-app confirmation.
  }
  if (context.mounted && !showsPreview) _feedback(context, 'Copiado');
}

Future<void> shareBankText(BuildContext context, String text) async {
  try {
    await _channel.invokeMethod<void>('shareText', text);
  } on PlatformException {
    if (context.mounted) {
      _feedback(context, 'No se pudo abrir el menú para compartir.');
    }
  } on MissingPluginException {
    if (context.mounted) _feedback(context, 'Compartir no está disponible.');
  }
}

void _feedback(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
