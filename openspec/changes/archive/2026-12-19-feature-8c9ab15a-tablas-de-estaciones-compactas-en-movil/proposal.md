# Proposal

## Why

Las tres tablas de la pantalla de estaciones («Últimas horas», «Días recientes» y
«Climatología validada») usan un `DataTable` de siete columnas con scroll horizontal. En
un móvil la última columna queda fuera de vista, no hay columna fija ni indicación de que
se pueda desplazar, y cada tabla repite el mismo bloque de estilos.

## What Changes

- Por debajo de 600 dp las tres tablas pasan a una vista compacta sin scroll horizontal,
  con las columnas clave visibles y el resto en un detalle que se despliega al tocar la
  fila.
- A partir de 600 dp se mantienen las tablas completas de siete columnas.
- Observación horaria compacta: hora, temperatura, precipitación y viento con racha;
  sensación y humedad en el detalle.
- Tablas diarias compactas: día, temperatura mínima y máxima y precipitación; media,
  viento y racha en el detalle.
- Se extrae un componente compartido de tabla compacta con detalle desplegable, para no
  repetir estilos ni lógica de plegado en las tres tablas. Lo reutiliza también la
  previsión horaria cuando sea posible.
- Los textos informativos y el aviso de retraso o provisionalidad se mantienen, con
  menos alto en la cabecera.

## Capabilities

### New Capabilities

### Modified Capabilities

- `observacion-estaciones`: las tablas de observación y climatología se adaptan al ancho
  estrecho con vista compacta y detalle desplegable.

## Impact

- Código: `lib/features/estaciones/ui/widgets/tabla_observaciones_estacion.dart`,
  `tabla_resumen_reciente.dart`, `tabla_climatologia.dart` y un widget compartido nuevo
  en `lib/core/widgets/`.
- Tests: se actualizan `test/tabla_observaciones_estacion_test.dart`,
  `tabla_resumen_reciente_test.dart` y `tabla_climatologia_test.dart` y se añaden tests
  del componente compartido.
- Sin cambios en datos, API, orden de las filas, dependencias ni permisos.
- Se desarrolla junto con `feature-1d6d60ca-prevision-horaria-compacta-en-movil`, con el
  que comparte el umbral de ancho.
