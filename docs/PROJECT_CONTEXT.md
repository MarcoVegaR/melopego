# Melopego — contexto del producto

## Problema, objetivo y público

La información que las personas comparten a menudo ya existe, pero está dispersa
entre chats, notas, mensajes destacados, fotos, capturas y documentos. Cada vez
que alguien pide unos datos, la persona tiene que encontrarlos, verificar que son
los correctos y volver a la conversación para enviarlos.

Melopego busca acortar ese recorrido: registrar, organizar, encontrar, copiar y
compartir datos frecuentes desde una app móvil. **Guárdalo una vez. Compártelo
cuando quieras.**

El producto nace en Venezuela, para público general, con Venezuela como primer
mercado y el español como idioma inicial. Debe poder adaptarse a otros mercados
sin quedar técnicamente atado a las convenciones venezolanas. La aplicación se
llama **Melopego** y su eslogan provisional es **Tus datos, siempre a mano**.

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
- La unidad conceptual es la **tarjeta**, identificada por título y tipo. Puede
  contener datos propios o de terceros. Hay tres familias: información con
  campos predefinidos, texto libre y comprobantes con imagen y metadatos.
  El tipo indica qué contiene una tarjeta y la categoría sirve para organizarla.
  Ejemplo: tipo «Pago Móvil», categoría «Familia», título «Pago Móvil de mamá».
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
| Me piden mis datos de Pago Móvil por chat | Encuentro mi tarjeta y comparto los datos desde el menú nativo. |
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
| Imprescindible | Crear, editar y eliminar tarjetas; persistirlas localmente; copiar el texto completo o campos individuales; compartir mediante el menú nativo. Plantillas: Pago Móvil, cuenta bancaria, dirección y texto libre. |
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
| Pago Móvil | Título, banco (desde catálogo local), tipo y número de identificación, teléfono; titular y categoría opcionales. |
| Cuenta bancaria | Título, banco, tipo y número de cuenta, titular, tipo y número de identificación; correo y categoría opcionales. |
| Otros medios de pago | Título, medio (p. ej., Zelle o PayPal), correo/teléfono/identificador, titular, información adicional y categoría opcional. |
| Dirección | Título, destinatario, dirección completa, referencia, teléfono, enlace de ubicación, instrucciones adicionales y categoría opcional. No se requiere integración inicial con mapas ni geolocalización. |
| Facturación | Título, nombre o razón social, RIF o identificación, dirección fiscal, teléfono, correo y categoría opcional. |
| Texto libre | Título, contenido y categoría opcional. |
| Comprobante | Imagen, concepto o título, fecha sugerida y editable; categoría, monto, destinatario, referencia y observaciones opcionales; moneda si hay monto; fecha de creación automática. |
| Categoría | Nombre; icono y color como propuestas opcionales. |

El registro de un comprobante debe ser rápido. El concepto ayuda a localizarlo
sin OCR; los campos opcionales no deben bloquear el guardado.

### Copiado y conservación de comprobantes

El formato de texto se definirá con ejemplos. Una tarjeta de Pago Móvil podría
compartirse así:

```text
Pago Móvil
Banco: Banesco (0134)
Cédula: V-12345678
Teléfono: 04120000000
```

También se prevé poder copiar solo la identificación, el teléfono, el número de
cuenta o el código del banco. Los campos y formatos exactos por plantilla están
pendientes de aprobación.

Una captura bancaria existente entra por la galería, igual que cualquier otra
imagen. Si se borra la imagen original de la galería, el comprobante guardado
debe seguir disponible. Eliminar el comprobante debe gestionar su archivo
asociado sin tocar el original. La propuesta es copiar la imagen a un directorio
privado persistente y guardar en la base local los metadatos y una referencia
relativa al archivo. Se evita usar BLOB en SQLite, depender de la ruta de la
galería o usar caché o temporales como ubicación definitiva. Si se optimizan
imágenes, deben conservar su legibilidad.

## Propuestas de experiencia y diseño

Material Design 3 es la referencia propuesta. La identidad preliminar usa
azules, turquesa y fondos claros. Los mockups son referencias; cualquier
discrepancia con requisitos confirmados debe resolverse antes de implementar.

Se propone navegación inferior con **Inicio**, **Tarjetas**, **Comprobantes** y
**Configuración**, más una acción destacada para crear un registro. El inicio
priorizaría favoritos, búsqueda y accesos rápidos. La navegación final y la
identidad visual se definirán con el equipo.

| Flujo | Inventario preliminar |
| --- | --- |
| Primer ingreso | Splash, inicio vacío, selector de plantilla. |
| Registro | Formularios de las seis plantillas de tarjetas, comprobante y categoría; selector de cámara o galería. |
| Consulta | Inicio con datos, listas y detalles de tarjetas y comprobantes, visor ampliado de imagen. |
| Uso | Menú de modalidades de compartir, confirmación de copiado y menú nativo del sistema. |
| Organización | Resultados de búsqueda, filtros y ordenamiento, menú de acciones, confirmación de eliminación, administración de categorías. |
| Configuración | Configuración general, apariencia, almacenamiento, privacidad y acerca de la aplicación. |

El inventario incluye estados y componentes. Inicio vacío y con datos pueden
ser dos estados de una vista; crear y editar pueden compartir formularios; los
selectores pueden ser diálogos u hojas inferiores.

## Decisiones pendientes, en orden recomendado

| Orden | Área | Decisión |
| --- | --- | --- |
| 1 | Producto | Elegir el primer flujo completo y sus criterios de aceptación. Acordar campos, obligatoriedad, validaciones, formato de copiado y qué datos se comparten para la primera plantilla. Definir cómo mantener el catálogo local de bancos cuando corresponda. |
| 2 | UX/UI | Validar el recorrido desde el inicio vacío hasta crear, localizar, copiar y compartir una tarjeta. Decidir acciones principales, confirmaciones, navegación inicial y cómo probar el flujo con el equipo. |
| 3 | Configuración técnica | Acordar la base compartida de Flutter/Dart, el entorno Android y el dispositivo o emulador de prueba, y cómo versionar el proyecto. Android es la plataforma inicial propuesta; la compatibilidad con iOS se verificará cuando corresponda. |
| 4 | Arquitectura | Elegir persistencia local (SQLite es candidata), librerías, modelo físico, gestión de estado, patrón y estructura de directorios según las necesidades del primer flujo. Evaluar el almacenamiento privado de imágenes antes de implementar comprobantes. |
| 5 | Producto, UX/UI y configuración técnica | Antes de sus entregas respectivas, decidir categorías predefinidas o personalizadas, filtros, ordenamiento y recientes; alcance de comprobantes; identidad visual; identificadores y firma de distribución; política de copias automáticas del SO. |

## Funcionalidades pendientes de validación técnica

- **Campos como mensajes independientes.** Investigar si los mecanismos
  autorizados del sistema operativo y de las aplicaciones receptoras permiten
  enviar varios mensajes como se espera. No se contemplan simulación de
  pulsaciones, uso indebido de accesibilidad ni control no autorizado de
  WhatsApp. No incorporar la modalidad sin validación y aprobación.
- **Tarjeta HTML autónoma.** Evaluar en Android e iOS si el receptor puede abrir
  un archivo local, sin servidor ni Melopego, y copiar campos con sus botones.
  Los visores, navegadores y mensajería pueden bloquear JavaScript o el acceso
  al portapapeles. No implementar hasta que el equipo confirme la viabilidad.

## Riesgos e incertidumbres técnicas

| Riesgo | Qué validar cuando corresponda |
| --- | --- |
| El menú nativo delega la entrega a otra aplicación. | Probar cómo se recibe texto y cómo se adjuntan imágenes en destinos habituales; abrir el menú no implica que el envío se haya completado. |
| Cámara y galería difieren por sistema y versión; un archivo devuelto puede ser temporal. | Comprobar permisos mínimos, cancelación, persistencia de la copia al reiniciar y accesibilidad después de borrar el original. |
| La copia de la imagen y la escritura de sus metadatos pueden fallar por separado. | Diseñar altas y borrados que no dejen registros sin imagen ni archivos huérfanos. Considerar interrupciones, falta de espacio y legibilidad. |
| Los datos personales pueden salir del espacio privado al copiar, compartir o mediante los respaldos del SO. | Revisar contenido compartido, comportamiento del portapapeles y alcance real de las copias del sistema; evitar logs con datos personales. |
| Android e iOS pueden comportarse de forma distinta. | Validar integraciones móviles en cada plataforma en su etapa; la presencia de carpetas de plataforma no confirma compatibilidad funcional. |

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

## Punto de partida del proyecto

La inspección inicial encontró la plantilla del contador en `lib/main.dart` y su
prueba en `test/widget_test.dart`, sin funcionalidad de Melopego. Existen carpetas
para Android, iOS, Linux, macOS, Windows y web. El SDK local registra Flutter
3.50.1 estable y Dart 3.14.0. `pubspec.yaml` exige Dart `^3.14.0` y declara
`material_ui` como parte de la plantilla del SDK instalado. El nombre técnico
actual es `melopego` y los identificadores de Android e iOS son de ejemplo
(`com.example.melopego`). No se detectó un repositorio Git en el directorio ni
en sus padres. No se ejecutaron análisis estático, compilaciones ni pruebas
durante la inspección.

## Siguiente etapa recomendada

Realizar una sesión breve de definición funcional y UX de **Pago Móvil** como
primer incremento propuesto. Recorrer con datos ficticios cómo se crea una
tarjeta desde el inicio vacío, se recupera después de reabrir, se copia un
campo, se copia el conjunto y se abre el menú nativo para compartirlo. Revisar
también cómo se edita o elimina desde el mismo recorrido. Salir de la sesión con
bocetos sencillos, reglas de campos, ejemplos de texto compartido y criterios de
aceptación. Acordar después la configuración técnica y la persistencia
necesarias para ese incremento antes de autorizar código.
