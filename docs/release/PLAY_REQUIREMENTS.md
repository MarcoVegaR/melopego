# Requisitos de Google Play y estado de MeloPego

**Consulta:** 30 de noviembre de 2026. Las políticas pueden cambiar; confirma
de nuevo en Play Console inmediatamente antes de enviar una versión.

## Requisitos vigentes para una app nueva de teléfono/tablet

| Requisito | Regla oficial vigente | Estado / acción |
| --- | --- | --- |
| Target API | Desde el 31 de agosto de 2026, apps nuevas y actualizaciones deben apuntar a Android 16 / API 36 o superior. [Política de target API](https://support.google.com/googleplay/android-developer/answer/11926878) | Preparado: target/compile SDK 36. Confirmar en el AAB final |
| Formato de publicación | Google Play requiere Android App Bundle para aplicaciones nuevas. Play genera APKs optimizados a partir del AAB. [App bundles](https://support.google.com/googleplay/android-developer/answer/9859152) | Pendiente: no existe AAB de producción porque no hay upload key |
| Firma | El AAB enviado debe estar firmado; Play App Signing separa la **upload key** del **app signing key** que Google custodia. [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756) | Pendiente de generar la upload key con el equipo y enrolar Play App Signing |
| 64 bits | Las aplicaciones que contienen bibliotecas nativas deben incluir arquitectura de 64 bits. [64-bit support](https://developer.android.com/google/play/requirements/64-bit) | El APK debug candidato contiene `arm64-v8a`, `armeabi-v7a` y `x86_64`; confirmar de nuevo en el AAB firmado |
| Páginas de memoria 16 KB | Las bibliotecas nativas deben admitir dispositivos de 16 KB. Google fija el 1 de febrero de 2027 como fecha límite para bloquear actualizaciones incompatibles. [Guía oficial 16 KB](https://developer.android.com/guide/practices/page-sizes) | Evidencia de debug: `zipalign -P 16 -c` pasa para APK; `bundletool` informa `PAGE_ALIGNMENT_16K` para AAB diagnóstico; los segmentos ELF muestreados arm64/x86_64 están alineados a 16 KB. Las 11 pruebas de integración pasaron en AVD API 36 con `PAGE_SIZE=16384`. Criterio técnico candidato cumplido; revalidar todos los `.so` y alineación sobre APK/AAB release firmado antes de entregar |
| Política de privacidad | Se requiere URL HTTPS pública, accesible globalmente, no PDF, y link o texto dentro de la app. Debe identificar responsable/contacto, datos, usos, compartición, seguridad, retención y eliminación. [Preparar la revisión](https://support.google.com/googleplay/android-developer/answer/9859455), [política de datos](https://support.google.com/googleplay/android-developer/answer/10144311) | Borrador listo en esta carpeta y lectura local en la app; identidad legal/contacto y publicación de la URL pendientes |
| Data Safety | Se exige una declaración exacta, incluso si no se recopilan datos; incluye prácticas de SDKs. [Data Safety](https://support.google.com/googleplay/android-developer/answer/10787469) | Propuesta pendiente de revisión del equipo y envío desde Play Console |
| Financial features | Todos los desarrolladores deben completar la declaración, incluida la opción “mi app no ofrece funciones financieras”. [Declaración financiera](https://support.google.com/googleplay/android-developer/answer/13849271) | La propuesta es “sin funciones financieras” porque no procesa pagos, ofrece cuentas ni presta asesoría. Requiere confirmación del equipo en Console |
| Anuncios | Play Console pide declarar si la app contiene anuncios; se consideran también los SDKs publicitarios. [Preparar revisión](https://support.google.com/googleplay/android-developer/answer/9859455) | Propuesta “No”: el código y dependencias revisados no muestran publicidad. Reconfirmar al congelar dependencias |
| Clasificación | Cada app nueva debe completar el cuestionario IARC. No se puede asignar una clasificación definitiva antes de las respuestas en Console. [Clasificación](https://support.google.com/googleplay/android-developer/answer/9859655) | Pendiente del equipo; borrador de categoría de contenido en `STORE_LISTING.md` |
| Recursos | Icono 512×512 PNG RGBA ≤1 MiB; feature graphic 1024×500 JPEG/PNG 24-bit; entre 2 y 8 capturas telefónicas, 320–3840 px por lado y ≤8 MiB cada una. Cuatro capturas de al menos 1080×1920 son recomendadas para promoción. [Recursos de ficha](https://support.google.com/googleplay/android-developer/answer/9866151) | Icono y feature graphic cumplen dimensiones y formato; cuatro capturas ficticias 1080×1920 preparadas. Revisar contenido, branding y alt text con el equipo antes de subir |
| VersionCode | El `versionCode` debe aumentar en cada actualización; máximo 2.100.000.000. [Crear app](https://support.google.com/googleplay/android-developer/answer/9859152) | `1.0.0+1` es candidato para primera publicación; no se ha enviado a Play |
| Test account / acceso | La app no requiere cuenta ni credenciales; el revisor debe poder usar sus flujos sin acceder a un backend. | Sin credenciales de revisión; documentarlo en la ficha |

### Requisito condicional de cuenta personal

Si la cuenta es personal y fue creada después del **13 de noviembre de 2023**,
Google exige un closed test con al menos **12 testers opt-in continuos durante
14 días**, completar una solicitud de acceso a producción y verificar un
dispositivo Android físico mediante Play Console. Es condicional al tipo/fecha
real de cuenta; no se infiere que aplique. Fuentes:
[pruebas personales](https://support.google.com/googleplay/android-developer/answer/14151465),
[verificación de dispositivo](https://support.google.com/googleplay/android-developer/answer/14316361).

El alta de cuenta cuesta **USD 25 una sola vez** y requiere aceptar el acuerdo
de distribución y verificar identidad. Para cuentas de organización se exige
D‑U‑N‑S y datos/documentos de la entidad; la política recomienda/obliga
organización según tipo de actividad. La cuenta correcta depende de la entidad
legal y el modelo real, no solo del ID del paquete. Fuente:
[crear cuenta de Play Console](https://support.google.com/googleplay/android-developer/answer/6112435),
[información requerida](https://support.google.com/googleplay/android-developer/answer/13628312),
[tipo de cuenta](https://support.google.com/googleplay/android-developer/answer/13634885).

## Revisión del alcance financiero

MeloPego almacena datos que el usuario introduce (por ejemplo, datos bancarios,
identificación, Pago Móvil y enlaces) y permite copiarlos o compartirlos por
acción del usuario. No ofrece cuentas, banca, pagos, transferencias,
procesamiento, billetera ni consejo financiero. Esto favorece la categoría
**Productividad** y la respuesta propuesta “no proporciona funciones
financieras”, pero el titular debe confirmar que la definición de Play aplica
antes de enviar el formulario. No se promete interoperabilidad con aplicaciones
bancarias ni PayPal.Me.

## Estado de publicación

No hay cuenta de Play Console vinculada, reserva del paquete, upload key, AAB
firmado, ficha de Play ni autorización de lanzamiento. El ID y las decisiones
de producto fueron aprobados por el equipo, pero la disponibilidad debe
confirmarse en Console. Esta revisión no equivale a aprobación de Google.
