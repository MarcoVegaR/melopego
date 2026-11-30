# Inventario de recursos de Google Play

Fuentes oficiales consultadas: [requisitos de recursos gráficos](https://support.google.com/googleplay/android-developer/answer/9866151),
30 de noviembre de 2026. Las capturas deben representar la experiencia real y
no deben contener datos personales ni textos promocionales engañosos.

| Recurso | Archivo | Requisitos | Estado |
| --- | --- | --- | --- |
| Icono Play | `docs/release/assets/play-icon-512.png` | PNG RGBA 512×512, ≤1 MiB | 512×512, RGBA, 165,271 bytes; derivado del logotipo suministrado de 192×192. Revisar marca; sustituir por máster de alta resolución/vectorial si existe |
| Feature graphic | `docs/release/assets/feature-graphic-1024x500.png` | PNG 24-bit/JPEG, 1024×500, sin alpha | 1024×500, RGB, 100,103 bytes; revisar corte/copy/marca |
| Inicio | `docs/release/assets/screenshots/01-inicio.png` | Captura real 1080×1920, RGB; ≤8 MiB | Dos registros demostrativos ficticios en `com.caracoders.melopego`, AVD API 36 de 16 KB |
| Plantillas | `docs/release/assets/screenshots/02-plantillas.png` | Captura real 1080×1920, RGB; ≤8 MiB | Selector real con seis plantillas |
| Detalle de texto | `docs/release/assets/screenshots/03-detalle-texto.png` | Captura real 1080×1920, RGB; ≤8 MiB | Datos ficticios y acciones de copiar/compartir |
| Documento | `docs/release/assets/screenshots/04-documento.png` | Captura real 1080×1920, RGB; ≤8 MiB | Adjunto marcado “FICTICIO · NO VÁLIDO” |

## Textos alternativos (≤140 caracteres)

- `01-inicio.png`: Inicio con registros demostrativos ficticios.
- `02-plantillas.png`: Selector real con seis plantillas para guardar información.
- `03-detalle-texto.png`: Detalle de instrucciones ficticias con copiar y compartir.
- `04-documento.png`: Visor con un archivo de ejemplo claramente marcado como no válido.

El texto corto/largo, categoría, idioma, mercado, precio y propuesta IARC están
en [`STORE_LISTING.md`](STORE_LISTING.md); las notas de lanzamiento están en
[`../../CHANGELOG.md`](../../CHANGELOG.md). Data Safety y declaración
financiera están en [`DATA_SAFETY.md`](DATA_SAFETY.md); la política legal
requiere los campos descritos en [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md).
Las capturas se tomaron en `MeloPego_Phase14_16K`, perfil de prueba 0, con
`getconf PAGE_SIZE=16384`. Se usaron únicamente datos ficticios; no se utilizó
ni modificó QA 12. No hay etiquetas “QA” o “smoke” en la app capturada. El
equipo debe aprobar el estilo/branding y el mock documental antes de subirlos,
y reemplazar el icono por un máster de más resolución si dispone de él. No se
retocó la interfaz para simular funciones inexistentes.

El requisito para teléfonos es 2–8 capturas entre 320 y 3.840 px por lado y
≤8 MiB cada una. Las cuatro capturas 1080×1920 (9:16) cumplen tamaño, formato y
peso. Icono y feature graphic cumplen dimensiones/formato. No se han cargado
recursos a Play Console; la aprobación gráfica final corresponde al equipo.
