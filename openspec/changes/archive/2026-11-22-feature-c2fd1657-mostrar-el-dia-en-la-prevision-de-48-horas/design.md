# Design

## Context

La pestaña «48 horas» compone `GraficoHoras` y `TablaHoras` con `HoraPrevision.fechaHora`.
La tabla usa una columna «Hora» con `HH:00` y el gráfico rotula el eje cada seis horas
con la hora, sin información del día. `formato.dart` ya tiene `formatearHoraDato`, que
distingue «Hoy» y «Ayer», y `formatearFechaCorta`/`formatearFechaLarga` con `intl`.
Ver `proposal.md` para la motivación y el delta de `prevision-municipal` para el
comportamiento exigido.

## Goals / Non-Goals

**Goals:**

- Que el usuario identifique de un vistazo el día de cada tramo de la serie de 48 h.
- Que el cambio de día a las 00:00 se vea tanto en la tabla como en el gráfico.
- Resolverlo con utilidades puras y testeables, sin tocar modelos ni red.

**Non-Goals:**

- Cambiar el rango, el número de horas ni la fuente de datos.
- Añadir navegación entre días o un selector de jornada.
- Rediseñar la tabla o el gráfico más allá de las marcas de día.

## Decisions

1. **Formateadores en `lib/core/utilidades/formato.dart`.**
   - `formatearDiaRelativo(DateTime fecha, {DateTime? referencia})` devuelve «Hoy,
     sábado 22 de noviembre», «Mañana, domingo 23 de noviembre» o «Lunes 24 de
     noviembre», comparando días locales (no horas).
   - `formatearHoraConDia(DateTime fecha, {DateTime? referencia})` para tooltips:
     «Hoy 14:00», «Mañana 02:00» o «Lun 24, 08:00».
   - `esMismoDia(DateTime a, DateTime b)` como comparación reutilizable; se usa también
     en `formatearHoraDato` para eliminar la comparación repetida.
   - El parámetro `referencia` (por defecto `DateTime.now()`) permite tests
     deterministas sin depender del reloj real.
   - Alternativa descartada: calcular los textos dentro de los widgets; impediría
     testear el formato sin montar la UI.

2. **Cabecera con los días y columna «Día» en la tabla.**
   - `TablaHoras` calcula los días distintos de `horas` y muestra en la cabecera del
     bloque «Hoy, sábado 22 · Mañana, domingo 23» (o el rango real si empieza más
     adelante).
   - Se añade una primera columna «Día». Solo la primera fila de cada jornada muestra la
     fecha corta; el resto la deja vacía. La fila de las 00:00 es la que estrena día y
     lleva además un fondo suave (`surfaceContainerHigh`) para marcar el corte.
   - Alternativa descartada: varias `DataTable`, una por día; cada tabla calcula anchos
     propios y las columnas quedarían desalineadas entre bloques. La columna «Día»
     mantiene una sola tabla y el desplazamiento horizontal actual.

3. **Medianoche en el gráfico.**
   - En `GraficoHoras`, el eje inferior pasa a `interval: 1` y `getTitlesWidget` decide
     qué etiquetas dibuja: cada seis horas la hora (`06h`, `12h`…), y en las 00:00 una
     etiqueta de dos líneas con el día corto y la hora (`sáb 22` / `00h`). Se omite la
     etiqueta de seis horas en el mismo índice para no solapar.
   - Se aplica el mismo criterio al gráfico de precipitación para que ambos ejes
     coincidan.
   - Alternativa descartada: una franja de días separada sobre el gráfico; añade un
     widget nuevo y no resuelve la lectura dentro del propio eje.

4. **Tooltips con día.**
   - Los tooltips del gráfico usan `formatearHoraConDia` para que al tocar un punto se
     vea «Mañana 03:00» y no solo «03:00».

5. **Tests.**
   - Unitarios de `formatearDiaRelativo`, `formatearHoraConDia` y `esMismoDia` con fechas
     fijas.
   - Widget test de `TablaHoras` con 26 horas que cruzan medianoche: comprueba la
     cabecera con los dos días, que la fecha aparece solo en la primera fila de cada
     jornada y que las 00:00 es la primera fila del día nuevo.

## Risks / Trade-offs

- **Etiquetas de medianoche solapadas en el gráfico** → se dibuja una sola etiqueta por
  índice y se omite la de seis horas cuando coincide; el ancho del gráfico ya es
  desplazable.
- **Zona horaria** → todas las comparaciones usan fecha local, igual que el resto de la
  app; no se convierten las horas de AEMET.
- **Tabla más ancha** → la columna «Día» añade ancho, pero la tabla ya es desplazable
  horizontalmente y no se recorta ninguna columna existente.
- **Textos relativos cerca de medianoche** → la cabecera se calcula al construir el
  widget; si la app queda abierta al cambiar el día, se actualiza en la siguiente
  recarga o navegación, como el resto de fechas relativas.

## Migration Plan

No hay migración de datos ni cambios de API. El cambio entra con la app y se puede
revertir sin afectar a la caché de previsión existente.
