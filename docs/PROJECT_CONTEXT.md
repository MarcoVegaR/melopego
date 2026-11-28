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
| Me piden mis datos de Pago Móvil por chat | Encuentro mi tarjeta de Datos bancarios y comparto los datos de Pago Móvil desde el menú nativo. |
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
| Datos bancarios | Datos comunes y campos por modalidad. Véase la propuesta detallada abajo. |
| Otros medios de pago | Título, medio (p. ej., Zelle o PayPal), correo/teléfono/identificador, titular, información adicional y categoría opcional. |
| Dirección | Título, destinatario, dirección completa, referencia, teléfono, enlace de ubicación, instrucciones adicionales y categoría opcional. No se requiere integración inicial con mapas ni geolocalización. |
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

| Grupo | Campos propuestos |
| --- | --- |
| Comunes | Título de la tarjeta, banco, nombre del titular, tipo y número de identificación. |
| Transferencia bancaria | Número y tipo de cuenta. |
| Pago Móvil | Teléfono asociado a Pago Móvil. |
| Adicionales | Correo electrónico y categoría. |

Los campos de cada modalidad son condicionales. Por ejemplo, se podrá guardar
el Pago Móvil de un tercero sin conocer su número de cuenta. La obligatoriedad
definitiva, el catálogo de bancos y las validaciones se definirán en la
siguiente fase. Aún no hay formulario ni esquema de persistencia para esta
plantilla.

### Copiado y conservación de comprobantes

Una tarjeta de Datos bancarios podrá ofrecer **Todos los datos bancarios**,
**Solo datos de transferencia bancaria** y **Solo datos de Pago Móvil**, según
los campos registrados. Estas opciones eligen el contenido de una misma
tarjeta; el texto completo, los mensajes separados y el HTML interactivo son
modalidades técnicas de envío con su estado de definición y validación previo.

Por ejemplo, al elegir solo los datos de Pago Móvil, el texto podría verse así
(datos ficticios):

```text
Pago Móvil
Banco: Banesco (0134)
Cédula: V-12345678
Teléfono: 04120000000
```

Se mantiene la copia individual del código bancario, la identificación, el
número de cuenta, el teléfono y otros campos pertinentes. Los campos y
formatos exactos del contenido compartido siguen pendientes de aprobación.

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
**Ajustes**. El único estado disponible de Inicio es el vacío; su acción
**Crear primer registro** abre un selector independiente con seis plantillas,
en este orden: Datos bancarios, Otros medios de pago, Dirección, Datos de
facturación, Texto libre y Comprobante. Todas se muestran como «Próximamente».
Datos bancarios será la primera en habilitarse. Favoritos, búsqueda y accesos
rápidos se evaluarán para el Inicio con registros.

| Flujo | Inventario preliminar |
| --- | --- |
| Primer ingreso | Splash, inicio vacío, selector de plantilla. |
| Registro | Formularios de las cinco plantillas de tarjetas, comprobante y categoría; selector de cámara o galería. |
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
| 3 | Arquitectura | Definir el modelo físico y la primera migración SQLite según las necesidades del primer flujo. Evaluar el almacenamiento privado de imágenes antes de implementar comprobantes. |
| 4 | Producto, UX/UI y configuración técnica | Antes de sus entregas respectivas, decidir categorías predefinidas o personalizadas, filtros, ordenamiento y recientes; alcance de comprobantes; identificador y firma de distribución de Android; política de copias automáticas del SO. |

## Funcionalidades pendientes de validación técnica

- **Campos como mensajes independientes.** Investigar si los mecanismos
  autorizados del sistema operativo y de las aplicaciones receptoras permiten
  enviar varios mensajes como se espera. No se contemplan simulación de
  pulsaciones, uso indebido de accesibilidad ni control no autorizado de
  WhatsApp. No incorporar la modalidad sin validación y aprobación.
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

Realizar una sesión breve de definición funcional y UX de **Datos bancarios**
como primer incremento de negocio. Recorrer con datos ficticios cómo se crea una
tarjeta desde el inicio vacío, se recupera después de reabrir, se copia un
campo, se copia el conjunto y se abre el menú nativo para compartirlo. Revisar
también cómo se edita o elimina desde el mismo recorrido. Salir de la sesión con
bocetos sencillos, reglas de campos, ejemplos de texto compartido y criterios de
aceptación. Acordar después el esquema y la primera migración SQLite que
necesite ese incremento antes de autorizar código.
