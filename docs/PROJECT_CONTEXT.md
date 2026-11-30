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
   distintas. La copia completa es texto formateado; los metadatos de categoría
   y favorito nunca se incluyen. El uso del menú nativo permite elegir WhatsApp,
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
  dispositivo o borrar los datos locales. Android excluye los datos locales de
  las copias automáticas y transferencias del sistema; la persona puede crear y
  restaurar respaldos cifrados desde Ajustes.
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

La Fase 10 incorpora búsqueda y filtros para registros. El ordenamiento manual
y los accesos recientes siguen pendientes. En documentos, la búsqueda se apoya
en los datos registrados, como concepto, fecha, categoría, monto, destinatario
y referencia, cuando estén disponibles.

### Plantillas disponibles y reservadas

Los campos de las tarjetas disponibles se detallan abajo. Documentos y
Categorías están implementados según el alcance confirmado.

| Plantilla | Campos propuestos |
| --- | --- |
| Datos bancarios | Plantilla disponible. Véanse los campos y reglas abajo. |
| Otros medios de pago | Plantilla disponible. Zelle, Binance Pay, PayPal u Otro, cada uno con sus campos de recepción. |
| Dirección | Plantilla disponible. Dirección escrita o enlace, con alias, referencia y datos de contacto opcionales. |
| Datos de facturación | Plantilla disponible. Nombre o razón social y documento, con datos de contacto y alias opcionales. |
| Texto libre | Plantilla disponible. Contenido y alias opcional. |
| Documentos | Comprobante de pago (imágenes o PDF, concepto, fecha editable, monto opcional con USD/VES, destinatario, referencia y observaciones) y Documento personal (imágenes o PDF). Ambos admiten categoría y favorito. |
| Categoría | Nombre; icono y color siguen fuera del alcance. |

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
El correo electrónico queda fuera de los datos bancarios. Véanse el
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

### Datos de facturación

Se exige nombre o razón social, tipo de documento y número. Los tipos son
**Cédula de identidad**, **RIF**, **Pasaporte** y **Otro documento**. Una
cédula admite números con prefijo `V` o `E` opcional; el RIF requiere letra y
dígitos. Se conservan ceros iniciales; pasaporte y otro conservan las letras,
números y signos que sean parte del documento. El RIF se guarda como texto con
su prefijo, independientemente de que coincida con el de una cédula.

Dirección fiscal multilínea, teléfono flexible como en Dirección, correo
electrónico con comprobación sintáctica y alias son opcionales. Sin alias,
el título es el nombre. Copiar o compartir un documento usa el valor completo
con prefijo cuando corresponde. El texto completo etiqueta cada dato,
omite campos vacíos y no contiene el alias:

```text
Nombre o razón social: Empresa de Ejemplo, C.A.
RIF: J-000000000
Dirección fiscal: Av. principal, edificio Norte, Caracas.
Teléfono: 02120000000
Correo: facturacion@example.com
```

La [Providencia del SENIAT SNAT/2026/00080, Gaceta Oficial 43.435 (copia de la publicación)](https://www.asocav.org/index.php/centro-de-documentacion/gacetas-oficiales?download=63%3Agaceta-oficial-n-43-435-12-08-2026-reforma-integral-de-la-normativa-del-rif-y-derogacion-de-la-regulacion-de-homologacion-de-proveedores-de-sistemas-informaticos-de-facturacion&start=20)
distingue el RIF como identificación fiscal y remite sus especificaciones a los
medios electrónicos del SENIAT. El acceso directo al formulario público de
consulta devolvió 403 durante la revisión. MeloPego no comprueba longitud o
dígito de control, no consulta el registro y no emite facturas.

### Texto libre

El contenido es obligatorio y se rechaza si contiene solo espacios o saltos.
Se guarda tal como se introduce, incluidos espacios exteriores, saltos de
línea, acentos, enlaces y emojis. El alias es opcional; sin él se usa una
versión breve de la primera línea significativa. Copiar y Compartir usan
solo el contenido, sin etiquetas ni alias, desde Detalle y los listados.

### Otros medios de pago

Cada tarjeta corresponde a un medio. Alias y titular son opcionales; se
permiten varias tarjetas del mismo medio. Sin alias se usa el medio y el
titular o un identificador abreviado. Durante la edición, cambiar de medio
requiere confirmar el descarte de los identificadores anteriores cuando existen.

| Medio | Campos y validación local |
| --- | --- |
| Zelle | Correo asociado o móvil de EE. UU., o ambos. El móvil admite diez dígitos o `+1` seguido de diez dígitos; se guarda con `+1`. El formato no confirma el país, la clase de línea ni su asociación a Zelle. |
| Binance Pay | Binance ID (UID), correo asociado o teléfono asociado; se admite más de uno. El UID se guarda como texto de dígitos, sin límite de longitud impuesto. |
| PayPal | Correo asociado, teléfono asociado o enlace PayPal.Me; se admite más de uno. El enlace debe ser HTTPS, con host exacto `paypal.me` y usuario alfanumérico; se conservan parámetros válidos y se abre externamente solo por acción del usuario. |
| Otro | Nombre del servicio e información para recibir el pago, en texto multilínea. El formulario indica qué datos no deben incluirse. |

Se reutilizan la comprobación de correo y el teléfono flexible donde aplica.
Las acciones individuales usan solo el valor seleccionado. El texto completo
empieza por `Medio de pago: …`, incluye titular e identificadores registrados
y omite alias y campos vacíos. En Otro, el valor multilínea va debajo de
`Datos de pago:`. MeloPego no verifica cuentas, ejecuta transacciones ni
emplea APIs financieras; no pide credenciales, PIN, códigos ni claves.

Fuentes: [Zelle: correo o móvil de EE. UU. asociado](https://www.zelle.com/faq/how-can-i-use-zelle),
[Zelle: datos de recepción sin números de cuenta](https://www.zelle.com/faq/disbursements),
[Binance: datos para recibir mediante Binance Pay](https://www.binance.com/en/support/faq/detail/c92c2a2daf5a457cb1adc08c4ad8315c),
[retirada gradual de Pay ID](https://www.binance.com/en/support/announcement/detail/30b04a8d8c7b4d51a974c6ba094f2f92),
[dónde encontrar el UID](https://www.binance.com/en-GB/support/faq/how-to-find-my-user-id-buid-on-binance-com-e23f61cafb5a4307bfb32506bd39f89d),
[ejemplos oficiales de UID numérico](https://developers.binance.com/docs/pay/rest-api/Get-Pay-Trade-History),
[PayPal.Me](https://www.paypal.com/us/cshelp/article/paypalme-frequently-asked-questions-help432)
y [correo o móvil como destinatario en PayPal](https://www.paypal.com/us/digital-wallet/send-receive-money).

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

La navegación inferior tiene **Inicio**, **Tarjetas**, **Documentos** y
**Ajustes**. Inicio muestra **Mis registros** con las tarjetas ordenadas de la
más nueva a la más antigua por fecha de creación y separa **Favoritos** en
primer lugar. Cada registro aparece una sola vez; solo se muestran secciones
con registros. Tarjetas conserva un listado cronológico único. Los empates se
resuelven por tipo y, dentro de cada tipo, por ID descendente. Editar no cambia
el orden.
Cada tarjeta abre su detalle y ofrece acciones rápidas de copia y envío. La
vista omite documentos, teléfonos y números de cuenta de las tarjetas
estructuradas; el fragmento de Texto libre proviene del contenido registrado.
**Nuevo registro** abre el selector existente; sin tarjetas, se conserva
el estado vacío con **Crear primer registro**. La lectura inicial muestra un
indicador mientras está pendiente y ofrece reintentar si falla.

El selector tiene seis plantillas,
en este orden: Datos bancarios, Otros medios de pago, Dirección, Datos de
facturación, Texto libre y Documentos. Todas están disponibles. Documentos es
una plantilla con los subtipos Comprobante de pago y Documento personal. Inicio y
Tarjetas combinan los tipos guardados en la misma lista; la identidad incluye el
tipo y el ID. El listado de tarjetas ofrece
consulta de detalle, edición y eliminación.

### Búsqueda y filtros

Inicio y Tarjetas tienen un campo **Buscar registros** y filtros independientes
durante la sesión. Las palabras se combinan con AND: pueden coincidir en campos
distintos y en cualquier orden. Las consultas se comparan sin distinguir
mayúsculas ni acentos de las vocales. En documentos y teléfonos se admiten
separadores visuales; se conservan ceros iniciales, signos significativos y
los valores originales. No se buscan IDs internos ni fechas del sistema.

| Plantilla | Campos buscables, además de alias, título, plantilla y categoría |
| --- | --- |
| Datos bancarios | Banco y código, titular, tipo y número de documento, teléfono, cuenta, tipo de cuenta y modalidades disponibles. |
| Dirección | Dirección completa, referencia, enlace, contacto y teléfono. |
| Facturación | Nombre o razón social, tipo y número de documento, dirección fiscal, teléfono y correo. |
| Texto libre | Contenido completo, incluidos párrafos que no aparecen en el resumen. |
| Otros medios de pago | Nombre del medio, titular y valores aplicables: correo, teléfono, Binance ID, enlace PayPal.Me o datos del medio personalizado. |

El panel conserva sus cambios como borrador hasta **Aplicar filtros**. Los
filtros de plantilla, categoría (incluido **Sin categoría**) y **Solo favoritos**
se intersectan con el texto. Se puede quitar cada filtro desde su etiqueta.
Limpiar texto conserva los filtros y limpiar filtros conserva el texto. Si se
elimina una categoría seleccionada vuelve a **Todas las categorías** sin tocar
los demás criterios. Las ediciones actualizan las coincidencias.

Con criterios activos ambos destinos muestran un único listado cronológico con
el conteo y las acciones habituales. Sin criterios, Inicio recupera Favoritos y
Mis registros y Tarjetas conserva su listado. El estado sin coincidencias
permite limpiar todos los criterios; la carga, el error de lectura y una base
vacía tienen sus estados propios. La búsqueda no amplía los datos sensibles
mostrados en resúmenes, no se guarda ni se envía a servicios.
En Inicio, **Nuevo registro** reaparece al cerrar el teclado para que el
conteo y los resultados queden libres mientras se escribe.

### Organización: categorías y favoritos

La **plantilla** determina los campos; la **categoría** agrupa registros de
cualquier plantilla, y el **favorito** prioriza un registro en Inicio. La
estrella se puede activar o quitar desde Inicio, Tarjetas y Detalle, sin
duplicar el registro. Los registros nuevos y migrados empiezan sin favoritos.

En **Ajustes → Categorías** se pueden crear, editar y eliminar categorías
personalizadas. El nombre es obligatorio y admite hasta 50 caracteres visibles.
Se quitan los espacios exteriores y se compara sin distinguir mayúsculas de
minúsculas, incluidos nombres acentuados; se conserva la escritura elegida.
La lista se ordena por nombre normalizado y muestra el número real de registros
asociados. No se crean categorías predeterminadas.

Un registro admite una categoría opcional. Se puede seleccionar o crear una
categoría desde cualquier formulario conservando lo ingresado, o usar
**Cambiar categoría** en el menú de Detalle. **Sin categoría** quita la
asociación. Eliminar una categoría requiere confirmación y conserva sus
registros, sus datos y sus favoritos. Inicio y Tarjetas muestran una etiqueta
discreta solo cuando hay categoría; Detalle separa la organización de los
campos compartibles.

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
| 3 | UX/UI | Definir el alcance de ordenamiento manual y accesos recientes. |
| 4 | Configuración técnica | Aprobar el identificador definitivo y la firma de distribución Android antes de publicar. |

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
| Los datos personales pueden salir del espacio privado al copiar, compartir o exportar un respaldo. | Revisar el contenido de lo compartido; el respaldo usa contraseña, cifrado autenticado y una acción explícita. Android excluye datos privados del respaldo automático. |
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

## Estado de fases y siguiente etapa

La Fase 13 está cerrada técnicamente con **GO CONDICIONADO**. El equipo autorizó
el inicio de Fase 14 el 30 de noviembre de 2026. La preparación de producción
no equivale a una autorización para distribuir. Las condiciones físicas de
QA13 y el riesgo P2 de respaldos cercanos al límite siguen documentados en
[QA Fase 13](PHASE_13_QA.md) y [límites de respaldo](BACKUP_RESTORE.md).

La hoja de ruta y el estado de cada hito están en
[`ROADMAP.md`](ROADMAP.md). Los entregables y decisiones de publicación están
en [`release/`](release/README.md). No se ha creado una ficha de Play Console,
no se ha configurado una clave real ni se ha enviado un AAB.

El equipo aprobó `com.caracoders.melopego` como identificador Android de
MeloPego; la disponibilidad/reserva debe confirmarse en Play Console.
`com.example.melopego` es una identidad de instalación distinta: conservarla y
sus datos del perfil QA 12. La copia de
seguridad portátil no codifica el package ID. Se comprobó la restauración de un
respaldo ficticio entre ambos IDs en el AVD dedicado de Fase 14: integridad
SQLite correcta, sin errores de claves foráneas y con el registro esperado.
Esta prueba no autoriza migrar ni modificar el perfil QA 12.

Completar con datos ficticios la matriz de reconocimiento de
[formatos bancarios](BANK_CLIPBOARD_COMPATIBILITY.md) solo si se anuncia esa
compatibilidad. Mantener compartir mensajes como operaciones independientes y
explícitas del usuario.
