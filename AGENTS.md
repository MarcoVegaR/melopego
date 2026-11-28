# Guía de trabajo para agentes

Lee [docs/PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md) antes de trabajar. Allí se
documentan el alcance, las decisiones confirmadas, las propuestas y las
validaciones pendientes de **MeloPego**. La configuración técnica y el flujo de
CI se describen en [docs/PROJECT_BASELINE.md](docs/PROJECT_BASELINE.md).

- Trabaja por incrementos pequeños y dentro del alcance autorizado. Define
  objetivo, restricciones, criterios de aceptación y plan antes de implementar.
  Consulta al equipo cuando una decisión relevante de producto, UX o
  arquitectura siga abierta.
- Prioriza código sencillo, mantenible y legible para un equipo que aprende
  Flutter y Dart. Separa responsabilidades y reutiliza componentes cuando haya
  una necesidad concreta. Evita abstracciones y patrones prematuros.
- Android es la única plataforma soportada. Agrupa código por funcionalidad
  (Feature-first), usa estado nativo de Flutter, GoRouter, SQLite con `sqflite`
  y Material Design 3 con el tema claro Violet. Evita capas de arquitectura,
  gestores globales o nuevas dependencias sin una necesidad comprobable.
- Escribe el código preferiblemente en inglés: clases `PascalCase`, miembros
  `camelCase` y archivos `snake_case`. La interfaz está en español. Utiliza
  únicamente datos ficticios en pruebas, ejemplos y documentación.
- Prefiere capacidades del SDK cuando sean suficientes. Antes de añadir una
  dependencia, explica qué resuelve, compara alternativas con ejemplos
  prácticos y verifica su compatibilidad con el entorno real.
- Mantén el producto local y utilizable sin conexión. Protege los datos
  personales: usa almacenamiento privado, pide permisos mínimos, evita
  incluirlos en logs y comparte únicamente por acción explícita del usuario.
- Trata los mockups como referencias. Si contradicen un requisito confirmado,
  señala la discrepancia antes de implementar. Prioriza accesibilidad y rapidez
  en las acciones de buscar, copiar y compartir.
- Conserva el trabajo existente y evita cambios ajenos a la tarea. Solicita
  autorización antes de realizar cambios destructivos.
- Trabaja directamente en `main` salvo indicación expresa del equipo.
  Deja los cambios locales para que el equipo los verifique. No hagas commit
  ni push hasta recibir autorización explícita para esos cambios.
- Mantén las pruebas. Ejecuta `dart format --output=none --set-exit-if-changed lib test integration_test`,
  `flutter analyze --fatal-infos`, `flutter test` y `flutter build apk --debug`.
  Para pruebas Android, identifica el dispositivo con `flutter devices` y
  ejecuta `flutter test integration_test -d <id>`. Al cerrar cada etapa, indica
  los resultados, los archivos cambiados, las decisiones y lo pendiente.
