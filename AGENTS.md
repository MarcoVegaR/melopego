# Guía de trabajo para agentes

Lee [docs/PROJECT_CONTEXT.md](docs/PROJECT_CONTEXT.md) antes de trabajar. Allí se
documentan el alcance, las decisiones confirmadas, las propuestas y las
validaciones pendientes de Melopego.

- Trabaja por incrementos pequeños y dentro del alcance autorizado. Define
  objetivo, restricciones, criterios de aceptación y plan antes de implementar.
  Consulta al equipo cuando una decisión relevante de producto, UX o
  arquitectura siga abierta.
- Prioriza código sencillo, mantenible y legible para un equipo que aprende
  Flutter y Dart. Separa responsabilidades y reutiliza componentes cuando haya
  una necesidad concreta. Evita abstracciones y patrones prematuros.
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
- Valida los cambios de código con análisis estático y las pruebas pertinentes.
  Al cerrar cada etapa, indica qué validaste, qué archivos cambiaste, por qué
  tomaste las decisiones técnicas relevantes y qué sigue pendiente.
