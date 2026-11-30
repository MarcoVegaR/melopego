# Guía de validación previa a distribución

Ejecutar con la versión/artefacto anotado y **solo datos ficticios**. No
desinstalar `com.example.melopego`, no borrar datos de aplicaciones ni usar el
perfil QA 12. El APK debug de esta fase es independiente porque su ID es
`com.caracoders.melopego`; instalarlo no reemplaza la app anterior. No completar
pagos ni transacciones financieras.

Registrar por ejecución: fecha, modelo/arquitectura, RAM, Android/API, canal y
certificado/build, `applicationId`, pasos, resultado, defectos y evidencia
redactada. No capturar ni compartir información real.

## A — Bloquea la publicación

| Caso | Qué hacer | Resultado esperado y evidencia | Bloquea |
| --- | --- | --- | --- |
| Teléfono real, instalación/uso esencial | Copiar el APK debug de `README.md` al teléfono e instalar tocando el archivo, o con `adb install build/app/outputs/flutter-apk/app-debug.apk` tras `adb devices`. Permitir instalación desde esa fuente si Android lo solicita. Abrir Inicio, Tarjetas, Documentos y Ajustes; crear, editar, buscar, copiar y borrar datos ficticios; cerrar y reabrir. No desinstalar ninguna app existente. | Navegación y persistencia correctas; registrar modelo/API, package/version, certificado, capturas redactadas. El ID nuevo instala una app separada de `com.example.melopego`; no migra automáticamente sus datos. Al menos un teléfono real. | Sí |
| Compatibilidad de Android | La suite de integración ya cubrió Android 16/API 36. Revisar la matriz del proyecto para APIs 24–35 y splash pre-12; ejecutar en emulador compatible si da evidencia equivalente, y usar teléfono real solo para una configuración/version física representativa. No repetir cada caso cubierto por la suite. | Arranque, navegación y CRUD sin crash; splash visible en API 24–30. Adjuntar resultados por API/arquitectura y diferenciar emulador de teléfono. | Sí: cubrir soporte declarado y minSdk/splash |
| Cámara | En documento ficticio, abrir “Tomar foto”, cancelar y comprobar que no agrega archivo; volver a tomar, guardar, reiniciar y abrirlo. | Cancelación limpia; foto persiste y se ve tras reiniciar. Evidencia del flujo en dispositivo con cámara. | Sí |
| Galería e importación | Importar imagen ficticia con selector Android, guardar, cerrar/reabrir; eliminar el original de prueba solo si es seguro y verificar la copia privada; borrar el registro y confirmar que el original no se altera. | Adjunto continúa disponible; borrado no altera el original. Capturas/resultado y hash si procede. | Sí |
| PDF, imagen y gestos | Importar PDF ficticio de varias páginas e imagen; abrir a tamaño completo, desplazarse entre páginas, acercar/alejar y volver; repetir tras reiniciar. | Todas las páginas legibles, gestos no atrapados, sin crash ni pérdida. Evidencia de visor y modelo/API. | Sí |
| WhatsApp como receptor | Enviar texto/campo, tarjeta completa, imagen y PDF ficticios mediante share sheet a un receptor QA autorizado; comprobar cada recepción y abrir adjuntos. Cancelar cualquier acción no deseada. | Texto/contenido y tipos de archivo llegan como se eligió; confirmar recepción en ambos extremos. No inferir recepción por el solo hecho de abrir el share sheet. | Sí si se anuncia/usa compartir como flujo principal (recomendado antes del primer release) |
| Respaldo y restauración | Crear respaldo ficticio, transferirlo por canal QA a otra instalación/teléfono; probar contraseña incorrecta y archivo truncado, luego restauración válida. | Casos inválidos se rechazan sin alterar destino; válido restaura registros, categorías, favoritos y adjuntos. Registrar `integrity_check`, conteos y hashes de adjuntos. No repetir la prueba aprobada entre IDs salvo cambio en respaldo/restore. | Sí antes de declarar función backup lista |
| Memoria baja (riesgo QA13-01) | En dispositivo de RAM limitada y datos ficticios, crear/restaurar varios tamaños escalonados, acercándose al límite documentado sin superar intencionalmente el espacio disponible. Medir RAM/tiempo y revisar base/archivos tras cada ciclo. | Sin cierre ni pérdida; `integrity_check=ok`, sin huérfanos. Si falla, conservar datos de prueba aislados, logs redactados y no repetir con datos reales. | Sí para cerrar el riesgo P2 antes de publicación |
| Accesibilidad esencial | Activar TalkBack; navegar destinos, crear/cancelar formulario, operar botones de copiar/compartir, menú, confirmación de borrado y controles de respaldo; probar tamaño de fuente aumentado. | Orden/etiquetas comprensibles, foco visible, acciones esenciales alcanzables sin gesto inaccesible. Grabar breve evidencia y defectos. | Sí |
| Instalación desde Play/internal track | Cuando haya AAB disponible, instalar desde Play Internal testing sin reemplazar instalación previa; verificar firma/canal y actualizar desde otra build Play de versionCode menor. | Instalación y actualización aceptadas; registrar certificados/canal/versiones. No instalar APK con firma diferente sobre datos que se deban conservar. | Sí antes del rollout público |

### Evidencia automatizada ya aceptada (no repetir)

- 11 pruebas de integración Android pasaron localmente en AVD Android 16/API
  36, `PAGE_SIZE=16384`, el 30-nov-2026. Cubrieron navegación, SQLite,
  migraciones, CRUD, búsqueda, documentos y backup/restore. No es CI ni prueba
  física.
- La restauración ficticia entre `com.example.melopego` y
  `com.caracoders.melopego` ya pasó en instalación aislada: SQLite íntegra, sin
  errores FK y con registro esperado. Repetir solo si cambia el formato/código
  de respaldo o se requiere probar una ruta distinta de transferencia.
- No se consideran aprobadas cámara real, WhatsApp receptor, TalkBack físico,
  hardware de poca RAM ni matriz de teléfonos.

## B — Solo si se anuncia compatibilidad externa

| Caso | Qué hacer | Resultado esperado y evidencia | Bloquea |
| --- | --- | --- | --- |
| BDVApp | Con datos ficticios, pegar teléfono, identificación, cuenta y texto completo en campos equivalentes; no confirmar ni enviar transacción. | Registrar versión de app/campo y si el contenido se reconoce, con captura redactada. | Solo si se anuncia compatibilidad |
| BanescoMóvil | Mismo procedimiento, sin operar. | Matriz por campo, captura redactada. | Solo si se anuncia compatibilidad |
| BNC APP | Mismo procedimiento, sin operar. | Matriz por campo, captura redactada. | Solo si se anuncia compatibilidad |
| PayPal.Me | Solo si la ficha promete apertura fiable: abrir enlace ficticio controlado, comprobar destino y salir sin pagar/iniciar sesión. | URL correcta, aplicación destino y captura. | Solo si se anuncia apertura fiable; si no, omitir promesa |
| Otros receptores/canales | Probar cada combinación nombrada en ficha/marketing, con datos ficticios. | Registrar receptor, versión y resultado efectivo, no solo invocación del intent. | Solo para la afirmación anunciada |

La ficha actual no anuncia interoperabilidad bancaria ni funcionamiento
garantizado de PayPal.Me; estas pruebas pueden diferirse mientras se mantenga
esa limitación explícita.

## C — Recomendables o diferibles

| Caso | Qué hacer | Resultado esperado y evidencia | Bloquea |
| --- | --- | --- | --- |
| Pulido visual menor | Revisar alineación, recortes y textos en tamaños/pantallas adicionales. | Lista breve; no esconder acciones ni degradar legibilidad. | No, salvo que afecte uso esencial |
| Accesibilidad adicional | Explorar elementos decorativos/recorridos no esenciales y contraste fuera de casos esenciales. | Defectos priorizados y pasos reproducibles. | No, salvo barrera esencial |
| Optimización no crítica | Perfilar solo si se observa lentitud o consumo anormal. | Mediciones comparables, sin regresiones funcionales. | No |
| Video promocional | Producir solo si el equipo lo desea y refleja funciones reales. | Recurso revisado por marca. | No |

## Plantilla de resultados

| Fecha | Modelo/RAM | Android/API | Build/package/firma | Caso | Resultado | Evidencia/defecto |
| --- | --- | --- | --- | --- | --- | --- |
| Completar | Completar | Completar | Completar | Completar | Aprobado / defecto / no probado | Ruta de evidencia redactada |

El AVD dedicado anterior fue terminado por el OOM killer del host después de
completar la suite. No borrar ni reiniciar perfiles para recuperar evidencia.
