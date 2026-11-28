# Datos bancarios de Venezuela

Verificación: **28 de noviembre de 2026**. MeloPego organiza datos ingresados
por el usuario; una validación de formato no verifica la existencia de una
cuenta, la identidad del titular ni la afiliación del teléfono a Pago Móvil.

## Catálogo local

El [listado de participantes del SCCE del BCV (2025)](https://www.bcv.org.ve/system/files/documentos/ibp_activas_en_el_scce_2025.pdf)
enumera 28 códigos. Se contrastó su contenido indexado con la
[transcripción de ericksonmc](https://github.com/ericksonmc/bancos-de-venezuela),
[Alibanca](https://docs.alibanca.com/bancos) y la revisión de
[Cotizave](https://cotizave.com/lista-bancos-venezuela). La descarga directa
del PDF y la consulta directa del [directorio SUDEBAN](https://sudeban.gob.ve/index.php/bancario/)
no se completaron desde este entorno. El catálogo incluye los **27
participantes de destino** del listado, excluido el propio BCV (`0001`),
que aparece como participante institucional, no como banco de clientes.
No equivale a un censo actualizado en tiempo real ni a una matriz de
capacidad por modalidad.

| Código | Institución | Código | Institución |
| --- | --- | --- | --- |
| `0102` | Banco de Venezuela | `0157` | DelSur Banco Universal |
| `0104` | Banco Venezolano de Crédito | `0163` | Banco del Tesoro |
| `0105` | Banco Mercantil | `0166` | Banco Agrícola de Venezuela |
| `0108` | BBVA Provincial | `0168` | Bancrecer |
| `0114` | Bancaribe | `0169` | R4 Banco Microfinanciero |
| `0115` | Banco Exterior | `0171` | Banco Activo |
| `0128` | Banco Caroní | `0172` | Bancamiga |
| `0134` | Banesco | `0173` | Banco Internacional de Desarrollo |
| `0137` | Banco Sofitasa | `0174` | Banplus |
| `0138` | Banco Plaza | `0175` | Banco Digital de los Trabajadores |
| `0146` | Bangente | `0177` | BANFANB |
| `0151` | Banco Fondo Común | `0178` | N58 Banco Digital |
| `0156` | 100% Banco | `0191` | Banco Nacional de Crédito |
| `0601` | Instituto Municipal de Crédito Popular | | |

- Alibanca lista 25 instituciones y no confirma el alcance de su red hacia
  `0166` y `0601`. Se incluyen por su presencia en el SCCE. El
  [IMCP publica cuentas para clientes](https://mippci.gob.ve/instituto-municipal-de-credito-popular-abre-cuentas-para-quienes-opten-a-sus-servicios).
  No se confirmó disponibilidad operativa de Pago Móvil ni alcance por red
  para esas dos entidades.
- El [dataset Alfonzzoj](https://github.com/Alfonzzoj/bancos-venezuela-codigos)
  usa `0007` para el BDT y «Mi Banco» para `0169`. Para el selector se
  prefieren `0175` y R4, consistentes entre BCV y Alibanca. Los nombres
  previos Bicentenario y Mi Banco funcionan como alias de búsqueda.
- `0116` BOD queda fuera: [SUDEBAN documentó la migración al BNC](https://www.mppef.gob.ve/sudeban-informa-que-culmina-el-proceso-de-migracion-e-integracion-entre-el-bod-y-bnc).
  Tampoco se ofrecen `0149` Banco del Pueblo Soberano, `0190` Citibank ni
  `0003` Banco Industrial de Venezuela como destinos vigentes: aparecen en
  listados secundarios/históricos, pero no se confirmó su disponibilidad en
  el listado de referencia. No se reasignan códigos guardados automáticamente.

El enum `VenezuelanBank` es la fuente de ejecución y se consulta sin Internet.
SQLite conserva el código textual, no el índice del enum. Si se retira un
código en una versión futura, la tarjeta muestra el código en lugar del nombre
y se puede editar manteniendo ese código histórico o seleccionando otro. El
selector no ofrece códigos retirados para nuevas tarjetas.

## Validaciones adoptadas

| Campo | Regla y fundamento |
| --- | --- |
| Banco | Selección obligatoria del catálogo. El código se deriva de la opción. |
| Cédula V/E | Número obligatorio, con dígitos después de retirar puntos, espacios, guiones y el prefijo coincidente. [SENIAT](http://contribuyente.seniat.gob.ve/BuscaRif/BuscaRif.jsp) distingue la cédula numérica del RIF; [SAIME](https://www.saime.gob.ve/) distingue cedulación y pasaporte. No se impone una longitud universal ni se inventan ceros. |
| RIF J/G | Nueve dígitos después del prefijo. El portal de SENIAT documenta el formato de nueve dígitos, incluidos ceros iniciales. No se inventan dígitos faltantes ni se verifica el RIF en línea. |
| Pasaporte P | Admite letras, números, espacios y guiones, sin longitud fija. Se recortan bordes y se normaliza a mayúsculas sin quitar una `P` inicial que pueda pertenecer al documento. El número depende del emisor; el [Doc 9303 de OACI](https://www.icao.int/sites/default/files/publications/DocSeries/9303_p4_cons_en.pdf) describe el campo de lectura mecánica, que no se usa como restricción universal del número visual. |
| Teléfono | Prefijos `0412`, `0414`, `0416`, `0422`, `0424` y `0426`, más siete dígitos. [Plan CONATEL publicado por la UIT](https://www.itu.int/dms_pub/itu-t/oth/02/02/T02020000E30002PDFS.pdf), incluida la asignación 422. Se acepta `+58`, `0058` o `58` en el formato internacional y se almacena el formato nacional de once dígitos. Los prefijos no identifican necesariamente al operador actual. |
| Cuenta | CCC de veinte dígitos, sin espacios ni guiones, con prefijo de cuatro dígitos igual al código seleccionado. Contraste: [Alibanca](https://docs.alibanca.com/bancos) y [guía de BDT](https://www.bdt.com.ve/realiza-pagos-y-consulta-de-saldo-via-sms-con-bdt-interactivo). |
| Modalidades | Teléfono o cuenta o ambos; todo valor dado debe pasar su propia validación. [Banesco](https://www.banesco.com/empresas/banca-digital-empresas/pagomovil-empresas/) y [Mercantil](https://www.mercantilbanco.com/mercprod/campaigns/tpago/Tpago_personas.pdf) distinguen los datos de Pago Móvil (teléfono, documento, banco) del número de cuenta para transferir. |
| Opcionales | Titular y alias se recortan. Corriente, Ahorro o No especificado; el tipo desaparece y se borra al retirar el número de cuenta. El título usa el alias o combina banco y titular cuando existe. |

Banesco publica V/E/J para su canal SMS; [una guía que cita a Mercantil](https://2001online.com/servicios/bancos-en-venezuela-ofrecen-diversas-opciones-para-realizar-pago-movil-detalles)
también documenta G/P para el beneficiario. El selector V/E/J/G/P es una
decisión de captura, no una promesa de aceptación por cada canal. No se
extrapolan límites particulares de APIs ni validaciones de apertura de cuentas.

[Box4Dev](https://box4.dev/es/venezuela/validador-ccc) publica un algoritmo
CCC de módulo 10 ponderado. No se confirmó en documentación primaria
venezolana su aplicabilidad a todas las cuentas del catálogo. Esta fase
no bloquea por dígitos de control. No se traslada al CCC venezolano el
algoritmo módulo 11 documentado para el CCC español.
