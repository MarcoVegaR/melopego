# Estado de Fase 14

| Etapa | Estado | Evidencia / condición para avanzar |
| --- | --- | --- |
| Desarrollo y preparación técnica | **Completada** | Nombre/ID/versión aprobados por el equipo; APK debug candidato compilado; 66 pruebas locales, 11 pruebas Android, formato/análisis aprobados; preparación de firma, ficha, política y recursos documentada |
| Firma y artefactos de producción | **Pendiente del equipo** | El titular genera y custodia la upload key; completa `android/key.properties`; compila y verifica APK/AAB release. Aún no hay artefactos release válidos |
| Validación física | **Pendiente del equipo** | Ejecutar la matriz obligatoria de [`PHYSICAL_TESTS.md`](PHYSICAL_TESTS.md), registrar defectos y evidencias. No reabrir QA 13 salvo defecto nuevo |
| Google Play | **Pendiente de datos externos y autorización** | Cuenta/titular y datos legales, disponibilidad del ID, URL de privacidad, declaraciones y requisitos de cuenta; crear ficha, probar distribución y publicar solo con autorización expresa |

No se creó app en Play Console, no se subió ningún artefacto, no se generó
ninguna clave y no se publicó la aplicación. El requisito de 12 testers durante
14 días solo se determina tras conocer tipo y fecha de creación de la cuenta
personal; no se presume aplicable.

## Evidencia técnica aceptada

- `flutter format --output=none --set-exit-if-changed lib test integration_test`:
  sin cambios requeridos.
- `flutter analyze --fatal-infos`: sin incidencias.
- `flutter test`: 66 aprobadas. En Linux se usó Clang 18.1.3 extraído de forma
  temporal, según el procedimiento ya registrado en `PHASE_13_QA.md`; no se
  instalaron paquetes globales.
- Integración Android local: 11 aprobadas en AVD Android 16/API 36,
  `PAGE_SIZE=16384`. No es resultado de GitHub Actions ni prueba física.
- APK debug candidato pasa `zipalign -P 16 -c`; AAB debug diagnóstico reportó
  `PAGE_ALIGNMENT_16K`; se inspeccionaron segmentos ELF arm64/x86_64.
- Respaldo ficticio entre `com.example.melopego` y
  `com.caracoders.melopego`: `integrity_check=ok`, sin errores de claves
  foráneas y con el registro esperado. No se accedió al perfil QA 12.
- El AVD fue terminado por presión de memoria del host después de concluir la
  suite; no se borró ni reinició. No es un defecto de producto demostrado.

La compilación final release debe volver a comprobar todos los `.so`, el
manifest/ID y el alineamiento del APK/AAB firmado. El reporte de debug no
sustituye ese control.
