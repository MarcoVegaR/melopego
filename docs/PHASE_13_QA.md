# Fase 13 — QA integral y readiness

**Fecha:** 2026-11-30

**Revisión base:** `bde6acbd323a4ed9b38a0cf8be51f3eb8aa06911` (`main`)

**Alcance:** auditoría de la versión vigente, sin avanzar a Fase 14. Solo se
usaron datos ficticios en las pruebas descritas por el repositorio.

## Continuación: diagnóstico de infraestructura

### Código 137 y ADB

El journal del kernel confirma **OOM global** en el host: mató QEMU (PID
340324 a las 07:32:26, 345636 a las 07:41:31 y 347436 a las 07:43:51).
Los dos últimos PID coinciden con los arranques headless de la primera
intervención, incluido el de RAM reducida. QEMU tenía aproximadamente
2,2–2,7 GiB de RSS anónima cuando fue terminado. Otro intento (PID 342864)
llegó a completar el arranque y agotó el timeout explícito de 180 s de su
comando; no hay una entrada OOM para ese PID. `device is still booting` fue
una comprobación prematura: ADB en estado `device` no garantiza que Package
Manager acepte instalaciones. La desconexión posterior coincide con la salida
de QEMU. No se encontró evidencia de fallo intrínseco de ADB, SQLite o MeloPego.

Al retomar: host Ubuntu 24.04.4 x86_64, unos 2 GiB de RAM disponible de 11 GiB
y swap de 4 GiB con 3,7 GiB usados; 52 GiB libres en disco y 71 % de inodos
libres. El cgroup de la terminal declara `MemoryMax`, `MemoryHigh` y
`MemorySwapMax` ilimitados; `dmesg` está restringido, pero `journalctl -k -b`
es legible. KVM está disponible. El AVD original `Flutter_Android` usa imagen
Google APIs x86_64/API 36, dos núcleos, 2.048 MiB configurados (el emulador
puede elevarlos), 10 GiB de partición, GPU automática y Quick Boot configurado.
Se conservó el snapshot existente. Se liberó el daemon Gradle inactivo de la
ejecución anterior, identificado por PID y directorio del proyecto, sin cerrar
procesos de otras aplicaciones.

En el AVD dedicado, `adb devices -l`, `sys.boot_completed=1`, la consulta
de usuario y la instalación del APK comprobaron conexión y Package Manager
antes de la suite. No se usó `wipe-data`, ni se borraron snapshots o perfiles.

### PDFium en Linux: resuelto

`pdfrx` 3.2.0 incorpora `pdfium_dart` 0.4.4 mediante `pdfrx_engine` 0.10.0. Su
`hook/build.dart` compila `pdfrx_pdfium_gate.c` mediante `native_toolchain_c`
0.19.6 **antes** de descargar o reutilizar `libpdfium.so`. Para anfitrión y
destino Linux x64, el resolver exige Clang; tener GCC no basta. Sin `clang`
en `PATH`, el hook salía 255 y Flutter salía 1 antes del runner. La mención a
Visual Studio también apareció con Clang disponible y no impidió los tests.
La biblioteca Linux de PDFium y la biblioteca del gate se encontraron después
de la ejecución satisfactoria.

Se contrastó el hook instalado con los [requisitos de compilación de
pdfrx](https://github.com/espresso3389/pdfrx/blob/master/doc/pdfrx-Initialization.md#native-build-requirements).
La búsqueda de incidencias con el mensaje exacto no devolvió coincidencias
en el repositorio de pdfrx. `ldd` no mostró bibliotecas sin resolver en el
PDFium Linux obtenido.

El [job de CI](https://github.com/MarcoVegaR/melopego/actions/runs/46408818479/job/141814043713)
ejecutó realmente `flutter test` y reportó 65 aprobadas. Su imagen Ubuntu
24.04 `20261122.23` [incluye Clang 18.1.3](https://github.com/actions/runner-images/blob/ubuntu24/20261122.23/images/ubuntu/Ubuntu2404-Readme.md);
Flutter 3.50.1 y Dart 3.14.0 coinciden. El workflow hace `flutter pub get`
con el lock del commit, sin configuración especial del hook. No es necesario
cambiar versiones, caché de pub ni cobertura.

Se usó Clang 18.1.3 de Ubuntu extraído en un directorio temporal, sin instalar
paquetes globales. Para reproducir en Ubuntu 24.04 desde la raíz del proyecto:

```bash
toolchain=$(mktemp -d /tmp/opencode/melopego-clang.XXXXXX)
(
  cd "$toolchain" &&
  apt-get download clang clang-18 libclang-cpp18 libclang1-18 \
    libclang-common-18-dev libllvm18 llvm-18-linker-tools &&
  for package in ./*.deb; do dpkg-deb -x "$package" root || exit; done
)
export PATH="$toolchain/root/usr/bin:$PATH"
export LD_LIBRARY_PATH="$toolchain/root/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
clang --version
flutter test
flutter test --coverage
```

Con permisos administrativos, el equivalente persistente es `sudo apt update`
y `sudo apt install clang`. No se necesita instalar el entorno de escritorio
de Flutter para ejecutar estas pruebas.

## Dictamen

**GO CONDICIONADO.** El QA técnico en Android 16/API 36 queda aprobado:
77 pruebas, ambos APK y humo release, con persistencia y restauración
verificadas sobre datos ficticios. Se recomienda cerrar la ejecución técnica
de Fase 13 dejando abiertas las condiciones de la guía física: compatibilidad
Android, accesibilidad, visores táctiles, cámara, recepción en WhatsApp y
compatibilidad bancaria/PayPal.Me anunciada, más respaldo entre teléfonos y
límite/recuperación en memoria reducida (QA13-01). No autoriza distribución.
Firma e identificador definitivos se reservan para Fase 14.

## Entorno y artefactos

| Elemento | Resultado |
| --- | --- |
| Rama/árbol | `main` en `bde6acb`; corrección y documentación locales, sin commit ni push |
| Flutter / Dart | 3.50.1 / 3.14.0 stable |
| JDK / Gradle / Kotlin | OpenJDK 21.0.13 / Gradle 9.5.0 / Kotlin 2.3.20 en Gradle local |
| Android | compile/target SDK 36; min SDK 24; Build Tools 36.0.0 |
| AGP | 9.3.1 |
| Esquema SQLite | v6 |
| Inventario de pruebas | 65 unitarias/widget ejecutadas; 11 escenarios funcionales Android, una medición optativa y un seed de revisión optativo |
| APK debug local | Construido; `build/app/outputs/flutter-apk/app-debug.apk` |
| APK release local | Construido; 79,6 MB; firmado para QA interna |
| Firma release | Certificado `CN=Android Debug`; no apto para distribución |
| Dependencias directas | `flutter pub outdated`: todas actualizadas/resolubles |
| CI | Run [46408818479](https://github.com/MarcoVegaR/melopego/actions/runs/46408818479): calidad/tests y APK debug aprobados; integración omitida por ser push a `main` |

SHA-256 del APK debug:
`6c2c6f683d92a953ca14c50ac389fc1c927c36987454673b45e35a389d86a237`.
SHA-256 del APK release interno:
`df00040c4794b4ad73a78b17e010ac43d9df089efd855e8ab326edcdfd2fc12d`.

## Validaciones finales

| Validación | Resultado | Evidencia |
| --- | --- | --- |
| Formato | Aprobado | `dart format --output=none --set-exit-if-changed lib test integration_test`: 71 archivos, 0 cambios |
| Análisis estático | Aprobado | `flutter analyze --fatal-infos`: sin hallazgos |
| Pruebas unitarias y widgets | 65 aprobadas, 0 fallos | `flutter test` (34 s) y repetición con cobertura (36 s); no se cuentan dos veces |
| Cobertura | 71,41 % de líneas | 2.610/3.655 líneas instrumentadas en `coverage/lcov.info` |
| Integración Android | 11/11 escenarios + 1 medición aprobados | `integration-smoke.log`: 4 min 38 s; `integration-measure.log`: 2 s. El contador de `flutter drive` también incluye `tearDownAll`, que no se cuenta como prueba |
| APK debug | Aprobado | `flutter build apk --debug` |
| APK release interno | Aprobado para QA | `flutter build apk --release` e instalación en AVD aislado |
| Integridad SQLite | Aprobada para datos probados | `integrity_check=ok`, `foreign_key_check` sin filas, esquema v6 |
| Integridad de archivos | Aprobada para PNG/PDF | SHA-256 idéntico en originales, copias, restauración y receptor QA |
| Respaldo y restauración | Aprobado para datos probados | Rechazos preservaron base; restauración válida, adjuntos abiertos tras reinicio |
| Seguridad y privacidad | Sin vulnerabilidades confirmadas en lo evaluado | Manifiesto fusionado, almacenamiento privado, reglas de backup y pruebas de entrega/restauración |
| Revisión visual | Aprobada en los recorridos emulados; física pendiente | Capturas en 391 × 848 dp y 320 × 560 dp al 150/200 % |
| Conservación del perfil QA | Perfil 12 disponible; 8 registros, 3 favoritos y 3 categorías | Lecturas antes/después de abrir la app existente, SQLite íntegro; 0 documentos y adjuntos en ese perfil |
| Git | Aprobado | `git diff --check`; revisión del informe nuevo separado del diff habitual |

El estado verde de CI corresponde a `bde6acb`; no valida la corrección local.
Total final: **77 pruebas distintas aprobadas** (65 locales, 11 de integración
y 1 medición). El seed QA no se ejecutó. La corrida final de integración
terminó con código 0, sin desconexiones ADB ni excepciones no controladas
en el runner. Al finalizar solo quedaban `melopego.db` y su journal en el
directorio de bases del AVD aislado; las bases de escenarios se limpiaron.

### Perfil QA original

Se cerró el AVD dedicado y después se arrancó `Flutter_Android`
(`emulator-5554`) sin snapshots. El perfil CI histórico 11 y
`MeloPego-081-QA` (12) siguen presentes con `com.example.melopego`. Se cambió al
usuario 12, se confirmó `RUNNING_UNLOCKED` y se abrió la instalación existente,
sin instalar otra APK ni ejecutar el seed. `run-as` leyó la base sin modificarla
para la comparación. Antes del arranque, tenía ocho registros y tres favoritos;
la tabla de documentos aún no existía. La apertura normal aplicó la migración
a v6: se mantuvieron 1 bancario, 1 dirección, 1 facturación, 1 texto y 4 medios
de pago; siguieron los tres favoritos y las categorías Personal, Trabajo y
Familia. `integrity_check` dio `ok` antes y después, con cero errores de claves
foráneas. Cambió el SHA-256 de SQLite al aplicarse la migración.

La base resultante tiene 0 documentos, 0 archivos asociados y la pantalla
Documentos muestra el estado vacío. Los conteos coinciden con las
precondiciones del seed histórico (ocho registros y tres favoritos); no hay
evidencia de que los cinco documentos previstos por ese seed se cargaran en
esta copia del perfil 12. Por tanto, no se acredita su conservación ni la
apertura de PNG/PDF en el perfil original; ambas comprobaciones se hicieron
con archivos ficticios en el AVD aislado. MeloPego quedó en **Inicio** en el
perfil 12. Evidencia: `qa12-verification.log`, `qa12-inicio-verificado.png`
y `qa12-documentos-vacios.png`.

## Incidencias

| ID | Severidad | Hallazgo | Evidencia / impacto | Acción |
| --- | --- | --- | --- | --- |
| QA13-01 | P2 (riesgo) | Creación y restauración de respaldos materializan el contenido completo varias veces en memoria | `secure_backup_store.dart`: lee adjuntos completos y construye ZIP, cifrado y sobre Base64 en memoria. El límite de creación mide el ZIP y el de importación mide el sobre, que es mayor por Base64. No se reprodujo un cierre ni se validó el tamaño extremo en dispositivo | Medir con respaldos ficticios escalonados en dispositivo de memoria limitada; definir un máximo coherente para ambos caminos o procesamiento acotado y probar rechazo sin pérdida de datos |
| QA13-04 | P2 de QA | AVD original se desconecta y bloquea integración | OOM global confirmado; el job de integración también fue omitido en el CI asociado al push | Recuperado para la prueba en AVD dedicado; precompilación serial y verificación de ADB y Package Manager |
| QA13-05 | P3 de QA | Rendimiento y compatibilidad en hardware/versiones físicas no medidos en esta revisión | Hay mediciones en Android 16 x86_64 emulado; no hay dispositivo físico | Seguir guía física; registrar modelo, API, perfil, datos ficticios y resultados |
| QA13-06 | P3 | Un respaldo truncado muestra `Unterminated string` en la interfaz | Reproducido importando un respaldo ficticio de 170 bytes; base y archivos conservados | Se normalizó el error de JSON/UTF-8 a «El archivo de respaldo está dañado.» y se añadió una aserción de regresión a la prueba Android existente |
| QA13-07 | P3 de QA | Cuatro fallos de aserción en la primera corrida (7/11); un selector ambiguo en la segunda (10/11) | El AVD conservaba texto al 200 % del recorrido visual y quedaron elementos fuera del viewport. La aserción añadida de rechazo precargó la lista de categorías del store. En la segunda corrida el texto «Dirección» coincidió con barra y campo | Desplazar al elemento, leer SQLite tras restaurar, fijar 100 % en corrida estándar y usar la acción exclusiva del detalle de dirección para esperar el regreso. Sin aumento de tiempos de espera ni cambios de producción por estos fallos |
| QA13-08 | Entorno, resuelto | El hook de PDFium Linux no encontraba compilador | `native_toolchain_c` requiere Clang; la imagen de CI ya lo incluía | Clang 18.1.3 local en `PATH`; 65/65 en dos ejecuciones |

QA13-01 requiere una decisión explícita
del equipo sobre el contrato de tamaño del respaldo; no se alteró ese contrato
durante la auditoría.

**Abiertas:** ningún P0 ni P1 confirmado; P2 QA13-01 y P3 QA13-05
(validación física/compatibilidad). QA13-04 quedó resuelta para integración
aislada. QA13-06 se verificó en release y en la regresión. QA13-07 quedó
cerrada con 11/11: el selector por tooltip del detalle evita la ambigüedad
sin retirar las comprobaciones de persistencia, copia ni separación por
tipo de registro.

### Publicación: Fase 14

Firma de producción, identificador definitivo, distribución, Google Play
Console y publicación quedan fuera de la Fase 13. Se conservó
`com.example.melopego` y se usó el certificado Android Debug únicamente para
ejecutar el APK interno en un AVD aislado. No son defectos de funcionamiento.

### Humo release y revisión visual

Se instaló el APK release interno en `MeloPego_Phase13_CI`
(`emulator-5556`, Android 16/API 36, usuario 0 de un AVD nuevo sin los perfiles
del original). `am start -W` registró arranque frío y se verificó Inicio.
El AVD se arrancó con `-no-snapshot -cores 2 -gpu host -feature -Vulkan`,
KVM y sin ventana; aunque se solicitaron 1.536 MiB, el emulador elevó la
memoria a 2.560 MiB. Para
reducir el pico, los builds se ejecutaron en serie con dos workers y heap
Gradle de 1.200 MiB, y se detuvo su daemon antes de iniciar Android.

La integración se compiló separadamente para que QEMU y Gradle no
coincidieran. El driver oficial de `integration_test` es un archivo temporal
en `.dart_tool/phase13_driver.dart`:

```dart
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();
```

Después de verificar `flutter devices`, `sys.boot_completed=1`, el nombre
del AVD y `pm list users`, se ejecutó el APK precompilado:

```bash
flutter build apk --debug --target-platform android-x64 \
  --target=integration_test/android_smoke_test.dart
cp build/app/outputs/flutter-apk/app-debug.apk \
  /tmp/opencode/melopego-phase13/smoke-debug.apk

flutter drive -d emulator-5556 --device-user=0 --debug --no-pub \
  --use-application-binary=/tmp/opencode/melopego-phase13/smoke-debug.apk \
  --target=integration_test/android_smoke_test.dart \
  --driver=.dart_tool/phase13_driver.dart --keep-app-running
```

El APK de medición se compila con `--dart-define=MELOPEGO_MEASURE_DOCUMENTS=true`.
El seed `MELOPEGO_QA_SEED` no es un escenario funcional de CI y quedó desactivado.

| Escenario release | Resultado observado |
| --- | --- |
| Navegación, alta y persistencia | Splash capturado en API 36; Inicio, Tarjetas, Documentos y Ajustes abiertos. Se revisaron las seis plantillas y los cuatro medios de pago. Texto largo creado y marcado favorito; categoría larga guardada tras comprobar validación de máximo 50 caracteres. Registros y favorito visibles tras reiniciar |
| Documentos | Selector Android real importó un PNG y un PDF de tres páginas en un documento personal. Se renderizaron el PNG y las páginas 1 y 2 del PDF (segunda con rueda; el deslizamiento simulado movió el detalle exterior). Pendiente página 3 y gesto táctil físico. Se verificó el formulario de comprobante |
| Compartir | Selector Android abierto; un receptor QA sin red recibió y leyó las URI de PDF (`SEND`, `application/pdf`), PNG (`SEND`, `image/png`) y ambos (`SEND_MULTIPLE`, `*/*`). Los hashes recibidos coinciden. Pendiente verificar apps de terceros |
| Respaldo | Creación real con contraseña, sobre AES-256-GCM y 600.000 iteraciones; selector Android abierto. Se recuperó el archivo ficticio de caché para la prueba, sin usar una cuenta externa |
| Rechazo | El archivo truncado y la contraseña incorrecta conservaron el SHA-256 de la base. Se repitió el truncado en el release corregido y se observó «El archivo de respaldo está dañado.» |
| Restauración | Se eliminó el documento ficticio por la UI; quedaron los originales en Descargas y se eliminaron ambas copias privadas. Al restaurar por Ajustes reapareció el documento; se abrió tras reiniciar. SQLite `integrity_check` dio `ok`, `foreign_key_check` no devolvió filas; se verificaron un documento, sus dos adjuntos, una categoría y un texto favorito |
| Hashes | PDF: `d729a9343623c5f35eb1cc551da54c9d479ebcdb0891d9b8efd283b2b1eccd03`; PNG: `60f5f2d9547af25fe28939a8adbf29601d6562f1624f85ea0e7d44932b3882e7`. Iguales en original, importado y restaurado; nuevas rutas privadas tras restaurar |
| Tamaño y texto | 391 × 848 dp al 100 %; 320 × 560 dp al 150 % y 200 % (escalado no lineal de Android 16). Se revisaron Inicio, Tarjetas, Ajustes, búsqueda con teclado, filtros, documento, selector, Acerca de, licencias y diálogos de respaldo. A 200 %, «Documentos» se parte en la navegación y el hint de búsqueda se abrevia; los destinos siguen disponibles |

Capturas reales y logs en `/tmp/opencode/melopego-phase13/`:
`release-arranque-frio.png`, `release-plantillas.png`, `release-form-zelle.png`,
`release-form-binance.png`, `release-form-paypal.png`, `release-form-otro.png`,
`release-inicio-320-150.png`,
`release-filtros-320-150.png`, `release-busqueda-320-150.png`,
`release-tarjetas-320-200.png`, `release-documento-restaurado.png`,
`release-receptor-mixto.png`, `release-receptor-pdf.png`,
`release-receptor-png.png`, `release-pdf-wheel-1.png` y
`release-final-truncado.png`, entre otras.

Las capturas del emulador corresponden a datos ficticios. Se conservaron los
logs de los dos primeros intentos (`integration-first.log`,
`integration-second.log`) y de la validación local final
(`validation-complete.log`). `attachments-before.txt` y `attachments-after.txt`
registran los hashes de las copias privadas antes y después de restaurar.

## Revisión de seguridad, privacidad e integridad

- **Datos locales:** SQLite se abre por defecto en el almacenamiento privado;
  las reglas Android deshabilitan backup automático y excluyen dominios
  `root`, `file`, `database`, `sharedpref` y `external` de cloud backup y
  device transfer.
- **Permisos:** el manifest principal no declara permisos de almacenamiento,
  contactos, cámara, ubicación ni red. `INTERNET` aparece solo en manifests de
  debug/profile. El APK release no declara permisos funcionales sensibles.
  El manifiesto fusionado del APK confirma FileProvider de imagen y de
  compartir con `exported=false` y permisos temporales de URI habilitados.
- **Respaldos:** AES-256-GCM y PBKDF2-HMAC-SHA256 con 600 000 iteraciones, sal
  aleatoria y AAD fijo; la contraseña no se persiste. La restauración autentica
  antes de validar manifiesto y filas, verifica rutas relativas, MIME, tamaños,
  límites por documento, prepara archivos con nombres privados nuevos y
  reemplaza las tablas en transacción con `PRAGMA integrity_check`.
- **Riesgo restante:** la validación de límites de archivos no acota el pico de
  memoria durante lectura/cifrado/decodificación de archivos grandes, señalado
  como QA13-01. El límite de entrada de 1 GiB no evita por sí mismo un pico de
  memoria de esa magnitud. No se identificó una vulnerabilidad crítica
  confirmada dentro del alcance probado.
- **SQLite:** esquema v6 con migraciones acumulativas, claves foráneas activas
  y borrado en cascada/desasociación según tabla. Se comprobaron la integridad
  física y las referencias tras restaurar el respaldo ficticio.
- **Archivos:** adjuntos se copian a soporte privado; el borrado elimina copias
  privadas sin tocar el original elegido. Las rutas se validan antes de
  restaurar o limpiar.
- **Logs y secretos:** búsqueda estática no encontró `print`, `debugPrint` ni
  logger en `lib/`; no se encontró logging de datos personales.
- **Conclusión de seguridad:** no se confirmó exposición de información
  sensible ni se identificaron permisos funcionales innecesarios en release.
  La copia probada cumple los controles evaluados de autenticación, rechazo
  y restauración. Restaurar reemplaza deliberadamente los datos actuales
  tras confirmación; la prueba no demuestra recuperación frente a corte de
  energía, interrupción del proceso o falta de espacio. No se recomienda
  exigir biometría, PIN propio ni cifrado local adicional como condición de
  publicación a partir de estos hallazgos.
- **Distribución:** no hay clave de publicación; el artefacto release generado
  usa certificado debug y el ID es provisional. No publicar ni instalar como
  actualización de producción.

Esta revisión es estática más validación de build; no equivale a pentest ni a
certificación criptográfica.

## Rendimiento y compatibilidad

Medición actual en Android 16/API 36 x86_64, APK debug, con datos ficticios.
Los tiempos de búsqueda son medianas; visual incluye cambio de texto y un
frame del runner. Documentos mide el lote completo de guardado y una lectura.

| Registros | Cálculo de búsqueda (ms) | Cambio visual (ms) |
| ---: | ---: | ---: |
| 10 | 0,846 | 49,280 |
| 100 | 6,770 | 83,325 |
| 500 | 29,338 | 128,693 |
| 1.000 | 57,176 | 242,700 |

| Documentos | Guardado (ms) | Lectura (ms) |
| ---: | ---: | ---: |
| 1 | 276 | 37 |
| 10 | 98 | 12 |
| 100 | 735 | 84 |

El APK release declara min SDK 24, target/compile SDK 36 y versiona como
`1.0.0+1`, con ABI `arm64-v8a`, `armeabi-v7a` y `x86_64`. Se confirmó que el
artefacto puede construirse y que su firma es
válida criptográficamente, pero la firma no es de distribución. No se probó
runtime en API 24–30, rotación ni interrupción durante importación o
restauración. El selector real y los tamaños con fuentes ampliadas se
probaron en API 36.

## Guía de pruebas físicas pendientes

Realizar únicamente con datos ficticios y perfil/dispositivo QA dedicado;
confirmar el ID de usuario Android y usar base aislada. No desinstalar ni borrar
datos del perfil principal.

Registrar modelo, API, tamaño, RAM, versión de MeloPego y, cuando aplique, versión
del receptor. Confirmar dispositivo y usuario antes de probar. Las condiciones
de publicación de esta tabla son verificaciones pendientes.

| Escenario | Pasos en teléfono físico | Resultado esperado y evidencia | ¿Bloquea publicación? |
| --- | --- | --- | --- |
| BDVApp, BanescoMóvil y BNC APP | En **cada** app, acceder con un entorno QA autorizado; copiar desde MeloPego teléfono, identificación y cuenta por separado, luego probar el texto completo en el campo compatible. Cancelar antes de confirmar cualquier operación | Campos individuales conservan ceros y formato; documentar por app si admite el texto completo. Captura redactada con versión y resultado por campo | Sí para validar la compatibilidad que se anuncie; el texto completo puede declararse no admitido |
| WhatsApp: texto | Compartir desde MeloPego un campo y una tarjeta completa con otra cuenta QA autorizada; abrir los mensajes desde el receptor | Texto exacto, sin categoría ni favorito; evidencia en emisor y receptor | Sí |
| WhatsApp: adjuntos | Enviar por separado un PNG y un PDF; luego dos imágenes y finalmente un PNG más un PDF. Abrir todos en el teléfono receptor | Recuento, tipo y legibilidad correctos. Capturar selector y recepción; para comparar bytes, enviar como documento y cotejar SHA-256 | Sí |
| Cámara | Abrir **Tomar foto**, cancelar; repetir, guardar y relanzar MeloPego | La cancelación no crea archivo asociado. La foto guardada se abre tras reiniciar. Capturas del formulario y el detalle | Sí |
| Visores táctiles | Importar una imagen con texto pequeño y un PDF con tres páginas identificadas. Deslizar dentro del PDF hasta la última página; pellizcar y desplazar ambos formatos | Se lee la última página y el contenido ampliado. Grabar el gesto y la página; si el detalle intercepta el desplazamiento o no hay ampliación, registrar el comportamiento por formato | Sí para navegar y leer PDF; confirmar por separado el alcance de ampliación de imágenes |
| PayPal.Me | Abrir un enlace de ejemplo controlado desde el detalle; salir del navegador sin iniciar un pago | El navegador abierto recibe URL y parámetros correctos; evidencia del destino | Sí si se anuncia apertura externa |
| Respaldo entre teléfonos | Crear respaldo cifrado en teléfono A; transferir el archivo a B por un canal QA; en B probar clave incorrecta, archivo truncado y clave correcta en ese orden | Los rechazos conservan lo previo; el correcto restaura registros, categorías, favoritos y adjuntos. Reabrir ambos tipos de documento y comparar conteos e hashes en A/B | Sí |
| Tamaño y recuperación | En equipo con poca RAM, repetir ida y vuelta con archivos ficticios de tamaño creciente hasta el máximo acordado. En una corrida aislada interrumpir la restauración y volver a abrir | Los respaldos creados se pueden restaurar o se rechazan claramente; la interrupción no pierde registros ni deja referencias rotas. Registrar pico de memoria, tamaño de ZIP/sobre, conteos, `integrity_check` y archivos huérfanos | Sí: QA13-01 |
| Android 24–35 y splash anterior a 12 | Probar al menos API 24, una API 24–30 adicional si está disponible, API 31 y una reciente anterior a 36. Forzar cierre, grabar arranque frío y comprobar CRUD, selectores y persistencia | APK instalable, splash visible sin pantalla bloqueada, selectores funcionales y datos tras reiniciar. Registrar resultados por versión y arquitectura | Sí para el rango Android anunciado |
| Accesibilidad y errores | Recorrer destinos, formularios y confirmaciones con TalkBack, texto 150/200 % y teclado. En copia ficticia aislada comprobar adjunto faltante y cancelar una edición con cambios | Foco y etiquetas comprensibles, controles alcanzables, mensaje de archivo faltante y datos sin cambios al cancelar. Video o capturas | Sí para controles esenciales; mejoras menores de presentación pueden quedar abiertas |

## Evidencia reproducible

Comandos ejecutados:

```text
git status --short --branch
git rev-parse HEAD
git diff --check
flutter --version
dart --version
java -version
cd android && ./gradlew --version
flutter pub outdated
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --fatal-infos
flutter test --coverage
flutter build apk --debug
flutter build apk --release
flutter devices
flutter emulators
adb devices -l
apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk
```

Cambios locales: `README.md` (enlace al informe), `docs/PROJECT_BASELINE.md`
(requisito Clang), `docs/PHASE_13_QA.md`, `lib/features/settings/data/secure_backup_store.dart`
(mensaje de respaldo dañado) e `integration_test/android_smoke_test.dart`
(regresión y selectores). El alcance de producto de `PROJECT_CONTEXT.md`
sigue vigente; las condiciones de avance están en este informe. Sin cambios
en dependencias, manifiesto, firma o ID. No se hizo commit ni push.
