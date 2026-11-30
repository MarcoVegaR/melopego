# Respaldos y restauración

MeloPego guarda los datos localmente. El respaldo portátil es una exportación
cifrada que la persona crea y comparte explícitamente; no se sincroniza con
ninguna nube. La contraseña no se almacena y se necesita para restaurar.

## Límites vigentes

- El contenido ZIP sin comprimir no puede superar **100 MiB** en total.
- El manifiesto no puede superar **8 MiB** y el ZIP admite hasta **4.096**
  entradas, incluido el manifiesto.
- El archivo cifrado codificado en Base64 se limita a aproximadamente **133,34
  MiB**, margen para representar hasta 100 MiB de contenido y los metadatos del
  sobre.
- Se conservan los límites de documentos: hasta 10 archivos por documento,
  25 MiB por archivo y 100 MiB por documento. El máximo total del respaldo es
  independiente y puede ser más estricto que el límite de un documento.

Al crear un respaldo, MeloPego calcula primero el tamaño de los adjuntos y del
manifiesto y rechaza lo que excede el máximo antes de leer los adjuntos completos.
Al restaurar, verifica el tamaño del archivo antes de leerlo; después de
decodificar Base64 valida las longitudes fijas de sal, nonce y MAC y limita la
longitud del texto cifrado. Después de autenticar y descifrar, comprueba el
tamaño del ZIP, el número y tamaño descomprimido declarado de sus entradas y
el tamaño del manifiesto antes de materializar su contenido. Se conserva además
el límite de 25 MiB por adjunto.
Los excesos conocidos muestran **«El respaldo supera el límite de 100 MB de
contenido.»** o un mensaje equivalente para el archivo cifrado.

## Memoria y recuperación

La implementación vigente aún usa buffers completos para el sobre JSON/Base64,
el texto descifrado, la codificación ZIP y los bytes de adjuntos. Los topes
limitan esas asignaciones, pero no las eliminan ni garantizan que 100 MiB sean
procesables en todo teléfono. No se ha medido el pico de memoria en un
dispositivo físico de poca RAM ni se puede prometer un volumen exacto a partir
del que Android cierre el proceso: depende de RAM disponible, heap de la app,
fragmentación y cantidad de adjuntos.

La restauración escribe los archivos nuevos en ubicaciones privadas temporales
antes de reemplazar filas. El reemplazo de tablas ocurre dentro de una
transacción SQLite: una excepción o cierre antes del commit conserva la base
anterior. Un cierre durante la preparación podría dejar archivos privados
huérfanos, pero no referencias de base a archivos incompletos. Después del
commit, la base contiene el conjunto restaurado; la limpieza de archivos viejos
es posterior y no revierte ese commit. Esta garantía describe el orden del
código y la atomicidad de SQLite; no sustituye una prueba física de corte de
energía, falta de espacio ni un análisis de todos los fallos del sistema de
archivos.

### Riesgo residual y condición de publicación

Se mantiene abierto **QA13-01 (P2)**: un archivo permitido, especialmente uno
cercano al máximo, puede elevar la memoria temporal y provocar el cierre de la
app en equipos de poca RAM. No hay evidencia de pérdida irreversible de los
datos previos por una interrupción antes del commit, pero la interrupción puede
dejar archivos huérfanos y no se ha probado un corte abrupto en dispositivo
físico.

Antes de publicar, probar respaldos ficticios escalonados en un teléfono de
poca RAM, cerca del límite y con más de un documento. Registrar modelo, RAM,
tamaño del ZIP y del sobre, pico de memoria, resultado, `integrity_check` y
archivos huérfanos. Probar contraseña incorrecta, truncamiento y cancelación o
interrupción en un perfil aislado; confirmar que la base anterior sigue íntegra.
No exceder el máximo documentado hasta cerrar esa validación. El límite reduce
el riesgo, pero no es una certificación de funcionamiento hasta el máximo.

Para restaurar, conservar una copia reciente de los datos actuales: la acción
confirmada reemplaza registros, categorías y documentos por los del respaldo.
Los respaldos contienen datos sensibles; transferirlos solo por un canal
elegido por la persona y conservar la contraseña por separado.

## Diseño técnico

El sobre versionado usa AES-256-GCM y PBKDF2-HMAC-SHA256 con 600.000
iteraciones, sal aleatoria y AAD fijo. La restauración autentica antes de
validar el ZIP y el manifiesto. Prepara archivos con rutas privadas nuevas y
realiza el reemplazo relacional en una transacción; la limpieza posterior no
afecta el commit. El formato no sustituye una copia local adicional ni la clave
de publicación de Android.

Ver también los resultados y casos abiertos de
[QA integral — Fase 13](PHASE_13_QA.md).
