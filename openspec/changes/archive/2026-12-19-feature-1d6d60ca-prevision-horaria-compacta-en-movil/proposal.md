# Proposal

## Why

La tabla «Detalle por horas» mide 666 dp fijos y en un móvil de unos 360 dp solo se ve
menos de la mitad de las columnas: Viento y Racha quedan fuera de vista, la hora se
desplaza con el resto y 48 filas se apilan en una tarjeta con scroll horizontal dentro
de una lista con scroll vertical. Se aprovecha poco la pantalla y la información
importante se corta.

## What Changes

- La previsión horaria se adapta al ancho disponible: por debajo de 600 dp usa una vista
  compacta sin scroll horizontal; a partir de 600 dp mantiene la tabla completa de once
  columnas.
- Vista compacta: horas agrupadas en franjas del día (madrugada, mañana, tarde y noche)
  con una fila-resumen por franja y, al tocarla, las horas de esa franja.
- Cada hora compacta muestra hora, cielo y temperatura, precipitación (cantidad y
  probabilidad) y viento con racha. Sensación, humedad, nieve y probabilidad de nieve
  pasan a un detalle que se despliega al tocar la hora; la nieve solo aparece si hay
  valores.
- Cabecera del bloque más baja: título y días en una línea, y la nota sobre la hora
  local y la acumulación se muestra de forma discreta.
- Se mantiene la tabla completa en pantallas anchas (escritorio, web, tablet).

## Capabilities

### New Capabilities

### Modified Capabilities

- `prevision-municipal`: la previsión horaria deja de ser siempre una tabla desplazable
  horizontalmente y pasa a tener vista compacta en ancho estrecho.

## Impact

- Código: `lib/features/prevision/ui/widgets/tabla_horas.dart` (ancho adaptable) y
  widgets nuevos de franjas y fila compacta bajo `lib/features/prevision/ui/widgets/`;
  la agrupación en franjas es una función pura testeable.
- Tests: `test/tabla_horas_test.dart` y nuevos tests de agrupación y de vista compacta.
- Sin cambios en datos, API, dependencias ni permisos. Sin cambios en el gráfico.
- Se desarrolla junto con `feature-8c9ab15a-tablas-de-estaciones-compactas-en-movil`,
  que usa el mismo umbral de ancho y el mismo patrón de detalle desplegable.
