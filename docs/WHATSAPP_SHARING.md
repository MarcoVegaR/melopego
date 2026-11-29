# Copia y uso compartido de datos bancarios

## Decisión vigente

- Cada fila comparte su valor normalizado individual con `ACTION_SEND` /
  `EXTRA_TEXT` / `text/plain`. Copiar y compartir leen el mismo `field.copy`;
  no añaden etiqueta, alias ni encabezado.
- **Copiar todo** y **Compartir todo** usan `formatBankCardText`. Los campos
  opcionales se omiten y los prefijos de identificación aparecen en el texto
  completo. El formato actual es provisional hasta completar las pruebas con
  las apps bancarias; véase
  [compatibilidad bancaria](BANK_CLIPBOARD_COMPATIBILITY.md).
- El menú Android se abre mediante el `MethodChannel` existente. Cancelarlo
  no altera la tarjeta y MeloPego no declara que se haya enviado el texto.
- No hay dependencia nueva ni permiso de compartir añadido.

Ejemplo actual de Compartir todo con datos ficticios:

```text
Banco: Banesco (0134)
Cédula: V-00123456
Teléfono: 04120000000
Cuenta: 01340000000000000000
Titular: Persona de prueba
Tipo de cuenta: Corriente
```

## Investigación

Revisión del 28 de noviembre de 2026:

- [Contrato de `Intent`](https://developer.android.com/reference/android/content/Intent#ACTION_SEND_MULTIPLE):
  describe `ACTION_SEND_MULTIPLE` como entrega de varios datos y admite extras
  tipo `ArrayList` para `EXTRA_TEXT` o `EXTRA_STREAM`. Esto define el transporte,
  no que cada texto cree una burbuja en una aplicación de mensajería.
- [Android Sharesheet](https://developer.android.com/training/sharing/send):
  muestra `ACTION_SEND` + `EXTRA_TEXT` para texto y `ACTION_SEND_MULTIPLE` con
  `EXTRA_STREAM` para varios URI. El receptor interpreta lo compartido.
- [Click to Chat de WhatsApp](https://faq.whatsapp.com/5913398998672934):
  documenta un texto prellenado por enlace y la selección de contacto. No
  encontramos un contrato público para múltiples mensajes de texto en WhatsApp
  ni WhatsApp Business.
- [Canales de plataforma Flutter](https://docs.flutter.dev/platform-integration/platform-channels)
  y [`share_plus`](https://pub.dev/packages/share_plus): el plugin expone un
  `String` para texto y una colección para archivos. No aportaría una API de
  múltiples mensajes de texto. Su [implementación Android](https://github.com/fluttercommunity/plus_plugins/blob/main/packages/share_plus/share_plus/android/src/main/kotlin/dev/fluttercommunity/plus/share/Share.kt)
  usa `ACTION_SEND` para texto y reserva `ACTION_SEND_MULTIPLE` para varios
  archivos. Se usa un canal Kotlin pequeño porque la app solo soporta Android.
- [Informe de `share_plus` sobre receptores que ignoran `EXTRA_TEXT` como lista](https://github.com/fluttercommunity/plus_plugins/issues/176):
  mantenedores observaron que apps receptoras descartaban una lista de textos.
- [Pregunta de la comunidad sobre compartir dos mensajes](https://stackoverflow.com/questions/66535245/share-multiple-message-with-action-send):
  no aporta un mecanismo estándar para enviar dos mensajes con un único
  `ACTION_SEND`.
- [Discusión sobre `ACTION_SEND_MULTIPLE` y captions](https://stackoverflow.com/questions/79835738/):
  confirma que la app receptora decide cómo tratar los textos; no prueba
  mensajes independientes en WhatsApp.

## Historial de `ACTION_SEND_MULTIPLE`

La prueba de concepto anterior usó `ACTION_SEND_MULTIPLE` / `EXTRA_TEXT` con
tres valores ficticios:

```text
0134
12345678
04120000000
```

En el emulador Android 16 con WhatsApp `2.26.47.72`, WhatsApp mostró
**«No se puede enviar un mensaje vacío»**. Un cambio posterior aumentó el
payload a siete textos, pero solo se comprobó que Android mostraba el selector;
no se verificó la recepción de esos siete valores. WhatsApp Business no se
probó.

Por contraste, el equipo confirmó que `ACTION_SEND` con un texto completo sí
se recibió como una sola burbuja. La investigación de Android, WhatsApp y
receptores Flutter se conserva abajo como registro. El probe y el constructor
`bankCardMessages` se retiraron del código.

## Resultado y alternativas

`ACTION_SEND_MULTIPLE` transporta varios datos, pero no define que cada texto
sea una burbuja de chat. WhatsApp rechazó el `ArrayList<CharSequence>` probado.
Ver WhatsApp en el selector solo prueba la resolución del Intent.

La decisión de producto reemplaza la expectativa de una secuencia automática:
cada toque de **Compartir [campo]** o **Compartir todo** inicia una acción
individual, explícita y con `ACTION_SEND`. El usuario elige aplicación y
destinatario, y confirma en la app receptora. No se encadenan envíos ni se usa
Click to Chat, automatización de interfaz, API privada o backend. La entrega
del texto completo en WhatsApp sí fue observada; la interoperabilidad con apps
bancarias se documenta por separado.
