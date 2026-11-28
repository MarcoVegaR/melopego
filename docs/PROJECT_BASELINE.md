# Línea base técnica de MeloPego

## Estructura y estado

```text
lib/
  main.dart                       Punto de entrada
  app/                            Aplicación, rutas y tema
  core/
    database/                     Apertura y versión del esquema SQLite
    widgets/                      Estado vacío compartido
  features/
    home/presentation/
    cards/presentation/
    receipts/presentation/
    settings/presentation/
test/                             Widget tests
integration_test/                 Navegación y SQLite en Android
android/                          Proyecto Android y Gradle Wrapper
.github/workflows/                CI
```

Feature-first agrupa el código que cambia por la misma razón. Cuando una
funcionalidad necesite persistencia propia, puede incorporar su acceso a datos
dentro de su carpeta y usar la apertura compartida. El scaffold usa widgets
sin estado para las pantallas y un `StatefulWidget` para el ciclo de vida del
router. La selección se deriva de la ruta; no hay un segundo estado de pestaña
ni un gestor global.

## Dependencias

| Dependencia | Motivo |
| --- | --- |
| Flutter SDK | Runtime, widgets y estado local. |
| `material_ui` 1.11.1 | Implementación oficial de Material y localización al español. Ya venía con la plantilla; `flutter/material.dart` está deprecado en Flutter 3.50.1. |
| `go_router` 18.1.4 | Rutas declarativas, barra inferior compartida y pantalla de ruta desconocida. |
| `sqflite` 2.4.6 | Apertura y versionamiento de SQLite en Android. |
| `flutter_test`, `integration_test`, `flutter_lints` | Pruebas de widgets, pruebas en dispositivo y reglas de análisis estándar. |

Se retiró `cupertino_icons` porque el scaffold no usa esos iconos. Se versiona
`pubspec.lock`; las versiones de la tabla son las resoluciones de esta fase.

## Navegación y diseño

`ShellRoute` mantiene una sola barra inferior; `context.go` cambia entre `/`,
`/cards`, `/receipts` y `/settings` sin apilar el historial de pestañas. Inicio
es la ruta padre: Atrás desde otro destino vuelve a Inicio; desde Inicio el
sistema puede salir de la app. La ruta desconocida ofrece volver al inicio.
`/records/new` es hija de Inicio y se presenta en el navegador raíz, por
encima de la barra inferior. Atrás cierra el selector y restaura Inicio.
La lista de plantillas es estática; cada opción solo estará habilitada cuando
tenga una ruta real. Las seis están pendientes. El identificador `bankDetails`
representa tanto transferencias como Pago Móvil.

El tema claro Material 3 concentra los colores y estilos en
`lib/app/theme/app_theme.dart`: violeta `#7C3AED`, violeta presionado
`#6D28D9`, contenedor `#EDE9FE`, fondos `#FAFAFA` y blanco, y texto secundario
`#62626C`, más oscuro que el de referencia para facilitar la lectura. Se usan
bordes discretos, radios moderados, espaciado en múltiplos de 4 y tipografía
del sistema. Los estados vacíos tienen una superficie desplazable con un icono
violeta, un título y una explicación breve. El contraste calculado es 5,70:1
para blanco sobre el violeta principal y 5,78:1 para texto secundario
sobre el fondo general (objetivo mínimo de 4,5:1 para texto normal).
El Inicio vacío usa una composición centrada de tarjetas superpuestas y una
sola acción principal. El contenido puede desplazarse si el espacio o el tamaño
de letra lo requieren. El selector usa filas Material con iconos y estado
«Próximamente» legible; no anuncia navegación hacia pantallas sin implementar.

## Persistencia

`openAppDatabase()` abre `melopego.db` en el directorio privado que resuelve
`sqflite`. La apertura es diferida: solo se llama cuando una funcionalidad
requiere datos. El esquema arranca en versión **1**, sin tablas de negocio.
`sqflite` conserva una única conexión por ruta mientras está abierta (su
comportamiento por defecto); no se añade un gestor de conexiones.

Cuando se apruebe el primer esquema, aumenta la versión y añade un
`onUpgrade` con pasos acumulativos según la versión anterior. `sqflite` llama
a ese mismo callback con versión anterior `0` para una instalación nueva si
no se define `onCreate`. Usa la conexión del callback (que ya se ejecuta en
transacción), conserva los datos y prueba tanto la creación limpia como la
actualización desde una versión anterior. No elimines la base para migrarla.

## Android, pruebas y CI

Android declara el nombre visible **MeloPego**. `com.example.melopego` sigue
siendo el namespace y el ID temporal; aprueba un identificador definitivo antes
de publicar. La versión `1.0.0+1` vive en `pubspec.yaml`: actualiza la versión
visible según la entrega y aumenta el número de compilación en cada APK que se
publique. Ajustes no muestra una versión estática que pueda quedar desfasada.

Flutter fija `minSdk` en 24, `compileSdk`/`targetSdk` en 36 y NDK en
28.2.13676358. El wrapper usa Gradle 9.5.0 con AGP 9.3.1 y Kotlin 2.4.20.
Se conservan los scripts y el JAR del wrapper en Git para reproducir el build
desde un clon. No hay firma de producción. Los directorios de otras
plataformas conservan la plantilla y no reciben soporte.

El splash usa `LaunchTheme`: en API 24–30 centra el logo en el fondo de la
ventana y desde API 31 usa la API nativa SplashScreen. El fondo `#FAFAFA`
coincide con el tema claro de Flutter. El recurso `splash_logo.png` añade
margen transparente al logotipo para respetar la máscara de Android. No
requiere un paquete ni espera artificial y debe comprobarse en arranque en frío.

Los widget tests cubren Inicio, selector y orden de plantillas, navegación,
rutas desconocidas y una pantalla compacta con texto ampliado. Las pruebas de
integración verifican el flujo inicial en Android y la escritura, lectura tras
reabrir y limpieza de un archivo SQLite independiente,
sin tablas de negocio. Todavía no hay lógica de negocio que justifique pruebas
unitarias. Los comandos están en el [README](../README.md).

El workflow [`ci.yml`](../.github/workflows/ci.yml) usa Ubuntu 24.04 y el
mismo Flutter estable que el entorno local. CI usa JDK 21 Temurin en lugar del
OpenJDK 21 local y un emulador Google APIs x86_64 con Android 16 (API 36).
Calidad y APK debug se validan en PR a `main`, push a `main` y ejecución
manual. El job con emulador corre en PR y manualmente para evitar arrancarlo
otra vez en cada push a `main`; el APK debug se guarda como artefacto.

## Pendientes

- Definir y aprobar el formulario de Datos bancarios y su primera migración
  SQLite: una tarjeta con datos comunes y una o ambas modalidades.
  Inicio seguirá mostrando solo el estado vacío hasta que existan registros.
- Aprobar el ID Android y la firma antes de distribuir. Evaluar la política de
  respaldos del sistema antes de guardar información personal.
