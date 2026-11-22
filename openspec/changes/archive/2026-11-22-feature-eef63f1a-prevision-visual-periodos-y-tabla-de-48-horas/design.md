# Design

## Context

La previsión diaria ya guarda `estadoCielo`, `probPrecipitacion`, `viento`, `rachaMax` y
`cotaNieve` por periodo, pero `TarjetaDia` los pinta con `DatoLinea` dentro de un
`ExpansionTile`: etiqueta a la izquierda y valor sin ancho flexible a la derecha. Las
descripciones largas desbordan. La tabla de 48 horas usa `DataTable` con una primera
columna «Día» que solo se rellena en la primera fila de cada jornada.

AEMET envía además `temperatura.dato` y `sensTermica.dato` con las horas 06, 12, 18 y 24;
los dos parsers actuales los ignoran. Ver `proposal.md` para la motivación y
`specs/prevision-municipal/spec.md` para el contrato.

Este change se implementa después de `inicio-visual` y reutiliza `EscenaCielo` y
`FlechaViento`.

## Goals / Non-Goals

**Goals:**

- Hacer visible y legible el detalle por periodos sin desbordamientos.
- Aprovechar las muestras de temperatura de 06/12/18/24 que ya llegan de AEMET.
- Eliminar la columna «Día» de la tabla de 48 horas y sustituirla por bandas de día.
- Mantener el mismo aspecto en tema claro y oscuro y en móvil/escritorio.

**Non-Goals:**

- Cambiar el gráfico de temperatura y precipitación de 48 horas.
- Añadir llamadas nuevas a AEMET o modificar la caché.
- Rediseñar las tablas diarias de estación.
- Introducir un paquete de tablas o una dependencia nueva.

## Decisions

### Muestras de temperatura tipadas

Se añade `MuestraTemperatura` con `hora` (`int`) y `valor` (`double?`) y dos listas a
`DiaPrevision`: `temperaturasHora` y `sensacionesHora`. Los parsers leen:

- JSON: `dia['temperatura']['dato']` y `dia['sensTermica']['dato']`, con `hora` y
  `value`.
- XML: los hijos `<dato hora="06">valor</dato>` de `<temperatura>` y `<sens_termica>`.

Los valores ausentes o no numéricos se descartan sin romper el día.

**Alternativa descartada:** reutilizar `PeriodoValor` con `periodo: '06'`. Funciona, pero
mezcla periodos horarios con periodos de precipitación y hace más fácil confundir las
horas con rangos.

### Construcción pura de los periodos visibles

Una función pura `periodosVisibles(DiaPrevision)` devuelve entre uno y dos periodos
principales:

- Si existen `00-12` y `12-24`, se usan esos.
- Si solo existe `00-24`, se usa ese.
- Si no hay periodos completos, se usa el que tenga más datos.

Para cada periodo se combinan cielo, probabilidad, viento, racha y cota de nieve. Se
descartan los bloques de 6 h para el resumen de lluvia/viento porque duplican la
información; esos bloques se usan solo en la franja visual de cielo y temperatura.

**Alternativa descartada:** mostrar los siete periodos que puede enviar AEMET. Es
redundante y alarga la tarjeta sin aportar un vistazo mejor.

### Tarjeta de día en tres capas

1. **Cabecera**: día, fecha, escena del cielo, máxima/mínima, sensación, probabilidad y
   viento principal.
2. **Franja de seis horas**: cuatro columnas (06, 12, 18, 24) con el icono del bloque
   correspondiente y la temperatura muestreada. Si no hay muestras, la franja no se
   pinta.
3. **Periodos**: una fila por periodo visible, con icono, descripción (máximo dos líneas
   y `Tooltip` con el texto completo), probabilidad, flecha de viento, velocidad y
   racha.

El resto (humedad, UV, cota de nieve, rachas si no caben) queda en un `ExpansionTile`
«Más datos». `DatoLinea` deja de usarse para valores largos; si se conserva, su valor
pasa a `Flexible` con `softWrap`.

**Alternativa descartada:** mantener el `ExpansionTile` como única vía y solo arreglar
el overflow. Resuelve el defecto, pero no el objetivo de que los periodos se vean de un
vistazo.

### Tabla de 48 horas con bandas de día

Se sustituye el `DataTable` por una tabla propia:

- Cabecera fija de columnas una sola vez.
- Una banda por día, con el ancho total de la tabla y color `surfaceContainerHigh`,
  texto en `primary` y `Semantics` con el día completo.
- Filas de hora con celdas de ancho fijo y alineación por columna.
- Todo dentro de un `SingleChildScrollView` horizontal; la tabla no gestiona scroll
  vertical propio porque vive en el `ListView` de la pantalla.

Las columnas son las mismas que hoy menos «Día»: Hora, Cielo, Temp., Sens., Hum., Prec.,
P. prec., Nieve, P. nieve, Viento y Racha. La banda de día sustituye la identificación
por fila.

**Alternativa descartada:** fusionar «Día» y «Hora» en una celda. Es mucho menos código,
pero mantiene una columna ancha y no consigue la fila resaltada que se pide.

### Formatos y estados

- Las temperaturas usan `formatearTemperatura`; las probabilidades y el viento, los
  formateadores existentes.
- Si falta la descripción de un periodo, se muestra «Sin descripción del cielo».
- Si falta el viento, se muestran los demás datos y no se pinta la flecha.
- La franja de 6 h omite las muestras ausentes; si no queda ninguna, desaparece.
- Los iconos llevan `Tooltip` y `Semantics` en español.

## Risks / Trade-offs

- **La tarjeta crece en vertical** → la franja de 6 h es compacta y el detalle secundario
  queda en el desplegable; se prueba con siete días en un móvil.
- **La tabla propia puede desalinear columnas** → anchos fijos por columna y tests de
  render a 320 dp y 900 dp.
- **Los fixtures antiguos no traen `dato`** → los tests de parsers aceptan listas vacías
  y se añaden casos con y sin muestras.
- **La hora 24 puede confundir** → se etiqueta como «24 h» y se explica en el texto de
  ayuda que corresponde al final del día.
- **Dependencia de `EscenaCielo`/`FlechaViento`** → se implementa después de
  `inicio-visual`; si el widget cambia de nombre, se ajusta la importación sin cambiar
  los datos.

## Migration Plan

- Sin migración de datos persistidos.
- Los parsers son tolerantes: si `dato` no existe, las listas quedan vacías y la UI
  mantiene el comportamiento actual.
- Rollback: revertir el change; no hay estado nuevo en `shared_preferences`.
- Verificación con `flutter analyze` y `flutter test`, y prueba manual en Android y
  Linux con tema claro y oscuro.
