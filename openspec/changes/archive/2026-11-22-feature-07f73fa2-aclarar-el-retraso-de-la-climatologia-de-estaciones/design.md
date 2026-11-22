# Design

## Context

`ObservacionRepositorio.climatologia` pide `dias + 4` días hasta hoy y se queda con los
siete más recientes; `_TablaClimatologia` muestra una nota fija («Pueden llegar con unos
días de retraso») sin indicar el periodo ni la última fecha disponible. AEMET documenta
en sus preguntas frecuentes (4.2) que las climatologías diarias validadas se publican
con un retraso de aproximadamente cuatro días. Ver `proposal.md` y el delta de
`observacion-estaciones`.

## Goals / Non-Goals

**Goals:**

- Explicar sin ambigüedad por qué faltan los últimos días.
- Mostrar el periodo exacto que cubre la tabla.
- Dejar el retraso documentado en un único sitio y poder testear la ventana de consulta.

**Non-Goals:**

- Rellenar los días pendientes con observación horaria.
- Cambiar el número de días mostrados ni los parsers.
- Añadir nuevas fuentes o dependencias.

## Decisions

1. **Constante y ventana en el repositorio.**
   - `ObservacionRepositorio` expone `static const retrasoPublicacionAemet =
     Duration(days: 4)`.
   - La ventana solicitada pasa a `dias - 1 + retrasoPublicacionAemet + 2 días de
     margen` (12 días con los valores actuales), manteniendo `hasta = hoy` y el recorte
     a los siete valores más recientes. El margen absorbe variaciones puntuales del
     retraso sin cambiar el número de días mostrados.
   - Se añade un reloj inyectable (`DateTime Function() reloj = DateTime.now`) para que
     los tests fijen la fecha y comprueben la ventana sin depender del día real.
   - Alternativa descartada: pedir siempre 30 días; funciona, pero oculta la relación
     entre el retraso documentado y la ventana y descarga más datos de los necesarios.

2. **Formato del periodo en `lib/core/utilidades/formato.dart`.**
   - `formatearRangoDias(DateTime desde, DateTime hasta)` produce «Del jueves 12 al
     miércoles 18 de noviembre» cuando comparten mes, «Del jueves 30 de octubre al
     miércoles 5 de noviembre» al cruzar mes y «El jueves 12 de noviembre» si es un solo
     día. Al cruzar años incluye ambos años.
   - Se apoya en `intl` con `es_ES`, igual que el resto de formatos, y capitaliza solo la
     primera letra.

3. **Widget propio y aviso contextual.**
   - `_TablaClimatologia` se extrae a
     `lib/features/estaciones/ui/widgets/tabla_climatologia.dart` como
     `TablaClimatologia`, con `dias` y un `hoy` opcional (por defecto `DateTime.now()`)
     para los tests.
   - La cabecera muestra «Últimos días» y debajo el periodo cubierto con
     `formatearRangoDias`.
   - Si el último día disponible es anterior a ayer, se muestra un aviso con el icono de
     información y el texto: «AEMET publica la climatología validada con unos 4 días de
     retraso. Los datos posteriores al <última fecha> aún no están validados.» Si el
     último día es ayer o hoy, el aviso no aparece.
   - El aviso usa `surfaceContainerHigh`/`onSurfaceVariant` del tema, sin colores
     literales, y no bloquea la tabla ni la observación horaria.
   - Alternativa descartada: mantener el texto genérico; es precisamente lo que genera
     la duda del usuario.

4. **Tests.**
   - Unitarios de `formatearRangoDias` (mismo mes, cruce de mes, cruce de año, un solo
     día).
   - Test del repositorio con `MockClient` y reloj fijo: comprueba que la petición cubre
     la ventana esperada y que se devuelven los siete días más recientes ordenados,
     incluido el caso con menos de siete disponibles.
   - Widget test de `TablaClimatologia`: con datos que acaban cuatro días antes de `hoy`
     aparecen el periodo y el aviso; con datos que acaban ayer aparece el periodo y no el
     aviso.

## Risks / Trade-offs

- **El retraso real supera los cuatro días** → la UI muestra el periodo real y el aviso
  sigue siendo cierto; el margen de dos días evita perder un séptimo día por
  variaciones pequeñas.
- **El retraso se reduce** → se muestran igualmente los últimos siete días disponibles,
  sin necesidad de cambiar el código.
- **Fechas sin hora** → la climatología de AEMET llega como `yyyy-MM-dd`; se compara por
  día local y nunca por hora, evitando falsos «pendientes» por zonas horarias.
- **Duplicación de comparaciones de fecha** → la comparación se encapsula en el propio
  widget para no depender de otros changes en curso.

## Migration Plan

Sin migración de datos. La caché de climatología dura 30 minutos y la clave
`idema:dias` no cambia; la primera consulta tras actualizar puede devolver la ventana
anterior hasta que expire, sin efecto visible más allá del aviso.
