# Design

## Context

`ObservacionRepositorio` ordena las observaciones y la climatología de más antigua a más
reciente. `ObservacionController.ultima` devuelve `_observaciones.last` y `GraficoHoras`
dibuja la serie de izquierda a derecha en orden cronológico. Las tablas
`_TablaObservaciones`, `TablaResumenReciente` y `TablaClimatologia` reciben ese orden y
lo pintan tal cual.

La tarjeta «Ahora en» usa `_Dato` con `width: 158` dentro de un `Wrap`. En un móvil de
360 dp, el ancho útil dentro de la tarjeta es de unos 288 px; dos datos necesitan 324 px,
así que se apilan. Ver `proposal.md` para la motivación y
`specs/observacion-estaciones/spec.md` para el contrato.

## Goals / Non-Goals

**Goals:**

- Leer las tablas de estación de más reciente a más antiguo sin romper el gráfico ni
  `ultima`.
- Mantener correctas las etiquetas de periodo y el aviso de validación.
- Conseguir al menos dos columnas de datos actuales en 320 dp y tres o cuatro en anchos
  mayores, sin desbordamientos.

**Non-Goals:**

- Cambiar el orden de los datos en el repositorio o en el controlador.
- Modificar el gráfico de temperatura y precipitación.
- Cambiar las columnas o los datos de las tablas.
- Tocar las tarjetas de Inicio o la previsión municipal.

## Decisions

### Orden descendente solo en la capa de presentación

Se añade una función pura `masRecientePrimero<T>(List<T>, DateTime Function(T))` que
devuelve una copia ordenada de más reciente a más antiguo. Las tablas la usan; el
controlador, el repositorio y el gráfico siguen con el orden ascendente.

**Alternativa descartada:** invertir la lista en el repositorio. Rompería `ultima`, el
gráfico y cualquier otro consumidor que espere orden cronológico.

### Periodo y día más reciente sobre el conjunto completo

En las tablas diarias se calcula primero la lista descendente y se usa:

- `formatearRangoDias(ordenados.last.fecha, ordenados.first.fecha)` para el periodo.
- `ordenados.first.fecha` como día más reciente para el aviso de validación.

Así la etiqueta «Del … al …» sigue siendo correcta y el aviso de retraso no se dispara
por mirar la última fila pintada.

**Alternativa descartada:** invertir solo el `for` de las filas y dejar `dias.first` /
`dias.last` como estaban. La etiqueta del periodo quedaría al revés y el aviso de
validación usaría el día equivocado.

### Rejilla de datos actuales extraída y pública

Se extrae `RejillaDatosActuales` a
`lib/features/estaciones/ui/widgets/rejilla_datos_actuales.dart`, con un modelo pequeño
`DatoActual` (icono, etiqueta, valor). El widget usa `LayoutBuilder`:

- Ancho menor de 520 dp: 2 columnas.
- De 520 a 719 dp: 3 columnas.
- 720 dp o más: 4 columnas.

El ancho de cada celda es `(anchoDisponible - separación * (columnas - 1)) / columnas`.
Cada celda reduce el padding, permite dos líneas en la etiqueta y una en el valor con
`ellipsis`. La tarjeta «Ahora en» pasa sus ocho datos a la rejilla.

**Alternativa descartada:** un `GridView` dentro de la tarjeta. Añade scroll anidado y
`shrinkWrap`; un `Wrap` con anchos calculados es más simple y suficiente.

### Cabecera de «Ahora en» a prueba de nombres largos

El título «Ahora en {ubicación}» se envuelve en `Expanded` y la hora se mantiene a la
derecha. Así un nombre de estación largo no empuja la hora fuera de la tarjeta.

## Risks / Trade-offs

- **Celdas de 120 px en móviles muy estrechos** → padding compacto, etiqueta a dos líneas
  y valor con `ellipsis`; tests a 320 dp.
- **El orden descendente puede confundir con el gráfico** → la tabla lleva el título
  «Últimas horas» y el gráfico mantiene su eje temporal; se puede añadir «Más reciente
  arriba» como texto de apoyo si la revisión visual lo pide.
- **El aviso de climatología depende del día más reciente** → tests con listas
  descendentes y con el último día anterior a ayer.
- **Duplicar la ordenación en tres tablas** → se centraliza en la función pura y se
  prueba una vez; cada tabla solo calcula sus etiquetas.

## Migration Plan

- Sin migración de datos ni cambios de API.
- Rollback: revertir el change; no hay estado persistido nuevo.
- Verificación con `flutter analyze` y `flutter test`, y prueba manual en Android y
  Linux con tema claro y oscuro.
