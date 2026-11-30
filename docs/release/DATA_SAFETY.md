# Data Safety — propuesta de respuestas

**No enviar esta propuesta como una declaración final sin que el equipo la
confirme.** Google asigna al desarrollador la responsabilidad de que la
declaración coincida con la app, cada SDK y cualquier futura versión.

## Inventario observado en el código

- Sin cuenta, backend, sincronización, telemetría, analítica ni SDK de anuncios.
- El manifest principal no declara permisos; el manifest debug sí incorpora
  `INTERNET` para las herramientas Flutter. El APK debug por tanto no es
  prueba del manifest de producción. Los manifests
  `debug` y `profile` agregan `INTERNET` para las herramientas Flutter; no se
  debe inferir de ellos el contenido del release. El manifest release disponible
  en `build/` es un resultado obsoleto de Fase 13 con `com.example.melopego`,
  por lo que no sirve para auditar al candidato. Revisar permisos y SDKs del
  AAB firmado final antes de declarar.
- SQLite y adjuntos quedan en el espacio privado local. La app no cifra la base
  local ni los adjuntos con una clave propia; los respaldos exportados sí usan
  AES-256-GCM y contraseña del usuario.
- Imágenes/PDF se seleccionan explícitamente con el selector Android; la app
  copia el archivo elegido al espacio privado.
- Copiar, compartir texto/archivos y exportar un respaldo son acciones
  explícitas. Play excluye de “shared” ciertas transferencias iniciadas por el
  usuario que razonablemente espera compartir. La política de privacidad debe
  revelar igualmente estos flujos.

## Borrador del formulario

| Pregunta del formulario | Propuesta basada en el comportamiento actual | Confirmación necesaria |
| --- | --- | --- |
| ¿La app recopila datos? | **No**, si se mantiene el modo local y ningún SDK transmite datos. El acceso/procesamiento local no cuenta como collection según la definición de Play | Revisar AAB final y comportamiento de todos los SDKs; repetir si se añade red/telemetría |
| ¿La app comparte datos? | **No declarable para los flujos de usuario iniciados** si el share sheet solo transfiere el elemento que el usuario eligió y espera enviar | Confirmar que no exista transferencia adicional o automática. Si cambia el flujo, revisar la excepción |
| ¿Cifrado en tránsito? | No afirmar transporte propio: no hay servicio de red de MeloPego. Play puede omitir esta pregunta si se declara no collection/sharing | Revisar preguntas exactas que muestre Console |
| ¿El usuario puede solicitar borrado? | No hay cuenta ni servidor que borrar. El usuario puede borrar registros/archivos localmente, limpiar datos Android o desinstalar; una copia externa compartida queda fuera de control de la app | Asegurar que esta explicación coincide con las respuestas de Console |
| ¿Contiene anuncios? | **No**, no hay SDK ni espacios de publicidad en el código actual | Confirmar alcance comercial antes de firmar la declaración |
| Función financiera | Propuesta “no ofrece funciones financieras”: almacena/copía datos proporcionados por el usuario, pero no procesa pagos ni ofrece banca/billetera | Confirmar con el titular y completar la Financial features declaration para toda vía de distribución |

Los datos locales pueden incluir nombres, domicilios, teléfonos, números de
identificación, datos para recibir pagos y documentos/imagenes que el usuario
elige guardar. La categoría del dato no implica por sí misma “collected” si el
tratamiento permanece solo en el dispositivo. Las transferencias que realiza
el usuario se documentan en la política, aunque encajen en la excepción de
Data Safety para acción iniciada por el usuario.

Fuentes oficiales: [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469),
[User Data](https://support.google.com/googleplay/android-developer/answer/10144311),
[Financial features](https://support.google.com/googleplay/android-developer/answer/13849271).
