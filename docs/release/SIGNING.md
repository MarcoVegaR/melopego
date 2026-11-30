# Firma Android y procedimiento de artefactos

## Estado y separación de claves

El equipo aún no ha generado la upload key. No se guardaron claves ni
contraseñas. Gradle configura la firma `release` únicamente desde
`android/key.properties`; si falta el archivo, una propiedad o el keystore,
detiene el build con un mensaje explícito y **no** usa Android Debug.

Se recomienda Play App Signing: la upload key firma el APK de entrega local y
el AAB enviado a Play; Google custodia la app-signing key y firma los APK que
Play genera/distribuye. No instalar un APK upload-signed encima de una versión
instalada desde Play si el certificado difiere: Android puede rechazar la
actualización. Antes de cambiar canales, revisar las reglas de firma de Play y
respaldar/restaurar datos locales mediante el flujo soportado; no desinstalar ni
borrar instalaciones que contengan datos QA.

## Procedimiento único (desde la raíz del repositorio)

Requisitos ya disponibles en el entorno usado: JDK (`keytool`, `jarsigner`),
Flutter, Android SDK Build Tools 36.0.0, NDK y `bundletool` 1.18.3. No guardar
ningún secreto en comandos, historial, Git, chat o artefactos CI.

### 1. Generar y custodiar la upload key — equipo

En una máquina de custodia:

```bash
mkdir -p "$HOME/.keys/melopego"
keytool -genkeypair -v \
  -keystore "$HOME/.keys/melopego/melopego-upload.jks" \
  -alias melopego-upload \
  -keyalg RSA -keysize 4096 -validity 10000
```

`keytool` solicitará las contraseñas de forma interactiva. El titular elige
valores propios, verifica el certificado y hace copias seguras de la clave y
credenciales por separado. La clave privada no se sube al repositorio.

### 2. Crear y completar configuración local

```bash
cp android/key.properties.example android/key.properties
```

Editar localmente (no compartir el contenido). Propiedades esperadas:

```properties
storeFile=/ruta/absoluta/melopego-upload.jks
keyAlias=melopego-upload
storePassword=<contraseña elegida localmente>
keyPassword=<contraseña elegida localmente>
```

Comprobar exclusiones antes de compilar:

```bash
git check-ignore -v android/key.properties
git check-ignore -v "$HOME/.keys/melopego/melopego-upload.jks"
git status --short
```

Ambos `git check-ignore` deben mostrar una regla de `android/.gitignore`.
No usar `git add -f` para secretos.

### 3. Compilar

```bash
flutter build apk --release
flutter build appbundle --release
```

Rutas de salida Flutter:

```text
build/app/outputs/flutter-apk/app-release.apk
build/app/outputs/bundle/release/app-release.aab
```

Si un build falla, no asumir que un archivo preexistente en esa ruta se acaba de
generar. Verificar fecha, ID, firma y hashes de ambos resultados.
Si existe el APK antiguo descrito en `README.md`, verificar primero que sea el
artefacto Debug heredado y mover **solo ese archivo** fuera del directorio de
salida antes de compilar; no borrar otros artefactos:

```bash
mkdir -p "$HOME/melopego-release/legacy"
mv build/app/outputs/flutter-apk/app-release.apk \
  "$HOME/melopego-release/legacy/app-release-debug-signed-legacy.apk"
```

### 4. Verificar firma, identidad, versión y SDK

```bash
"$ANDROID_HOME/build-tools/36.0.0/apksigner" verify --verbose --print-certs \
  build/app/outputs/flutter-apk/app-release.apk
jarsigner -verify -verbose -certs \
  build/app/outputs/bundle/release/app-release.aab
"$ANDROID_HOME/build-tools/36.0.0/aapt" dump badging \
  build/app/outputs/flutter-apk/app-release.apk | head -8
java -jar /ruta/a/bundletool-all-1.18.3.jar dump manifest \
  --bundle=build/app/outputs/bundle/release/app-release.aab --module=base
```

Confirmar `com.caracoders.melopego`, versionName `1.0.0`, versionCode `1`,
minSdk 24 y targetSdk 36. El certificado de APK debe ser el certificado upload
que el equipo espera, **nunca** `CN=Android Debug`. Anotar la huella pública
SHA-256 para el inventario de distribución. `jarsigner` debe indicar que el
AAB está verificado.

### 5. Verificar alineación 16 KB y bibliotecas nativas

APK:

```bash
"$ANDROID_HOME/build-tools/36.0.0/zipalign" -c -P 16 -v 4 \
  build/app/outputs/flutter-apk/app-release.apk
unzip -l build/app/outputs/flutter-apk/app-release.apk | grep 'lib/.*\\.so$'
```

AAB:

```bash
java -jar /ruta/a/bundletool-all-1.18.3.jar dump config \
  --bundle=build/app/outputs/bundle/release/app-release.aab | grep PAGE_ALIGNMENT
```

El AAB debe decir `PAGE_ALIGNMENT_16K`. Para inspeccionar **cada** biblioteca
ELF nativa del APK, extraerlas a un directorio temporal y revisar los segmentos
`LOAD` con `llvm-readelf` del NDK:

```bash
tmp=$(mktemp -d)
unzip -q build/app/outputs/flutter-apk/app-release.apk 'lib/*/*.so' -d "$tmp"
unzip -q build/app/outputs/bundle/release/app-release.aab 'base/lib/*/*.so' -d "$tmp/aab"
READELF="$ANDROID_HOME/ndk/28.2.13676358/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf"
find "$tmp/lib" -name '*.so' -print -exec "$READELF" -lW {} \;
find "$tmp/aab/base/lib" -name '*.so' -print -exec "$READELF" -lW {} \;
```

Verificar que el `Align` de cada segmento `LOAD` de ambos artefactos sea al
menos `0x4000` (16 KB); investigar cualquier excepción antes de distribución.
No extrapolar el muestreo previo de debug a release.

### 6. Crear hashes e inventario con nombres inequívocos

Tras aprobar las verificaciones:

```bash
mkdir -p "$HOME/melopego-release/1.0.0+1"
cp build/app/outputs/flutter-apk/app-release.apk \
  "$HOME/melopego-release/1.0.0+1/MeloPego-1.0.0+1-android-upload-signed.apk"
cp build/app/outputs/bundle/release/app-release.aab \
  "$HOME/melopego-release/1.0.0+1/MeloPego-1.0.0+1-android-play.aab"
sha256sum "$HOME/melopego-release/1.0.0+1/"*
```

Guardar hash, tamaño, fecha, applicationId/version, certificado upload y
responsable en el inventario privado aprobado por el equipo. No añadir estos
artefactos a Git ni GitHub Releases. El APK `upload-signed` es para QA local;
el AAB `android-play.aab` se entrega a Play Console. Los APK descargados desde
Play se firman con la app-signing key de Google y pueden tener certificado
distinto.

## Futuras actualizaciones y cambios de canal

Mantener el mismo applicationId y subir `versionCode` en cada publicación;
proteger y conservar la upload key conforme a las opciones de recuperación
oficiales de Play. No reemplazarla ni perderla sin seguir el proceso de Play.
Play App Signing permite que Google conserve la clave que firma instalaciones
de Play. Una instalación directa local puede llevar otra firma; Android no
permite actualización in-place si la firma no coincide. No desinstalar una app
con datos para cambiar de canal sin un plan de respaldo/restauración probado y
consentido por el usuario.
