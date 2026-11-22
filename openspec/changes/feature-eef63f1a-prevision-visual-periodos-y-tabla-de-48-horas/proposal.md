# Proposal

## Why

El detalle por periodos de la previsión diaria está escondido en un desplegable y se
pinta como una lista de etiqueta/valor. Cuando AEMET publica descripciones largas como
«Muy nuboso con lluvia escasa», el valor no tiene ancho flexible y desborda la tarjeta.
Además, la tabla de 48 horas dedica una columna entera al día, que queda vacía en casi
todas las filas y resta espacio a los datos.

Hay una oportunidad clara: AEMET ya envía muestras de temperatura a las 06, 12, 18 y
24 horas en la previsión diaria, pero el parser las descarta. Podemos usarlas para dar
contexto térmico a los periodos sin inventar datos.

## What Changes

- Incorporar al modelo y a los parsers de previsión diaria las muestras de temperatura y
  sensación de las 06, 12, 18 y 24 horas cuando AEMET las publique.
- Rediseñar la tarjeta de día para que el detalle por periodos sea visual: cielo,
  descripción, probabilidad de precipitación, viento con flecha y racha por periodo,
  con textos que envuelven o recortan sin desbordar.
- Añadir una franja compacta de temperatura cada seis horas (06, 12, 18 y 24 h) como
  apoyo al vistazo del día.
- Sustituir la columna «Día» de la tabla de 48 horas por bandas de día resaltadas a todo
  el ancho, manteniendo el desplazamiento horizontal y la identificación del cambio de
  día.
- Reutilizar `EscenaCielo` y `FlechaViento` del change `inicio-visual` para mantener el
  mismo lenguaje visual.
- Actualizar las pruebas de parsers, de la tarjeta de día y de la tabla horaria.

## Capabilities

### New Capabilities

<!-- Ninguna. -->

### Modified Capabilities

- `prevision-municipal`: la previsión diaria presenta el detalle por periodos de forma
  visual y añade las muestras de temperatura cada seis horas; la previsión de 48 horas
  identifica el día con una banda resaltada en lugar de una columna exclusiva.

## Impact

- `lib/core/models/prevision.dart`: nuevas muestras de temperatura/sensación.
- `lib/core/api/prevision_parser.dart` y `prevision_xml_parser.dart`: lectura de los
  `dato` de 06/12/18/24.
- `lib/features/prevision/ui/widgets/tarjeta_dia.dart`: nueva presentación de periodos.
- `lib/features/prevision/ui/widgets/tabla_horas.dart`: tabla con bandas de día.
- Posible utilidad pura para construir los periodos a partir de `DiaPrevision`.
- `test/`: parsers, tarjeta de día, tabla de 48 horas y estados sin datos.
- Depende de los widgets compartidos creados en `inicio-visual`; se implementa después
  de archivarlo.
- Sin cambios en la API de AEMET, en la caché ni en el proxy. Afecta a todas las
  plataformas.

## Fuera de alcance

- Las tarjetas de Inicio y la tablas de estación; tienen sus propios changes.
- El gráfico de temperatura y precipitación de 48 horas, que ya funciona.
- Cambiar la fuente de datos, añadir nuevas llamadas a AEMET o modificar la caché.
- Sustituir `DataTable` en las tablas diarias de estación; solo se cambia la tabla
  horaria de previsión.
- El README, las capturas y la licencia MIT; van en el change de documentación.
