# Formato de copia y compatibilidad bancaria

Investigación documental consultada el 28 de noviembre de 2026.

## Decisión provisional

Copiar todo y Compartir todo usan el mismo texto plano, con los datos de Pago
Móvil primero y los de transferencia después. Los campos vacíos se omiten; no
se incluyen alias internos, IDs, fechas, montos ni publicidad. Banco y código
van juntos. La identificación usa una etiqueta según su tipo y el prefijo
existente (`V`, `E`, `J`, `G` o `P`). Teléfono y cuenta conservan sus valores
normalizados, sin separadores visuales.

```text
Banco: Banesco (0134)
Cédula: V-12345678
Teléfono: 04120000000
Cuenta: 01340000000000000000
Titular: Persona de prueba
Tipo de cuenta: Corriente
```

Este es el formato **provisional mejor fundamentado**, no una garantía de
reconocimiento en BDVApp, BanescoMóvil o BNC APP. Todavía no se probaron esas
aplicaciones con el portapapeles. El formato cumple la información humana
compartida, evita separadores dentro de los valores y antepone los tres datos
que las fuentes identifican para Pago Móvil: institución, identificación y
teléfono. La línea de cuenta y las complementarias aparecen después.

Compartir campo usa el mismo valor que Copiar campo, sin etiqueta ni prefijo
agregado por la acción. Por ejemplo, el campo Cédula comparte `12345678`;
Copiar todo/Compartir todo lo presenta como `Cédula: V-12345678`.

| Campo individual | Texto copiado/compartido |
| --- | --- |
| Banco | `Banesco` |
| Código bancario | `0134` |
| Cédula | `12345678` |
| Teléfono | `04120000000` |
| Cuenta | `01340000000000000000` |

## Qué documentan las fuentes

### Documentación bancaria oficial

- [BDV: Pegar datos en PagomóvilBDV](https://www.bancodevenezuela.com/realiza-pagomovilbdv-mas-rapido-con-tan-solo-pegar-los-datos/),
  nota del 9 de abril de 2024: copiar desde un mensaje y usar Pegar datos.
  Identifica número de documento, entidad financiera, teléfono y monto, y
  afirma que esos datos pueden aparecer en cualquier orden. No publica una
  gramática completa del texto ni confirma qué hace con líneas adicionales.
- [Servicio PagomóvilBDV](https://www.bancodevenezuela.com/pagomovil/):
  enumera cédula o RIF y teléfono afiliado como datos necesarios; también
  anuncia copiar y pegar desde cualquier aplicación. La publicación no
  especifica si el parser necesita la letra, guiones o etiquetas.
- [Banesco Pago Móvil](https://www.banesco.com/personas/banca-digital-personas/pagomovil/)
  describe los datos del beneficiario como cédula o RIF, teléfono y banco
  destino. Su instrucción separada para **SMS** usa los primeros cuatro dígitos
  de la cuenta destino (ejemplo `0134`), teléfono nacional, literal
  `V`/`E`/`J`, número de documento y monto, en ese orden. Ese contrato de SMS
  no demuestra la gramática de la función Pegar de BanescoMóvil.
- [BanescoMóvil: compartir y pegar datos](https://www.banesco.com/nota-de-prensa/banescomovil-acerca-la-banca-digital-a-los-telefonos-moviles-de-una-manera-rapida-y-segura/)
  informa que la app permite ingresar Pago Móvil digitando o pegando datos y
  compartir datos de cuenta, tipo de cuenta y cédula por mensajería. No publica
  el texto exacto que reconoce el parser.
- [BNC APP: actualización con copiar y pegar](https://www.bncenlinea.com/De-Interes/bnc-app-se-actualiza-para-ofrecer-m%C3%A1s-funcionalidades):
  confirma que se pueden compartir datos propios de Pago Móvil y copiar/pegar
  los datos del beneficiario en Pago Móvil / Emisión / Sin Registrar, sin
  publicar delimitadores o etiquetas aceptadas.
- Las [notas de versión de BNC en Google Play](https://play.google.com/store/apps/details?id=bnc.bncnet.mobile2)
  describen compartir datos de Pago Móvil como texto y pegarlos en la emisión.
  Tampoco especifican la sintaxis.

### Aplicaciones, experiencias públicas y comunidad

- [Cashea: Copiar Datos](https://www.cashea.app/releases/copiar-datos) documenta
  copiar cada dato por separado (banco, cuenta, nombre o RIF) en lugar de
  exigir un texto concatenado. Su [guía de pago de cuotas](https://www.cashea.app/centro-de-soluciones/articulo/pago-de-cuotas)
  indica usar `J` para RIF jurídico, no `V`. Sus [preguntas frecuentes](https://www.cashea.app/preguntas-frecuentes/c/pago-de-cuotas)
  advierten que un RIF copiado incompleto puede perder el último dígito: la
  validación visual del valor pegado importa. Esto es experiencia de Cashea,
  no una especificación compartida por los bancos.
- [LinksVE](https://linksve.com/herramientas/pago-movil) es un ejemplo comercial
  público que prepara texto a partir de banco, teléfono y cédula/RIF. No
  publica pruebas de interoperabilidad con las tres apps objetivo.
- La guía de desarrolladores/comercios venezolanos
  [bprolific](https://bprolific.com/docs/configurar-pago-movil-y-boton-copiar-datos)
  documenta copiar teléfono y cédula por separado. Es una referencia de
  interacción y campos comunes, no de gramática aceptada por un banco.
- El proyecto de GitHub [Alfonzzoj/bancos-venezuela-codigos](https://github.com/Alfonzzoj/bancos-venezuela-codigos)
  mantiene un catálogo de códigos de cuatro dígitos; es referencia comunitaria
  del código, no del parser bancario.
- Los videos comunitarios [de BDV](https://www.youtube.com/watch?v=RLlHEh1yrxA)
  y [de BNC](https://www.youtube.com/shorts/GL65oP1oBgo) muestran emisión
  manual/afiliación. No demuestran el reconocimiento de texto pegado y no se
  usan para afirmar compatibilidad.
- En las reseñas públicas de [BNC en Google Play](https://play.google.com/store/apps/details?id=bnc.bncnet.mobile2)
  hay usuarios que reportan truncamiento al copiar cédulas con puntos,
  barras u otros separadores. Son testimonios aislados, no un contrato
  técnico. Respaldan evitar puntuación añadida dentro de números.

### Conclusiones con distinto nivel de certeza

| Dato o comportamiento | Evidencia | Estado |
| --- | --- | --- |
| Pago Móvil necesita banco, documento/RIF y teléfono | BDV y Banesco oficiales | Documentado |
| BDV Pegar datos admite esos datos sin orden fijo | Nota oficial de BDV (2024) | Documentado para BDV |
| Código de banco de cuatro dígitos | Procedimiento Banesco SMS y catálogo local | Formato de SMS confirmado; parser de texto no confirmado |
| Teléfono nacional `04…` | Ejemplos Banesco SMS y validación actual | Convención bien sustentada; parser de texto no confirmado |
| Letra `V`/`E`/`J` para identificar persona/tipo | Banesco SMS; Cashea requiere `J` para RIF jurídico | Documentado para SMS/Cashea; parser varía o se desconoce |
| Guion `V-` y etiquetas `Banco:` / `Cédula:` | Formato candidato, no descrito por las fuentes del parser | No confirmado |
| Líneas adicionales de cuenta, titular y tipo de cuenta | Banesco comparte detalles de cuenta; Cashea copia cuenta/nombre | Útil para lectura; efecto al pegarlo en Pago Móvil desconocido |
| Texto elegido reconocido por BDVApp, BanescoMóvil y BNC APP | Requiere probar cada app | Pendiente |

No se infiere una gramática universal de un formato SMS, un QR, un ejemplo
comercial o una reseña. En particular, los códigos QR bancarios son distintos
de este texto copiable y no se generan aquí.

## Matriz de pruebas reproducible

Datos ficticios: banco Banesco `0134`, documento `V-12345678`, teléfono
`04120000000`, cuenta `01340000000000000000`, titular `Persona de prueba`,
tipo `Corriente`. No usar montos ni confirmar transacciones.

| Formato | Texto de prueba |
| --- | --- |
| A — Compacto | `0134`<br>`V12345678`<br>`04120000000` |
| B — Etiquetado | `Banco: Banesco (0134)`<br>`Cédula: V-12345678`<br>`Teléfono: 04120000000` |
| C — Completo (candidato de producción) | `Banco: Banesco (0134)`<br>`Cédula: V-12345678`<br>`Teléfono: 04120000000`<br>`Cuenta: 01340000000000000000`<br>`Titular: Persona de prueba`<br>`Tipo de cuenta: Corriente` |
| D — Sin etiquetas | `Banesco`<br>`0134`<br>`V-12345678`<br>`04120000000`<br>`01340000000000000000` |

Estado por aplicación: **no ejecutado**, porque este entorno no tiene las apps
bancarias. No se debe interpretar como compatibilidad:

| Aplicación | A | B | C | D |
| --- | --- | --- | --- | --- |
| BDVApp | Pendiente | Pendiente | Pendiente | Pendiente |
| BanescoMóvil | Pendiente | Pendiente | Pendiente | Pendiente |
| BNC APP | Pendiente | Pendiente | Pendiente | Pendiente |

### Procedimiento manual

1. En un teléfono de prueba, instala/actualiza la aplicación bancaria desde su
   tienda oficial. No compartas credenciales con MeloPego ni con el equipo.
2. En MeloPego, usa una tarjeta ficticia o copia cada bloque de arriba desde
   una nota local. Pega el formato en el campo de beneficiario de Pago Móvil.
3. Registra si la app completa banco, tipo/número de documento y teléfono;
   anota cualquier separador que debas corregir. Prueba por separado los
   formatos A–D y las tres apps.
4. Para el formato C, observa si las líneas opcionales de cuenta, titular y
   tipo interfieren con el reconocimiento. No completes monto, no continúes
   hacia confirmación y no realices pagos.
5. Anota versión de app, modelo/Android, formato, campos reconocidos y texto
   exacto de error. Solo marca una celda como compatible cuando los campos se
   hayan reconocido en esa aplicación; la evidencia de una app no se traslada
   a las otras.
6. Repite B y C con un RIF ficticio, usando `RIF: J-123456789`, para comprobar
   el prefijo y que se conserven los nueve dígitos. No reemplaces `J` por `V`.

Para cédula `E`, RIF `G` o pasaporte, repetirlo con una muestra ficticia
adicional. El formateador actual incluye el prefijo del modelo en el texto
completo y conserva el documento alfanumérico; la copia individual continúa
usando el número normalizado almacenado.
