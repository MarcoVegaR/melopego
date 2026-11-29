# MeloPego — contexto del producto

## Problema, objetivo y público

La información que las personas comparten a menudo ya existe, pero está dispersa
entre chats, notas, mensajes destacados, fotos, capturas y documentos. Cada vez
que alguien pide unos datos, la persona tiene que encontrarlos, verificar que son
los correctos y volver a la conversación para enviarlos.

MeloPego busca acortar ese recorrido: registrar, organizar, encontrar, copiar y
compartir datos frecuentes desde una app móvil. **Guárdalo una vez. Compártelo
cuando quieras.**

El producto nace en Venezuela, para público general, con Venezuela como primer
mercado y el español como idioma inicial. Debe poder adaptarse a otros mercados
sin quedar técnicamente atado a las convenciones venezolanas. La aplicación se
llama **MeloPego** y su eslogan provisional es **Tus datos, siempre a mano**.

El equipo busca aprender a desarrollar una aplicación móvil completa, desde la
concepción hasta la publicación, y construir una utilidad cotidiana con
posibilidad de publicación comercial. El desarrollo asistido por IA será
incremental y las decisiones técnicas deben ser comprensibles para el equipo.

## Decisiones y restricciones confirmadas

- La aplicación se desarrollará con Flutter y Dart. Será local y utilizable sin
  conexión: crear, consultar, editar y copiar datos no requiere red. Los datos
  deben persistir al cerrar y volver a abrir. El envío requiere conexión si la
  aplicación de destino la necesita. No se requiere backend propio, API remota,
  cuenta de usuario ni inicio de sesión.
- Android es la única plataforma soportada inicialmente. El proyecto técnico
  se llama `melopego` y se versiona en [GitHub](https://github.com/MarcoVegaR/melopego),
  con `main` como rama principal y GitHub Actions para CI.
- La base técnica usa Feature-first simplificada, estado nativo de Flutter,
  GoRouter, SQLite mediante `sqflite` y Material Design 3 con tema claro Violet
  inspirado en shadcn/ui. Consulta [la línea base técnica](PROJECT_BASELINE.md)
  para ver cómo se aplican estas decisiones.
- La unidad conceptual es la **tarjeta**, identificada por título y tipo. Puede
  contener datos propios o de terceros. Hay tres familias: información con
  campos predefinidos, texto libre y comprobantes con imagen y metadatos.
  El tipo indica qué contiene una tarjeta y la categoría sirve para organizarla.
  Ejemplo: tipo «Datos bancarios», categoría «Familia», título «Cuenta de mamá».
  Eliminar una categoría no debe eliminar sus tarjetas ni sus comprobantes.
- Copiar un campo, copiar la tarjeta completa y compartir son acciones
  distintas. La copia completa es texto formateado; el título interno y la
  categoría pueden omitirse. El uso del menú nativo permite elegir WhatsApp,
  Telegram, correo u otra aplicación compatible. Los comprobantes se comparten
  como imagen. Toda acción de compartir requiere intervención explícita.
- Los códigos bancarios, teléfonos, identificaciones y números de cuenta son
  datos textuales: deben conservar sus ceros iniciales cuando corresponda.
- Se usarán almacenamiento privado y permisos limitados al propósito. No se
  deben registrar datos personales en logs, transmitirlos a servicios externos
  por defecto ni pedir acceso general al almacenamiento si hay una alternativa
  más limitada. La app no admite contraseñas, PIN, códigos de autenticación,
  credenciales ni códigos de seguridad de tarjetas.
- Se debe comunicar el riesgo de perder los datos al desinstalar, perder el
  dispositivo o borrar los datos locales. La política de copias automáticas del
  sistema sigue pendiente.
- El primer ingreso no exige un tutorial ni un onboarding obligatorio. El
  estado vacío del inicio debe orientar al usuario. La UX debe ser intuitiva,
  rápida, simple, moderna, consistente y accesible, y facilitar el uso con una
  mano cuando sea posible.

## Casos de uso

| Situación | Resultado esperado |
| --- | --- |
| Me piden mis datos de Pago Móvil por chat | Comparto todos los datos registrados en mi tarjeta bancaria desde el menú nativo. El destinatario usa los que necesita para Pago Móvil. |
| Voy a pagarle a un familiar, proveedor o comercio | Abro su tarjeta y copio los campos necesarios uno por uno para pegarlos en mi app bancaria. |
| Un comercio me pide una dirección de entrega | Copio o comparto una dirección ya registrada. |
| Un comercio me pide datos de facturación | Comparto nombre o razón social, identificación, dirección fiscal y los demás datos registrados. |
| Necesito demostrar un pago anterior | Localizo el comprobante por sus metadatos, reviso la imagen y la comparto. |
| Vuelvo a enviar un horario, instrucción o enlace | Copio o comparto un texto que guardé previamente. |

## Alcance preliminar del MVP

Estas son las prioridades de partida. El equipo puede ajustarlas durante la
definición funcional.

| Prioridad | Funcionalidades |
| --- | --- |
| Imprescindible | Crear, editar y eliminar tarjetas; persistirlas localmente; copiar el texto completo o campos individuales; compartir mediante el menú nativo. Plantillas: datos bancarios, dirección y texto libre. |
| Alta | Plantillas de otros medios de pago y facturación. Registrar comprobantes desde galería o cámara, conservar imágenes y metadatos, verlos y compartir sus imágenes. Favoritos, búsqueda y categorías. |

Para la organización también se contemplan filtros, ordenamiento y acceso a
información reciente; aún no se ha definido su entrega. En comprobantes, la
búsqueda se apoya en los datos registrados, como concepto, fecha, categoría,
monto, destinatario y referencia, cuando estén disponibles.

### Plantillas propuestas

Son un inventario de campos para discutir; no constituyen un modelo de base de
datos ni un contrato de formularios.

| Plantilla | Campos propuestos |
| --- | --- |
| Datos bancarios | Plantilla disponible. Véanse los campos y reglas abajo. |
| Otros medios de pago | Título, medio (p. ej., Zelle o PayPal), correo/teléfono/identificador, titular, información adicional y categoría opcional. |
| Dirección | Plantilla disponible. Dirección escrita o enlace, con alias, referencia y datos de contacto opcionales. |
| Facturación | Título, nombre o razón social, RIF o identificación, dirección fiscal, teléfono, correo y categoría opcional. |
| Texto libre | Título, contenido y categoría opcional. |
| Comprobante | Imagen, concepto o título, fecha sugerida y editable; categoría, monto, destinatario, referencia y observaciones opcionales; moneda si hay monto; fecha de creación automática. |
| Categoría | Nombre; icono y color como propuestas opcionales. |

El registro de un comprobante debe ser rápido. El concepto ayuda a localizarlo
sin OCR; los campos opcionales no deben bloquear el guardado.

### Datos bancarios

Una tarjeta, propia o de terceros, puede contener datos para transferencias,
para Pago Móvil o para ambas modalidades. Los datos comunes se registran una
sola vez.

| Grupo | Campos de esta fase |
| --- | --- |
| Obligatorios | Banco del catálogo local, tipo y número de documento. |
| Condicionales | Teléfono de Pago Móvil o número de cuenta; se admiten ambos y todo valor ingresado se valida. |
| Opcionales | Nombre del titular, tipo de cuenta (solo con cuenta) y alias. Sin alias, se usa el banco y, si existe, el titular. |

Se puede guardar el Pago Móvil de un tercero sin conocer su número de cuenta.
Correo electrónico y categorías quedan fuera de esta fase. Véanse el
[catálogo y las reglas adoptadas](VENEZUELAN_BANKING_RULES.md).

### Copiado y uso compartido de datos bancarios

Cada campo registrado ofrece **Copiar** y **Compartir**. Compartir un campo
abre el menú nativo Android con solo su valor normalizado; cada acción requiere
un toque explícito. **Copiar todo** y **Compartir todo** usan el mismo texto
etiquetado, con todos los campos registrados y sin selector de modalidades.
Compartir todo envía un solo `ACTION_SEND` y el receptor decide cómo
interpretarlo. La estrategia automática de múltiples mensajes fue descartada.
El formato completo es provisional hasta probarlo en BDVApp, BanescoMóvil y
BNC APP; véase la [matriz de compatibilidad](BANK_CLIPBOARD_COMPATIBILITY.md)
y el [registro de la prueba de WhatsApp](WHATSAPP_SHARING.md).

Ejemplo del texto para una tarjeta con datos de Pago Móvil (datos ficticios):

```text
Banco: Banesco (0134)
Cédula: V-12345678
Teléfono: 04120000000
```

Cada fila copia o comparte su propio valor normalizado, sin alterar la tarjeta.
El detalle y el listado reutilizan el mismo formateador para copiar o compartir
todo. Los formatos bancarios y las pruebas pendientes están en
[compatibilidad de portapapeles](BANK_CLIPBOARD_COMPATIBILITY.md).

### Dirección

Puede guardarse una dirección escrita, un enlace HTTP(S) con host válido, o
ambos. Cualquier enlace proporcionado se valida localmente. Dirección y punto
de referencia conservan sus saltos de línea internos. Alias, referencia,
nombre de contacto y teléfono son opcionales. El teléfono admite números fijos,
móviles e internacionales; se quitan separadores visuales y se conservan `+`
y los ceros iniciales.

El título es el alias, la primera línea de la dirección o **Ubicación guardada**
si solo hay enlace. Cada campo de Detalle copia o comparte su valor. Las
acciones completas generan texto en el orden **Dirección**, **Referencia**,
**Ubicación**, **Contacto** y **Teléfono**, omitiendo los campos vacíos y el
alias. **Abrir ubicación** entrega el enlace a una aplicación externa por
acción explícita. MeloPego no consulta el enlace ni verifica su destino.

### Conservación de comprobantes

Una captura bancaria existente entra por la galería, igual que cualquier otra
imagen. Si se borra la imagen original de la galería, el comprobante guardado
debe seguir disponible. Eliminar el comprobante debe gestionar su archivo
asociado sin tocar el original. La propuesta es copiar la imagen a un directorio
privado persistente y guardar en la base local los metadatos y una referencia
relativa al archivo. Se evita usar BLOB en SQLite, depender de la ruta de la
galería o usar caché o temporales como ubicación definitiva. Si se optimizan
imágenes, deben conservar su legibilidad.

## Experiencia y diseño

La base visual usa superficies claras, bordes discretos y violeta como acento.
Los mockups son referencias; cualquier discrepancia con requisitos confirmados
debe resolverse antes de implementar. El equipo proporcionó el icono de
MeloPego para el lanzador de Android.

La navegación inferior tiene **Inicio**, **Tarjetas**, **Comprobantes** y
**Ajustes**. Inicio muestra **Mis registros** con las tarjetas ordenadas de la
más nueva a la más antigua por fecha de creación. Los empates se resuelven por
tipo y, dentro de cada tipo, por ID descendente. Editar no cambia el orden.
Cada tarjeta abre su detalle y ofrece **Copiar todo** y **Compartir todo**. La vista muestra
información para identificar el registro, sin exponer documento, teléfono ni
cuenta. **Nuevo registro** abre el selector existente; sin tarjetas, se conserva
el estado vacío con **Crear primer registro**. La lectura inicial muestra un
indicador mientras está pendiente y ofrece reintentar si falla.

El selector tiene seis plantillas,
en este orden: Datos bancarios, Otros medios de pago, Dirección, Datos de
facturación, Texto libre y Comprobante. Datos bancarios y Dirección están
disponibles; las otras cuatro se muestran como «Próximamente». Inicio y
Tarjetas combinan ambos tipos en la misma lista; la identidad incluye el
tipo y el ID. El listado de tarjetas ofrece
consulta de detalle, edición y eliminación. Favoritos y búsqueda general
quedan para una fase posterior.

| Flujo | Inventario preliminar |
| --- | --- |
| Primer ingreso | Splash, inicio vacío, selector de plantilla. |
| Registro | Formularios de las cinco plantillas de tarjetas, comprobante y categoría; selector de cámara o galería. |
| Consulta | Inicio con datos, listas y detalles de tarjetas y comprobantes, visor ampliado de imagen. |
| Uso | Copia/compartir por campo, copia/compartir completo, confirmación de copiado y menú nativo del sistema. |
| Organización | Resultados de búsqueda, filtros y ordenamiento, menú de acciones, confirmación de eliminación, administración de categorías. |
| Configuración | Configuración general, apariencia, almacenamiento, privacidad y acerca de la aplicación. |

El inventario incluye estados y componentes. Inicio vacío y con datos pueden
ser dos estados de una vista; crear y editar pueden compartir formularios; los
selectores pueden ser diálogos u hojas inferiores.

## Decisiones pendientes, en orden recomendado

| Orden | Área | Decisión |
| --- | --- | --- |
| 1 | Producto | Definir cómo mantener el catálogo local y revisar los resultados reales de compatibilidad bancaria. |
| 2 | UX/UI | Revisar las acciones individuales de copiar y compartir sobre la tarjeta. |
| 3 | Arquitectura | Evaluar el almacenamiento privado de imágenes antes de implementar comprobantes. |
| 4 | Producto, UX/UI y configuración técnica | Antes de sus entregas respectivas, decidir categorías predefinidas o personalizadas, filtros, ordenamiento y recientes; alcance de comprobantes; identificador y firma de distribución de Android; política de copias automáticas del SO. |

## Funcionalidades pendientes de validación técnica

- **Reconocimiento del texto completo por bancos.** El formato se basa en
  información pública, pero aún debe comprobarse en BDVApp, BanescoMóvil y
  BNC APP sin completar transacciones.
- **Tarjeta HTML autónoma.** Evaluar en Android e iOS si el receptor puede abrir
  un archivo local, sin servidor ni MeloPego, y copiar campos con sus botones.
  Los visores, navegadores y mensajería pueden bloquear JavaScript o el acceso
  al portapapeles. No implementar hasta que el equipo confirme la viabilidad.

## Riesgos e incertidumbres técnicas

| Riesgo | Qué validar cuando corresponda |
| --- | --- |
| El menú nativo delega la entrega a otra aplicación. | Probar cómo se recibe texto y cómo se adjuntan imágenes en destinos habituales; abrir el menú no implica que el envío se haya completado. |
| Cámara y galería difieren por sistema y versión; un archivo devuelto puede ser temporal. | Comprobar permisos mínimos, cancelación, persistencia de la copia al reiniciar y accesibilidad después de borrar el original. |
| La copia de la imagen y la escritura de sus metadatos pueden fallar por separado. | Diseñar altas y borrados que no dejen registros sin imagen ni archivos huérfanos. Considerar interrupciones, falta de espacio y legibilidad. |
| Los datos personales pueden salir del espacio privado al copiar, compartir o mediante los respaldos del SO. | Revisar contenido compartido, comportamiento del portapapeles y alcance real de las copias del sistema; evitar logs con datos personales. |
| Los mecanismos del sistema pueden variar según la versión de Android; iOS podría diferir si se incorpora en el futuro. | Validar las integraciones en Android. La presencia de carpetas de otras plataformas no implica soporte. |

## Fuera del alcance inicial

- Cuentas, inicio de sesión, backend propio, API remota, sincronización,
  almacenamiento en la nube gestionado por el equipo, tarjetas web alojadas y
  sistemas avanzados de respaldo y restauración.
- Billetera, banca, integraciones bancarias, ejecución de pagos, contabilidad,
  gestión de gastos, administración financiera, mensajería y gestión documental
  empresarial.
- Gestión de contraseñas, bloqueo biométrico obligatorio, OCR, inteligencia
  artificial dentro de la aplicación y captura automática de pantallas de otras
  apps.
- Widgets en la pantalla de inicio del dispositivo, suscripciones, publicidad,
  analítica remota y notificaciones push.

## Siguiente etapa recomendada

Completar con datos ficticios la matriz de reconocimiento de
[formatos bancarios](BANK_CLIPBOARD_COMPATIBILITY.md) en BDVApp, BanescoMóvil
y BNC APP. Mantener compartir mensajes como operaciones independientes y
explícitas del usuario.
