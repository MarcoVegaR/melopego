# Procedimiento del equipo: de la upload key al rollout

Fase 14 de desarrollo está cerrada. Esta lista cubre actividades de firma,
verificación física y administrativas que ejecuta el titular. No se ha creado
ficha de Play Console ni publicado artefacto. No compartir contraseñas ni claves
privadas con este repositorio.

## 1. Custodiar la clave y producir artefactos

- [ ] Generar la upload key con el comando de [`SIGNING.md`](SIGNING.md);
      custodiar keystore y contraseña por separado.
- [ ] Copiar `android/key.properties.example` a `android/key.properties`,
      completarlo localmente y comprobar `git check-ignore`.
- [ ] Construir APK y AAB release, verificar certificado, `applicationId`,
      `versionName/versionCode`, SDK, permisos, ABIs, alineación 16 KB y todos
      los `.so`; calcular SHA-256 según [`SIGNING.md`](SIGNING.md).
- [ ] Respaldar en almacenamiento controlado los artefactos y su inventario;
      no añadirlos a Git ni GitHub Releases.
- [ ] Comprobar el APK candidato debug en un teléfono separado sin retirar
      `com.example.melopego`; seguir [`PHYSICAL_TESTS.md`](PHYSICAL_TESTS.md).

## 2. Completar identidad legal y política

- [ ] Proporcionar solo en Console los datos de [`DECISIONS.md`](DECISIONS.md);
      elegir cuenta Personal u Organización según titularidad real.
- [ ] Crear la cuenta, completar la verificación que Google solicite y aceptar
      personalmente sus términos/tarifas.
- [ ] Confirmar disponibilidad de `com.caracoders.melopego` en Play Console.
      Si no está disponible, detenerse y acordar un ID antes de crear la ficha.
- [ ] Completar `PRIVACY_POLICY.md` y `docs/privacy-policy/index.html` con los
      datos legales aprobados; publicar la página en URL HTTPS accesible
      mundialmente. Pages aún requiere habilitación manual; no activar con
      campos placeholder.

## 3. Configurar Play Console y prueba interna

- [ ] Crear la app para el ID aprobado y enrolar en Play App Signing; Google
      genera/custodia la app-signing key. Mantener separada la upload key.
- [ ] Cargar el AAB firmado a Internal testing; completar ficha en español,
      categoría Productividad, gratis, Venezuela y contacto/política.
- [ ] Revisar la instalación servida por Play y comprobar actualización desde
      un build anterior del mismo canal/package. No instalar firma distinta
      encima de datos que se deban preservar.
- [ ] Completar la matriz física bloqueante. La prueba entre IDs ya aprobada no
      se repite salvo cambio relevante; una nueva transferencia entre teléfonos
      se ejecuta conforme a su caso en la guía.

## 4. Declaraciones y requisitos condicionados

- [ ] Declarar anuncios “No”, acceso de app sin login y audiencia conforme a la
      intención real; completar IARC con respuestas veraces.
- [ ] Revisar `DATA_SAFETY.md` frente al AAB/SDKs final y responder el formulario
      bajo responsabilidad del titular.
- [ ] Completar declaración Financial features; revisar la propuesta “no ofrece
      funciones financieras” con el alcance real de la app.
- [ ] Completar dirección/teléfono, estado de trader y cualquier otra sección
      solo cuando aplique al titular, país y reglas que muestre Console.
- [ ] Confirmar si la cuenta personal y su fecha de creación activan el closed
      test de 12 testers/14 días y verificación física. No presumir que aplica
      ni contar emuladores.

## 5. Autorizar producción

- [ ] Si el requisito de cuenta personal aplica, mantener 12 testers reales
      opt-in durante 14 días continuos, completar la solicitud de producción y
      verificar dispositivo conforme a Console.
- [ ] Revisar ficha, política pública, declaraciones, artefacto/hash y notas
      `1.0.0`; confirmar países, precio y rollout.
- [ ] Autorizar explícitamente el rollout. Sin esa autorización, mantener
      Internal testing/draft; no lanzar producción.

La distribución principal aprobada es Google Play. No subir APK/AAB a GitHub
Releases ni publicar fuera del canal autorizado.
