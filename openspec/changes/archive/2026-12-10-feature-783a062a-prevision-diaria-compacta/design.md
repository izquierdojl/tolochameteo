# Design

## Context

Ver `proposal.md` para la motivación y el delta de `prevision-municipal` para el
comportamiento exigido. La pantalla actual vive en
`lib/features/prevision/ui/prevision_pantalla.dart` y concentra tres piezas:

- La cabecera del municipio, que mezcla identidad y resumen de hoy.
- `_ContenidoDiario`, que pinta una `TarjetaDia` por día.
- `TarjetaDia`, que muestra todos los datos a la vez y usa un `ExpansionTile`
  interno para «Más datos del día».

`PrevisionController` ya expone `diaria`, `horaria`, `pestana`, `cargandoDiaria`,
`errorDiaria` y sus equivalentes horarios. No hace falta cambiar el controlador,
el repositorio ni los modelos: el cambio es de presentación.

## Goals / Non-Goals

**Goals:**

- Una sola aparición del tiempo de hoy: sin tarjeta de identidad, dentro de la
  primera tarjeta del listado.
- Tarjetas compactas y homogéneas, con viento del día, y un único detalle
  expandible por día, plegado por defecto.
- Mostrar la fuente y la actualización en un pie visible en ambas pestañas.
- Conservar todos los datos disponibles, sin duplicarlos, y sin desbordar a 320 px
  de ancho.

**Non-Goals:**

- No se cambia la pestaña horaria, el gráfico ni la tabla de 48 horas.
- No se añade estado nuevo al controlador ni persistencia de la expansión.
- No se reorganiza la cabecera de pantalla, el selector de favoritos ni el diseño
  de escritorio.
- No se modifican parsers, caché, red ni dependencias.

## Decisions

### 1. Sin tarjeta de identidad; pie de fuente y actualización

La tarjeta de identidad del municipio se elimina. El municipio se identifica en el
desplegable de favoritos, que ya muestra «nombre (provincia)». La fuente y la
actualización se muestran en un `PiePrevision` al final del `ListView`, con los
datos de la pestaña activa:

```text
pestana == 0  ->  controlador.diaria
pestana == 1  ->  controlador.horaria
```

El pie pinta una sola línea centrada, `labelSmall`, con la fuente y
`formatearActualizado`; si no hay datos en la pestaña activa, no se pinta. La
estrella para alternar favorito desaparece de Previsión: los favoritos se gestionan
desde Inicio y Explorar. Los estados de carga y error siguen en
`_ContenidoDiario` y `_ContenidoHorario`.

**Alternativa descartada:** mantener una cabecera solo de identidad. Se descartó
porque el nombre ya está en el desplegable y la tarjeta seguía ocupando espacio sin
aportar información nueva.

### 2. Un único `ExpansionTile` por día

`TarjetaDia` pasa a ser una `Card` con un `ExpansionTile` cuyo `title` es el
resumen compacto y cuyos `children` son el detalle completo. Se configura con
`tilePadding: EdgeInsets.zero`, `childrenPadding`, `shape: Border()` y
`collapsedShape: Border()` para que el tile no añada divisores ni paddings propios
del tema. No hay expansores anidados.

El estado de expansión lo gestiona el propio `ExpansionTile`. No se usa
`PageStorageKey`: al cambiar de municipio el listado pasa por el estado de carga y
las tarjetas se desechan, con lo que la nueva previsión empieza plegada. Al
recargar el mismo municipio sin perder la lista, el estado se conserva porque el
árbol de widgets mantiene el `State` del tile.

**Alternativa descartada:** `AnimatedSize` o un `bool` propio en `TarjetaDia`.
Añade código y hay que replicar semántica y animación que `ExpansionTile` ya
ofrece.

### 3. Resumen compacto con barra de rango semanal

El `title` del tile contiene:

```text
+-----------------------------------------------------------+
| Hoy · 10 dic  [gota 80%] [flecha 20]    14 / 2  [escena 34] |
| 9C [========#=========] 15C                               |
+-----------------------------------------------------------+
| chevron de ExpansionTile a la derecha                     |
```

- Una sola línea con `Hoy`/`Mañana`/día de la semana y fecha corta (`d MMM`) a
  la izquierda. A la derecha, en este orden, probabilidad, viento, máxima/mínima
  y escena de 34 px.
- El viento muestra solo la flecha de dirección y la velocidad; el rumbo textual
  y la unidad quedan en el `Semantics` y en el detalle por periodos.
- Indicadores solo si AEMET los publica; sin guiones.
- El título y el bloque derecho usan `FittedBox(fit: BoxFit.scaleDown)` y se
  reparten el ancho; el bloque queda anclado a la derecha.
- Barra de rango debajo, a todo el ancho disponible.

El resumen queda en una línea de datos y una barra; la tarjeta ronda los 85-90 px
lógicos.

La barra se implementa en
`lib/features/prevision/ui/widgets/rango_termico_semanal.dart` con dos piezas:

- `RangoTermico`: mínimo y máximo de la semana y `fraccion(valor)` con `clamp`.
- `rangoTermicoSemanal(List<DiaPrevision>)`: función pura que recoge todas las
  máximas y mínimas no nulas y devuelve `null` si no hay rango real.
- `BarraRangoTermico`: pinta una pista con `surfaceContainerHigh` y un segmento
  con degradado `tempMin -> tempMax`, posicionado con `LayoutBuilder`. Si falta
  la máxima o la mínima del día, o no hay rango semanal, no se pinta. Añade un
  `Semantics` con el rango del día y el de la semana.

`_ContenidoDiario` calcula el rango una vez y lo pasa a las siete tarjetas.

**Alternativa descartada:** micrográfico con `fl_chart` o `CustomPaint`. La barra
aporta contexto sin añadir una dependencia visual ni el coste de un gráfico por
tarjeta; las muestras de 6 h ya viven en el detalle.

### 4. Contenido del detalle sin duplicados

El detalle se ordena así, omitiendo cada bloque si no hay datos:

1. Descripción textual del cielo.
2. «Por periodos» con las tarjetas de periodo existentes (cielo, probabilidad,
   viento, racha y cota).
3. «Temperatura cada 6 h» con la franja existente.
4. «Más datos del día»: racha del día, sensación, humedad y UV; si no hay
   periodos, también la cota del día.

El viento del día vive en el resumen; los periodos muestran su propio viento y
racha. `_PildorasResumen` desaparece: la probabilidad y el viento ya están en el
resumen y el resto de datos pasa al detalle. `_MasDatos` deja de ser un
`ExpansionTile` y se convierte en el bloque final del detalle. Humedad, UV,
sensación y cota aparecen una sola vez.

### 5. Hoy resaltado

La tarjeta con `indice == 0` usa un borde `primary` sutil y el título «Hoy» en
color primario. No se cambia el fondo de la tarjeta para no romper la paleta
pine/ochre/moss ni el contraste en tema oscuro.

### 6. Archivos y tests

- `prevision_pantalla.dart`: sin tarjeta de identidad, pie al final, cálculo del
  rango semanal y paso a las tarjetas.
- `widgets/pie_prevision.dart`: fuente y actualización testeables.
- `widgets/tarjeta_dia.dart`: resumen compacto con viento, `ExpansionTile` y
  detalle.
- `widgets/rango_termico_semanal.dart`: helper puro y barra.
- `test/tarjeta_dia_test.dart`: plegado por defecto, expansión, viento del día,
  textos largos, ausencia de periodos/muestras y barra.
- `test/pie_prevision_test.dart`: fuente, actualización y ausencia de datos.
- `test/prevision_pantalla_test.dart`: siete tarjetas, pie al final y estados de
  carga/error sin tarjeta de identidad.
- `test/rango_termico_test.dart`: cálculo del rango, nulos y rango degenerado.

Los tests de widget se montan a 320 px de ancho, con `AppTheme.claro` y
`initializeDateFormatting('es_ES')`, para detectar desbordamientos.

## Risks / Trade-offs

- **Ocultar datos tras un toque reduce el descubrimiento** -> el chevron de
  `ExpansionTile` y el título «Hoy»/detalle visible mantienen la affordance; la
  tarjeta sigue mostrando los datos clave.
- **El resumen puede desbordar a 320 px** -> los indicadores van en un `Wrap` con
  `Expanded` para la columna izquierda y tests de widget al ancho mínimo.
- **La barra de rango puede exagerar un día extremo de la semana** -> es contexto
  visual, no una predicción; se oculta si falta la máxima/mínima o no hay rango.
- **El estado de expansión se pierde al cambiar de municipio** -> es el
  comportamiento deseado: cada municipio empieza plegado.
- **La fuente/actualización cambia al cambiar de pestaña** -> es intencionado;
  el pie muestra la fuente de los datos de la pestaña activa y se oculta sin datos.
- **Quitar la tarjeta de identidad deja el municipio solo en el desplegable** -> el
  flujo normal es tener favoritos; la estrella para gestionarlos sigue en Inicio y
  Explorar.
- **El pie queda al final del scroll** -> es la ubicación pedida; la actualización
  ya no compite con la previsión y la fuente sigue disponible en el pie.

## Migración y despliegue

No hay migración de datos ni cambios de API. El cambio es solo de UI y se puede
revertir con el commit del change. La app sigue funcionando sin clave mediante el
XML público y sin conexión mantiene los estados de carga, error y vacío.

Durante la verificación se actualizó el fixture CAP de avisos a 2035 porque sus
fechas de 2026 ya habían caducado y el suite completo fallaba por ese motivo. Es un
ajuste de pruebas, no un cambio de comportamiento de la pantalla de avisos.
