# Línea base técnica de MeloPego

## Estructura y estado

```text
lib/
  main.dart                       Punto de entrada
  app/                            Aplicación, rutas y tema
  core/
    database/                     Apertura y versión del esquema SQLite
    validation/                   Validaciones de contacto compartidas
    widgets/                      Estado vacío y acciones de texto compartidas
  features/
    home/presentation/
    addresses/{data,domain,presentation}/
    cards/{data,domain,presentation}/
    billing/{domain,presentation}/
    texts/{domain,presentation}/
    payments/{domain,presentation}/
    categories/{data,domain,presentation}/
    records/{data,domain,presentation}/
    receipts/presentation/
    settings/presentation/
test/                             Widget tests
integration_test/                 Navegación y SQLite en Android
android/                          Proyecto Android y Gradle Wrapper
.github/workflows/                CI
```

Feature-first agrupa el código que cambia por la misma razón. Cuando una
funcionalidad necesite persistencia propia, puede incorporar su acceso a datos
dentro de su carpeta y usar la apertura compartida. Datos bancarios agrupa el
catálogo y reglas en `domain`, consultas en `data` y pantallas en `presentation`.
`BankCardsStore` y `AddressCardsStore` usan `ChangeNotifier`, se pasan al router
y actualizan su lista tras cada escritura. `AdditionalCardsStore` aplica el
mismo patrón a las tres tablas nuevas, con mapeo explícito de columnas y
modelos separados para sus reglas y formatos. `SavedRecordsContent` combina las
lecturas para Inicio y Tarjetas, distingue fallas de un listado vacío y ofrece
reintento. `SavedRecord` conserva el tipo y el ID como identidad combinada.
El formulario mantiene su estado local. La pestaña activa se deriva de la ruta.
`OrganizationStore` guarda categorías y actualiza metadatos por tipo e ID.
`OrganizationScope` lo comparte dentro de `MeloPegoApp` y refresca los stores
de tarjetas afectados. Una consulta agrupada sobre las cinco tablas obtiene
los conteos; la lectura se reutiliza hasta que cambia una categoría o un registro.

La búsqueda de Fase 10 usa los modelos completos que ya carga
`SavedRecordsContent`. `findSavedRecords` filtra la lista en memoria y conserva
el orden y la identidad compuesta de `SavedRecord`. No consulta SQLite por
pulsación ni modifica el esquema v6. Los nombres vienen de la lectura
compartida de categorías. `MeloPegoApp` posee dos estados de consulta
temporales con `TextEditingController` y `ValueNotifier`; la navegación
conserva los criterios sin persistirlos. `SearchableRecords` comparte la
interfaz entre Inicio y Tarjetas, reutiliza `SavedRecordTile` y conserva la
creación diferida de filas. La hoja modal mantiene un borrador local.

## Dependencias

| Dependencia | Motivo |
| --- | --- |
| Flutter SDK | Runtime, widgets y estado local. |
| `material_ui` 1.11.1 | Implementación oficial de Material y localización al español. Ya venía con la plantilla; `flutter/material.dart` está deprecado en Flutter 3.50.1. |
| `go_router` 18.1.4 | Rutas declarativas, barra inferior compartida y pantalla de ruta desconocida. |
| `sqflite` 2.4.6 | Apertura y versionamiento de SQLite en Android. |
| `image_picker`, `file_picker` | Captura de comprobantes y selección del usuario mediante el selector Android. |
| `pdfrx` | Visor de PDF sin conexión en Android. |
| `path_provider`, `uuid` | Directorio privado para copias y nombres no predecibles. |
| `share_plus` | Compartir explícitamente archivos mediante el menú nativo. |
| `archive`, `cryptography` | Contenedor ZIP y respaldo autenticado AES-GCM con clave derivada por contraseña. |
| `package_info_plus` | Versión instalada en Acerca de. |
| `flutter_test`, `integration_test`, `flutter_lints` | Pruebas de widgets, pruebas en dispositivo y reglas de análisis estándar. |

Se retiró `cupertino_icons` porque el scaffold no usa esos iconos. Se versiona
`pubspec.lock`; las versiones de la tabla son las resoluciones de esta fase.

## Navegación y diseño

`ShellRoute` mantiene una sola barra inferior; `context.go` cambia entre `/`,
`/cards`, `/documents` y `/settings` sin apilar el historial de pestañas. Inicio
es la ruta padre: Atrás desde otro destino vuelve a Inicio; desde Inicio el
sistema puede salir de la app. La ruta desconocida ofrece volver al inicio.
`/records/new` es hija de Inicio y se presenta en el navegador raíz, por
encima de la barra inferior. Atrás cierra el selector y restaura Inicio.
La lista de plantillas es estática; cada opción solo estará habilitada cuando
tenga una ruta real. Las seis plantillas están disponibles; Documentos incluye
los subtipos Comprobante de pago y Documento personal. Inicio y Tarjetas abren
el mismo selector.

`/records/new/bank-details` abre el formulario; `/cards/:id` presenta el
detalle y `/cards/:id/edit` reutiliza el formulario precargado. Tras guardar
se muestra el detalle. Atrás y la eliminación vuelven al listado de origen;
un enlace directo al detalle tiene Inicio debajo. El formulario confirma el
descarte si hay cambios sin guardar. Dirección usa `/records/new/address`,
`/addresses/:id` y `/addresses/:id/edit`, con el mismo comportamiento de regreso.
Las nuevas rutas de creación son `/records/new/billing`, `/records/new/text`
y `/records/new/payment`; los detalles usan `/billing/:id`, `/texts/:id` y
`/payments/:id` y sus respectivas rutas hijas `/edit`.
`/settings/categories` se abre desde **Ajustes** en el navegador raíz. El editor
de nombre es un diálogo compartido por administración y el selector de los
formularios y de Detalle.

Inicio y Tarjetas esperan las lecturas antes de indicar que no hay registros.
Si no hay datos de ninguno de los tipos, Inicio conserva el diseño
y el botón **Crear primer registro**. Con datos, muestra **Favoritos** y/o
**Mis registros** y el botón flotante **Nuevo registro**. Tarjetas conserva un
único listado. Las tarjetas reutilizan `RecordListTile`
para acciones rápidas y `RecordFieldTile` para acciones por campo cuando aplica.
Los formularios nuevos reutilizan el flujo de guardado y descarte; cada plantilla
controla sus propios campos y validaciones. El listado se ordena
por fecha de creación descendente, después por tipo y luego por ID descendente.
Editar conserva la posición. La estrella aparece en el listado y encabezado
de Detalle. La etiqueta de categoría usa el contenedor Violet y se omite en
listados sin categoría. Detalle muestra la categoría en **Organización**.

Detalle muestra solo los datos disponibles, con acciones individuales de
copiar y compartir junto a cada valor, y **Copiar todo** / **Compartir todo**.
Editar, cambiar categoría y eliminar están en el menú de la tarjeta. Los
formateadores no reciben cambios por organización. El listado ofrece acciones
rápidas para copiar o compartir todo. Cada plantilla tiene su propio formateador
para ambas acciones completas. Comparten el portapapeles de Flutter y
`ACTION_SEND` por `MethodChannel`. Texto libre usa solo **Copiar** y
**Compartir**, con el contenido exacto. Dirección y PayPal.Me abren el enlace
por `ACTION_VIEW` en el mismo canal, sin permisos ni dependencias nuevos. El
formato bancario aún requiere prueba en apps reales:
véase [la matriz de compatibilidad](BANK_CLIPBOARD_COMPATIBILITY.md).

El tema claro Material 3 concentra los colores y estilos en
`lib/app/theme/app_theme.dart`: violeta `#7C3AED`, violeta presionado
`#6D28D9`, contenedor `#EDE9FE`, fondo general `#FAF8FC`, superficies blancas
y texto secundario `#62596D`, más oscuro que el de referencia para facilitar la
lectura. Se usan bordes discretos, radios de 14 a 20 según el componente,
espaciado en múltiplos de 4 y tipografía del sistema. Los campos son blancos
con borde suave; las tarjetas de registro, categorías, plantillas y ajustes
comparten superficies blancas con borde fino, iconos sobre contenedor violeta y
un único acento de color. Las acciones principales de creación y de detalle se
presentan como botones anchos y alcanzables con una mano. Los estados vacíos
tienen una superficie desplazable con un icono violeta, un título y una
explicación breve. El contraste calculado es 5,70:1 para blanco sobre el
violeta principal y 5,78:1 para texto secundario sobre el fondo general
(objetivo mínimo de 4,5:1 para texto normal). El Inicio vacío usa una
composición centrada de tarjetas superpuestas y una sola acción principal. El
contenido puede desplazarse si el espacio o el tamaño de letra lo requieren.
El selector usa filas Material con iconos y estado «Próximamente» legible; no
anuncia navegación hacia pantallas sin implementar. `BrandLogo` muestra logos
locales de bancos y medios de pago en listados, detalles y selectores, con un
icono genérico como respaldo; los recursos viven en `assets/logos/` y su
procedencia se documenta en `assets/logos/README.md`.

## Persistencia

`openAppDatabase()` abre `melopego.db` en el directorio privado que resuelve
`sqflite`. La apertura es diferida: solo se llama cuando una funcionalidad
requiere datos. El esquema está en versión **6**: la instalación nueva aplica
las migraciones acumulativas; v3 añadió `address_cards` y v4 añade
`billing_cards`, `text_cards` y `payment_cards` en una sola actualización
transaccional, sin borrar ni reescribir `bank_cards` ni `address_cards`.
Las tablas separadas mantienen las restricciones y campos de cada plantilla.
`sqflite` conserva una única conexión por ruta mientras está abierta (su
comportamiento por defecto); no se añade un gestor de conexiones.

La migración v4 → v5 crea `categories` con ID, nombre, nombre normalizado
único y fechas. Añade a cada tabla existente `category_id` nullable y
`is_favorite` (`0` por defecto, restricción `0` o `1`). `onConfigure` activa
claves foráneas y `ON DELETE SET NULL` desasocia atómicamente los registros al
eliminar una categoría. La migración no reescribe los campos ni fechas que ya
existían. Cambiar favorito o categoría desde Detalle actualiza únicamente esa
columna; guardar desde un formulario incluye `category_id` solo si cambió
explícitamente la selección y nunca sobrescribe `is_favorite`.

La migración v5 → v6 crea `documents` y `document_files`. Documentos unifica
los comprobantes de pago y los documentos personales, mientras que los
originales se copian al directorio privado de soporte y SQLite conserva rutas
relativas, MIME, tamaño y orden. El borrado solo elimina una copia privada sin
referencias; no modifica los originales elegidos por la persona. Se admiten
hasta 10 archivos por documento, 25 MB por archivo y 100 MB en conjunto.

Los respaldos portables incluyen las tablas y los archivos. El formato
versionado se serializa en ZIP y se cifra con AES-256-GCM; la clave se deriva
con PBKDF2-HMAC-SHA256 (600 000 iteraciones, sal aleatoria). La contraseña no se
guarda. La restauración autentica y valida el archivo antes de cambiar datos,
prepara los archivos con nombres privados nuevos y reemplaza las tablas dentro
de una transacción SQLite; si falla, la transacción conserva los datos previos.
Android excluye los datos locales de respaldos y transferencias automáticos del
sistema.
Para contener el uso de memoria, el ZIP admite como máximo 100 MiB de contenido
sin comprimir, el manifiesto 8 MiB y 4.096 entradas; el sobre cifrado se limita
a unos 133,34 MiB. La creación comprueba los adjuntos y el manifiesto antes de
leer los adjuntos completos; la restauración comprueba el tamaño cifrado antes
de leerlo, valida los tamaños codificados del sobre y comprueba el tamaño
declarado del ZIP antes de materializar entradas. El procesamiento todavía
usa buffers completos: ver
[límites y riesgo residual](BACKUP_RESTORE.md).

La tabla incluye un ID entero, código bancario, tipo y número de documento,
teléfono, número y tipo de cuenta, titular, alias y fechas de creación y
modificación (milisegundos desde epoch). Los identificadores bancarios se
guardan como texto; los campos opcionales ausentes son `NULL`. No hay tabla de
bancos ni restricción de unicidad sobre los datos del titular. Las escrituras
son parametrizadas y la edición conserva el ID y la fecha de creación. Para
futuras migraciones se añaden pasos acumulativos dentro de `onUpgrade`.

`address_cards` tiene un ID propio y fechas de creación y modificación. Alias,
dirección escrita, referencia, enlace y datos de contacto son columnas de
texto nullable; un `CHECK` exige dirección o enlace. Guardar usa parámetros
de SQLite y conserva la fecha de creación al editar. Los teléfonos se guardan
como texto para conservar prefijos y ceros.

`billing_cards` guarda el tipo y número de documento por separado, además del
nombre, alias y datos de contacto. `text_cards` guarda alias y contenido
literal. `payment_cards` guarda el medio, titular, alias e identificadores
compatibles; usa columnas de texto nullable para opciones no aplicables y
restricciones SQLite para impedir combinaciones ajenas al medio. El alta fija
la fecha de creación y la edición actualiza solo los valores y fecha de
modificación. El ID se interpreta junto con el tipo de registro.

## Android, pruebas y CI

Android declara el nombre visible **MeloPego**. El package anterior
`com.example.melopego` identifica la instalación provisional QA. Para la
preparación Fase 14 se configuró `com.caracoders.melopego` como **ID aprobado
por el equipo**, pendiente de comprobar disponibilidad/reserva en Play Console.
Android trata ambos IDs como apps separadas; no reinstalar ni borrar el perfil antiguo.
Se restauró un respaldo ficticio generado desde `com.example.melopego` en la
instalación candidata aislada: `integrity_check=ok`, sin errores de claves
foráneas y con el registro esperado. El perfil QA 12 no se utilizó.

La versión inicial aprobada es `1.0.0+1` en `pubspec.yaml`; `1.0.0` es
versionName y `1` es versionCode, independiente de SQLite y del formato de
respaldo. Al publicar una actualización, aumentar versionCode. Ajustes obtiene
la versión de los metadatos instalados, no de un texto estático.

Flutter usa minSdk 24, compileSdk/targetSdk 36 y NDK 28.2.13676358. El wrapper
usa Gradle 9.5.0 con AGP 9.3.1 y Kotlin 2.4.20. El APK debug candidato pasa
`zipalign -P 16 -c`; el AAB debug diagnóstico informa `PAGE_ALIGNMENT_16K`.
Los segmentos ELF revisados para arm64 y x86_64 tienen alineación de 16 KB.
La integración Android pasó 11 pruebas en API 36 con `PAGE_SIZE=16384`. Falta
auditar todos los `.so` y confirmar APK/AAB de release firmado, porque PDFium
es una biblioteca precompilada. Se conservan scripts y JAR del wrapper en Git.
Release exige `android/key.properties` local; no recurre a Android Debug. No
hay upload key, APK release firmado para distribución ni AAB. Los directorios
de otras plataformas conservan la plantilla y no reciben soporte.

El splash usa `LaunchTheme`: en API 24–30 centra el logo en el fondo de la
ventana y desde API 31 usa la API nativa SplashScreen. El fondo `#FAFAFA`
coincide con el tema claro de Flutter. El recurso `splash_logo.png` añade
margen transparente al logotipo para respetar la máscara de Android. No
requiere un paquete ni espera artificial y debe comprobarse en arranque en frío.

Las pruebas unitarias cubren búsqueda, integridad del catálogo, validaciones,
formato estructurado y valores copiados/compartidos por campo.
Los widget tests cubren la navegación inicial, formulario, selector bancario,
modalidades, edición, eliminación, valores de campo en `Clipboard`/`ACTION_SEND`
y el mismo texto completo desde Inicio, Detalle y Tarjetas. También verifican
carga y reintento, y el desplazamiento de Inicio con texto ampliado.
La integración en Android cubre Inicio, migración de SQLite y el ciclo
crear–copiar–reabrir–editar–eliminar con archivos temporales independientes de
la base real. El recorrido de Inicio con dos registros comprueba el orden,
el desempate, el portapapeles y la recuperación del estado vacío. Dirección
añade pruebas de reglas de entrada, formato, orden e identidad de la lista
mixta, navegación, acciones y edición. La integración migra una base v2,
copia una dirección, reabre SQLite y verifica que eliminar la dirección
no altera el registro bancario con el mismo ID. El selector nativo y la
apertura externa se revisan manualmente. Para el menú nativo se verifica el
texto de la vista previa y se cancela sin elegir destinatario; para PayPal.Me
se comprueba que Android abre otra aplicación, sin completar transacciones.
La Fase 08 añade pruebas de reglas de
facturación, texto y pagos; de cuatro formularios dinámicos, cambio de medio,
acciones y cinco tipos; y de migración v3 → v4 comparando las filas de ambos
tipos existentes, CRUD, copia real y reapertura SQLite. La revisión visual usa
391 × 848 dp como referencia y prueba también 320 × 560 dp con texto al 150 %.
La Fase 09 comprueba la migración desde v4 en las cinco tablas, la integridad
referencial y el borrado sin pérdida de registros. También cubre selección,
persistencia, conteos, favoritos y el portapapeles sin metadatos.
La Fase 10 cubre normalización, intersección, orden e identidad en pruebas
unitarias; filtros, navegación y actualizaciones reactivas en widget tests;
y SQLite, portapapeles real y reinicio de criterios en Android.
Las Fases 11/12 añaden pruebas de límites de metadatos y búsqueda en documentos,
migración a v6 desde v3/v4, almacenamiento privado, eliminación y respaldo
cifrado con rechazo de contraseña incorrecta y restauración correcta. La suite
Android principal se ejecutó en el usuario 0 con bases aisladas después de que
una ejecución global en usuario 11 agotara su timeout; la medición de documentos
posterior sí pasó en el perfil 11.
Los comandos están
en el [README](../README.md).

En Ubuntu, la suite local necesita `clang` en `PATH`: el hook de
`pdfium_dart` compila un componente nativo aun cuando las pruebas no abran un
PDF. Véase [Fase 13](PHASE_13_QA.md) para la alternativa sin instalación
global, los resultados de cobertura y el procedimiento de integración aislada.

### Medición de búsqueda (Fase 10)

Android 16 (API 36), `emulator-5554` x86_64, perfil CI `11`, APK debug,
Flutter 3.50.1, anfitrión Intel Core i5-8400T.
Datos ficticios aislados con las cinco plantillas, categorías, favoritos,
identificadores y notas largas. Medianas en milisegundos: nueve cálculos de
coincidencias con la lista ya cargada y cinco cambios de texto con bombeo
de un frame en el runner. La segunda columna de tiempo incluye la automatización
de entrada y el procesamiento visual de Flutter; no mide la latencia física
del teclado o de la pantalla.

| Registros | Cálculo de coincidencias | Cambio de texto + frame |
| ---: | ---: | ---: |
| 10 | 0,74 ms | 113,42 ms |
| 100 | 6,75 ms | 133,95 ms |
| 500 | 28,56 ms | 219,53 ms |
| 1.000 | 54,47 ms | 259,09 ms |

El cálculo a 1.000 registros quedó por debajo del objetivo orientativo de
100 ms. El flujo también comprueba ausencia de coincidencias, combinación de
filtros y desplazamiento. Los tiempos se informan sin umbrales en CI.

### Medición de documentos (Fase 11)

Android 16 (API 36), `emulator-5554` x86_64, perfil CI `11`, APK debug,
Flutter 3.50.1, anfitrión Intel Core i5-8400T. Cada guardado crea un registro
ficticio con una imagen PNG local, y cada lectura verifica el conjunto completo.
Una ejecución; milisegundos, sin umbrales por depender del dispositivo.

| Documentos | Guardado | Lectura |
| ---: | ---: | ---: |
| 1 | 743 ms | 26 ms |
| 10 | 264 ms | 35 ms |
| 100 | 1.265 ms | 98 ms |

## Integración continua

El workflow [`ci.yml`](../.github/workflows/ci.yml) usa Ubuntu 24.04 y el
mismo Flutter estable que el entorno local. CI usa JDK 21 Temurin en lugar del
OpenJDK 21 local y un emulador Google APIs x86_64 con Android 16 (API 36).
Calidad y APK debug se validan en PR a `main`, push a `main` y ejecución
manual. El job con emulador corre en PR y manualmente para evitar arrancarlo
otra vez en cada push a `main`; el APK debug se guarda como artefacto.

## Pendientes

- El texto completo es provisional: falta completar la matriz en BDVApp,
  BanescoMóvil y BNC APP. No se usa `ACTION_SEND_MULTIPLE`; cada acción
  explícita de compartir campo o todo inicia un `ACTION_SEND` con texto plano.
- Verificar la recepción efectiva en WhatsApp de un campo y de una tarjeta
  completa enviados desde el flujo actual de MeloPego, con datos ficticios.
- Revisar el splash en un arranque en frío en Android anterior a 12
  (API 24–30).
- Verificar la apertura efectiva de PayPal.Me más allá de la entrega del
  enlace al navegador.
- Revisar legibilidad de títulos y etiquetas largas en pantallas pequeñas.
- Aprobar el ID Android y la firma antes de distribuir. Evaluar la política de
  respaldos del sistema antes de guardar información personal.
