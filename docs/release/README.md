# Fase 14 — cierre de preparación técnica

**Estado diferenciado al 30 de noviembre de 2026**

| Etapa | Estado |
| --- | --- |
| Desarrollo y preparación técnica | **Completada**: identidad y versión configuradas, firma release exige una upload key externa, recursos/documentación preparados; 66 pruebas locales y 11 pruebas Android aprobadas; APK debug candidato compilado y validado |
| Firma y artefactos de producción | **Pendiente del equipo**: generar/custodiar upload key, completar `android/key.properties`, construir y verificar APK/AAB release |
| Validación física | **Pendiente del equipo**: seguir [`PHYSICAL_TESTS.md`](PHYSICAL_TESTS.md); emulación aprobada no reemplaza las pruebas marcadas físicas |
| Google Play | **Pendiente**: disponibilidad del ID, cuenta, datos legales, declaraciones, requisitos condicionales y autorización de publicación |

El nombre aprobado es **MeloPego**, ID `com.caracoders.melopego`, versión
`1.0.0+1`, categoría Productividad, gratuita, sin anuncios/compras, en español,
con Venezuela como mercado inicial. No hay autenticación, backend ni
sincronización remota. La disponibilidad/reserva del ID debe verificarse en
Play Console. La aplicación **no está publicada**.

## Evidencia y artefactos locales

- APK debug de pruebas: `build/app/outputs/flutter-apk/app-debug.apk`;
  paquete `com.caracoders.melopego`, `1.0.0+1`, 231,630,728 bytes, certificado
  Android Debug, SHA-256
  `23df69d60b00d7c637b01f9971aa33d44099929cd0977bcd180e6783614af7cb`.
  Compilado el 30-nov-2026 10:32:40 -0400 desde el árbol local basado en
  `e78cea02091724e99aa7ea8de971cdc61cf5723a` más los cambios de Fase 14
  documentados aquí. Certificado SHA-256:
  `50e0a941d3918ae55db15b0f3bf0abd562f8f383bffe47bcb240d5c1fd22ee9e`.
  Es solo para pruebas; está ignorado por Git.
- APK release antiguo: `build/app/outputs/flutter-apk/app-release.apk`, del
  30-nov-2026 09:28:39 -0400, firmado con Android Debug, **no distribuir**.
  Puede seguir presente aunque una compilación release falle; validar fecha,
  package y certificado. No se eliminó.
- No existe APK release firmado con upload key ni AAB de producción.
- La evidencia 16 KB y la auditoría de recursos están en
  [`PLAY_REQUIREMENTS.md`](PLAY_REQUIREMENTS.md) y
  [`ASSET_MANIFEST.md`](ASSET_MANIFEST.md). La integración Android corrió
  localmente; no atribuirla a CI.

## Documentación

- [`SIGNING.md`](SIGNING.md): procedimiento único para clave, APK/AAB, firma,
  package/version, alineación, bibliotecas y hashes.
- [`PHYSICAL_TESTS.md`](PHYSICAL_TESTS.md): matriz física consolidada A/B/C.
- [`ASSET_MANIFEST.md`](ASSET_MANIFEST.md) y
  [`STORE_LISTING.md`](STORE_LISTING.md): recursos y ficha comercial.
- [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md), [`DATA_SAFETY.md`](DATA_SAFETY.md),
  [`PLAY_REQUIREMENTS.md`](PLAY_REQUIREMENTS.md): política y declaraciones.
- [`DECISIONS.md`](DECISIONS.md): decisiones de producto aprobadas y datos
  legales/administrativos que aporta el titular.
- [`PUBLISH_CHECKLIST.md`](PUBLISH_CHECKLIST.md): secuencia desde la cuenta del
  titular hasta autorizar publicación.
- [`ROADMAP.md`](ROADMAP.md): estado de cierre y pendientes.

No cargar artefactos en Git, GitHub Releases o Google Play durante este cierre.
Usar nombres de archivo versionados e inequívocos para copias de entrega:
`MeloPego-1.0.0+1-android-debug-testing.apk` (solo pruebas),
`MeloPego-1.0.0+1-android-upload-signed.apk` (entrega QA local, firmada con la
upload key) y `MeloPego-1.0.0+1-android-play.aab` (AAB firmado con upload key
para enviar a Play; Google firma los APK que distribuye con su app-signing key).
