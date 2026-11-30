# MeloPego

Aplicación móvil para guardar, organizar y compartir información de uso
frecuente. Se desarrolla como proyecto de aprendizaje con Flutter. El flujo
inicial incluye el splash nativo, Inicio y seis plantillas.
Puedes crear, consultar, editar y eliminar **Datos bancarios** (transferencias y
Pago Móvil), **Dirección**, **Datos de facturación**, **Texto libre** y **Otros
medios de pago** (Zelle, Binance Pay, PayPal y Otro), y **Documentos**:
comprobantes de pago y documentos personales con imágenes o PDF. Las
validaciones y el almacenamiento funcionan sin red.
Marca con la estrella las tarjetas que quieras ver primero en **Favoritos**
de Inicio. Las demás quedan en **Mis registros**. Tarjetas conserva un solo
listado cronológico. Crea categorías en **Ajustes → Categorías**, desde un
formulario o desde el detalle. Cada registro puede tener una categoría;
eliminarla deja sus registros sin categoría y conserva sus favoritos.

Puedes abrir una tarjeta, copiar sus datos, compartirlos con el menú nativo
de Android o pulsar **Nuevo registro** para crear otra. Desde el detalle
también puedes copiar o compartir campos individuales. Las categorías y
favoritos quedan dentro de MeloPego.

Documentos conserva copias privadas de los archivos. En Ajustes puedes revisar
el espacio utilizado, crear un respaldo cifrado con contraseña y restaurar un
respaldo validado. La contraseña no se guarda; Android excluye los datos de las
copias automáticas del sistema. Recuerda que perder la contraseña impide abrir
el respaldo.

En **Inicio** y **Tarjetas**, usa **Buscar registros** para encontrar datos
por nombre, categoría, documento, teléfono, identificador o contenido. Puedes
combinar la búsqueda con los filtros de plantilla, categoría y favoritos.
Cada pantalla conserva sus criterios durante la sesión. La búsqueda funciona
sin conexión y las consultas no se guardan.
Texto libre copia y comparte exactamente el contenido guardado. MeloPego abre
en otra aplicación los enlaces de ubicación y PayPal.Me solo cuando pulsas
la acción correspondiente. Las tarjetas de pago guardan datos de recepción.

## Preparar el entorno

- Flutter **3.50.1 estable** (incluye Dart **3.14.0**).
- JDK **21**. Android SDK: plataforma **36**, Build Tools **36.0.0**, Platform
  Tools y NDK **28.2.13676358**. Instálalos desde Android Studio o `sdkmanager`.
- Un emulador (API 36 recomendada para reproducir CI) o un teléfono Android con
  depuración USB. Android es la única plataforma soportada.

```bash
git clone https://github.com/MarcoVegaR/melopego.git
cd melopego
flutter doctor -v
flutter doctor --android-licenses
flutter pub get
flutter devices
flutter run -d <id-android>
```

Sustituye `<id-android>` por el identificador que muestra `flutter devices`,
por ejemplo `emulator-5554`.

## Validar y compilar

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --fatal-infos
flutter test
flutter test integration_test -d <id-android>
flutter build apk --debug
```

`flutter test` no necesita un dispositivo. Las pruebas de `integration_test/`
ejecutan en Android la navegación, la migración, la reapertura de SQLite y el
flujo de acceso rápido desde Inicio en bases aisladas con datos ficticios.
La suite comprueba la migración a SQLite v6, la conservación de los tipos,
el portapapeles Android y la persistencia de categorías y favoritos.
Verifica el dispositivo y el usuario Android de destino; usa preferentemente
un emulador, dispositivo o perfil dedicado a pruebas. Para elegir un perfil
Android, añade `--device-user <id-usuario>`. Flutter desinstala la app al
terminar la integración por defecto; `--no-uninstall` evita esa desinstalación
como protección adicional. El APK debug se genera en
`build/app/outputs/flutter-apk/app-debug.apk`.

## Código y CI

Flutter y Dart con Material Design 3 (`material_ui`), GoRouter y SQLite
(`sqflite`); sin servidor ni cuentas de usuario. `lib/app/` reúne el router y
el tema, `lib/features/` contiene las pantallas por funcionalidad y `lib/core/`
contiene el widget compartido y la apertura de SQLite.

[GitHub Actions](https://github.com/MarcoVegaR/melopego/actions) ejecuta calidad
y build debug en PR a `main`, pushes a `main` y ejecuciones manuales. La suite
en emulador se ejecuta en PR y manualmente.

- [Contexto del producto](docs/PROJECT_CONTEXT.md)
- [Línea base técnica](docs/PROJECT_BASELINE.md)
- [Resultados y pendientes de QA integral (Fase 13)](docs/PHASE_13_QA.md)
- [Límites, riesgos y recuperación de respaldos](docs/BACKUP_RESTORE.md)
- [Preparación de primera distribución — Fase 14](docs/release/README.md)
- [Hoja de ruta de MeloPego](docs/ROADMAP.md)
- [Política de privacidad (borrador)](docs/privacy-policy/)
- [Catálogo y validaciones bancarias](docs/VENEZUELAN_BANKING_RULES.md)
- [Copia y uso compartido por WhatsApp](docs/WHATSAPP_SHARING.md)
- [Formato y compatibilidad bancaria](docs/BANK_CLIPBOARD_COMPATIBILITY.md)
