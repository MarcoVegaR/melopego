# Política de privacidad de MeloPego

**BORRADOR — no publicar sin completar los campos entre corchetes y aprobación
del responsable legal.**

**Última actualización propuesta:** [fecha de aprobación]

**Responsable:** [nombre legal de persona o entidad que publicará MeloPego]
**Contacto de privacidad:** [correo que será atendido]
**Aplicación:** MeloPego para Android

## Qué datos trata MeloPego

MeloPego permite que cada persona guarde en el dispositivo datos que decide
introducir: nombres o alias, direcciones, teléfonos, identificaciones, datos
bancarios o de otros medios de pago, texto libre, favoritos y categorías.
También puede guardar imágenes, PDF y metadatos de documentos seleccionados por
el usuario. Estos datos pueden ser personales, financieros o incluir
identificadores oficiales. No introduzcas contraseñas, PIN, códigos de
autenticación ni códigos de seguridad de tarjetas.

## Almacenamiento y uso

Los registros y las copias privadas de adjuntos se guardan dentro del
almacenamiento privado de MeloPego en el dispositivo. La app no utiliza cuenta,
backend propio, sincronización en nube, anuncios ni analítica en la versión
descrita por este borrador. La información se usa para guardar, organizar,
buscar, mostrar, copiar y compartir los elementos que el usuario selecciona.

MeloPego no añade cifrado a la base SQLite local ni a las copias locales de
imágenes/PDF. La protección local depende del almacenamiento aislado del
sistema Android y de la seguridad del dispositivo. Los respaldos portátiles
que crea el usuario sí se cifran con AES-256-GCM y una contraseña que MeloPego
no conserva.

## Selección de archivos y cámara

Cuando eliges una imagen o PDF, Android muestra el selector del sistema.
MeloPego copia el archivo elegido al almacenamiento privado para que siga
disponible aunque elimines el original de la galería. Cuando solicitas tomar
una foto, se abre la cámara por esa acción. La app no analiza documentos con
OCR ni carga imágenes a un servidor.

## Copiado, compartición y respaldos

Copiar un campo o registro coloca el contenido elegido en el portapapeles del
sistema. Compartir texto, una imagen, un PDF o un respaldo abre el menú nativo
de Android y entrega únicamente el elemento que elegiste a la aplicación
receptora que selecciones. La aplicación receptora o el servicio de
almacenamiento que elijas puede tratarlo según su propia política.

La restauración reemplaza los registros, categorías y documentos actuales
después de tu confirmación. El archivo de respaldo y su contraseña deben
conservarse por separado. MeloPego no recibe ni puede borrar las copias que
decidas guardar o compartir fuera de la aplicación.

## Red, terceros y anuncios

En la versión descrita, MeloPego no mantiene servidores, no crea perfiles de
usuario y no envía automáticamente el contenido a un desarrollador o proveedor
de analítica. No contiene anuncios. Android puede abrir otras aplicaciones
para compartir, seleccionar archivos o tomar fotografías según tu acción.

## Retención y eliminación

Los datos permanecen en el dispositivo hasta que los elimines desde MeloPego,
borras los datos de la aplicación o la desinstalas. Eliminar un registro o
documento elimina su copia privada asociada cuando ya no se usa, pero no borra
el archivo original que seleccionaste. Las copias exportadas, recibidas o
almacenadas en otras aplicaciones deben eliminarse allí.

## Contacto y cambios

Para consultas sobre privacidad, escribe a **[correo de privacidad pendiente]**.
El responsable legal y este contacto deben coincidir con la identidad del
desarrollador mostrada en Google Play. Esta política se actualizará si cambian
las funciones, dependencias o prácticas de tratamiento.

---

Antes de publicar: reemplazar todos los corchetes, determinar los datos
identificativos del responsable, confirmar la lista de SDKs/permisos del AAB
final, revisar la política con el equipo legal y servirla por HTTPS en una URL
pública, mundialmente accesible y no editable por visitantes.

Lista única de los datos legales/administrativos pendientes y condiciones por
tipo de cuenta: [`DECISIONS.md`](DECISIONS.md). No introducirlos en Git.
